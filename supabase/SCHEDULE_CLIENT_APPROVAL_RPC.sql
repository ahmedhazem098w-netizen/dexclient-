-- =====================================================
-- DEX Client App — Schedule Client Approval RPCs
-- Production-ready Migration
-- =====================================================
-- Enables clients to approve/reject schedules safely.
-- Rejection stores the client reason on schedules.
-- Decision notifies assigned members + TL/AM users.
-- =====================================================

-- =====================================================
-- 1. Add columns
-- =====================================================

ALTER TABLE public.schedules
  ADD COLUMN IF NOT EXISTS client_approval_status TEXT,
  ADD COLUMN IF NOT EXISTS client_rejection_reason TEXT;

ALTER TABLE public.schedules
  ALTER COLUMN client_approval_status SET DEFAULT 'not_required';

-- Clean old / invalid values before adding constraints
UPDATE public.schedules
SET client_approval_status = 'not_required'
WHERE client_approval_status IS NULL
   OR client_approval_status NOT IN ('not_required', 'pending', 'approved', 'rejected');

-- Ensure rejected rows have a valid reason before reason constraint
UPDATE public.schedules
SET client_rejection_reason = 'لم يتم تحديد سبب'
WHERE client_approval_status = 'rejected'
  AND length(trim(COALESCE(client_rejection_reason, ''))) < 5;

UPDATE public.schedules
SET client_rejection_reason = left(trim(client_rejection_reason), 500)
WHERE client_approval_status = 'rejected'
  AND length(trim(COALESCE(client_rejection_reason, ''))) > 500;

ALTER TABLE public.schedules
  ALTER COLUMN client_approval_status SET NOT NULL;


-- =====================================================
-- 2. Add CHECK constraints
-- =====================================================

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'schedules_client_approval_status_check'
      AND conrelid = 'public.schedules'::regclass
  ) THEN
    ALTER TABLE public.schedules
      ADD CONSTRAINT schedules_client_approval_status_check
      CHECK (
        client_approval_status IN (
          'not_required',
          'pending',
          'approved',
          'rejected'
        )
      );
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'schedules_client_rejection_reason_max_check'
      AND conrelid = 'public.schedules'::regclass
  ) THEN
    ALTER TABLE public.schedules
      ADD CONSTRAINT schedules_client_rejection_reason_max_check
      CHECK (
        client_approval_status <> 'rejected'
        OR length(trim(COALESCE(client_rejection_reason, ''))) <= 500
      );
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'schedules_client_rejection_reason_check'
      AND conrelid = 'public.schedules'::regclass
  ) THEN
    ALTER TABLE public.schedules
      ADD CONSTRAINT schedules_client_rejection_reason_check
      CHECK (
        client_approval_status <> 'rejected'
        OR length(trim(COALESCE(client_rejection_reason, ''))) >= 5
      );
  END IF;
END $$;


-- =====================================================
-- 3. Add indexes
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_schedules_client_approval
ON public.schedules(client_id, client_approval_status);

CREATE INDEX IF NOT EXISTS idx_schedules_client_updated
ON public.schedules(client_id, updated_at DESC);


-- =====================================================
-- 4. Add comments
-- =====================================================

COMMENT ON COLUMN public.schedules.client_approval_status IS
'Client schedule approval status: not_required, pending, approved, rejected';

COMMENT ON COLUMN public.schedules.client_rejection_reason IS
'Reason provided by client when rejecting a schedule';


-- =====================================================
-- 5. Internal helper: create notifications
-- =====================================================

CREATE OR REPLACE FUNCTION public.create_schedule_client_decision_notifications(
  p_schedule_id UUID,
  p_decision TEXT,
  p_reason TEXT DEFAULT NULL
)
RETURNS VOID AS $$
DECLARE
  v_schedule public.schedules%ROWTYPE;
  v_title TEXT;
  v_message TEXT;
BEGIN
  SELECT *
  INTO v_schedule
  FROM public.schedules
  WHERE id = p_schedule_id;

  IF NOT FOUND THEN
    RETURN;
  END IF;

  IF p_decision = 'rejected' THEN
    v_title := 'رفض العميل موعد الجدولة';

    v_message := format(
      'رفض العميل "%s". السبب: %s',
      COALESCE(v_schedule.title, 'موعد بدون عنوان'),
      COALESCE(NULLIF(trim(p_reason), ''), 'لم يتم تحديد سبب')
    );

  ELSIF p_decision = 'approved' THEN
    v_title := 'وافق العميل على موعد الجدولة';

    v_message := format(
      'وافق العميل على "%s".',
      COALESCE(v_schedule.title, 'موعد بدون عنوان')
    );

  ELSE
    RAISE EXCEPTION 'invalid_schedule_decision';
  END IF;

  WITH assigned_member_recipients AS (
    SELECT DISTINCT raw_user_id.user_id::UUID AS user_id
    FROM jsonb_array_elements(
      CASE
        WHEN jsonb_typeof(to_jsonb(v_schedule)->'assigned_members') = 'array'
          THEN to_jsonb(v_schedule)->'assigned_members'
        ELSE '[]'::JSONB
      END
    ) AS member(value)
    CROSS JOIN LATERAL (
      SELECT COALESCE(
        member.value->>'id',
        member.value->>'user_id',
        member.value #>> '{}'
      ) AS user_id
    ) AS raw_user_id
    WHERE raw_user_id.user_id ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
  ),

  team_recipients AS (
    SELECT DISTINCT u.id AS user_id
    FROM public.users u
    WHERE u.role IN ('team_leader', 'account_manager')
      AND (
        u.role = 'account_manager'
        OR u.department IS NULL
        OR u.department = v_schedule.department
      )
  ),

  recipients AS (
    SELECT user_id FROM assigned_member_recipients
    UNION
    SELECT user_id FROM team_recipients
  )

  INSERT INTO public.notifications (
    user_id,
    title,
    message,
    notification_type,
    entity_id,
    link,
    is_read
  )
  SELECT
    r.user_id,
    v_title,
    v_message,
    'schedule',
    v_schedule.id,
    '/schedule',
    false
  FROM recipients r
  INNER JOIN public.users u
    ON u.id = r.user_id
  WHERE r.user_id IS NOT NULL
    AND r.user_id <> auth.uid();

END;
$$ LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp;

REVOKE ALL ON FUNCTION public.create_schedule_client_decision_notifications(UUID, TEXT, TEXT)
FROM PUBLIC;


-- =====================================================
-- 6. Public RPC: client approves schedule
-- =====================================================

CREATE OR REPLACE FUNCTION public.approve_schedule_by_client(
  p_schedule_id UUID
)
RETURNS VOID AS $$
DECLARE
  v_client_id UUID;
  v_schedule_id UUID;
BEGIN
  SELECT c.id
  INTO v_client_id
  FROM public.clients c
  WHERE c.user_id = auth.uid()
  LIMIT 1;

  IF v_client_id IS NULL THEN
    RAISE EXCEPTION 'client_not_found';
  END IF;

  UPDATE public.schedules
  SET
    client_approval_status = 'approved',
    client_rejection_reason = NULL,
    updated_at = NOW()
  WHERE id = p_schedule_id
    AND client_id = v_client_id
    AND client_approval_status = 'pending'
  RETURNING id INTO v_schedule_id;

  IF v_schedule_id IS NULL THEN
    RAISE EXCEPTION 'schedule_not_pending_or_not_authorized';
  END IF;

  PERFORM public.create_schedule_client_decision_notifications(
    v_schedule_id,
    'approved',
    NULL
  );
END;
$$ LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp;

REVOKE ALL ON FUNCTION public.approve_schedule_by_client(UUID)
FROM PUBLIC;


-- =====================================================
-- 7. Public RPC: client rejects schedule
-- =====================================================

CREATE OR REPLACE FUNCTION public.reject_schedule_by_client(
  p_schedule_id UUID,
  p_reason TEXT
)
RETURNS VOID AS $$
DECLARE
  v_client_id UUID;
  v_schedule_id UUID;
  v_reason TEXT := trim(COALESCE(p_reason, ''));
BEGIN
  IF length(v_reason) < 5 THEN
    RAISE EXCEPTION 'schedule_rejection_reason_too_short';
  END IF;

  IF length(v_reason) > 500 THEN
    RAISE EXCEPTION 'schedule_rejection_reason_too_long';
  END IF;

  SELECT c.id
  INTO v_client_id
  FROM public.clients c
  WHERE c.user_id = auth.uid()
  LIMIT 1;

  IF v_client_id IS NULL THEN
    RAISE EXCEPTION 'client_not_found';
  END IF;

  UPDATE public.schedules
  SET
    client_approval_status = 'rejected',
    client_rejection_reason = v_reason,
    updated_at = NOW()
  WHERE id = p_schedule_id
    AND client_id = v_client_id
    AND client_approval_status = 'pending'
  RETURNING id INTO v_schedule_id;

  IF v_schedule_id IS NULL THEN
    RAISE EXCEPTION 'schedule_not_pending_or_not_authorized';
  END IF;

  PERFORM public.create_schedule_client_decision_notifications(
    v_schedule_id,
    'rejected',
    v_reason
  );
END;
$$ LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp;

REVOKE ALL ON FUNCTION public.reject_schedule_by_client(UUID, TEXT)
FROM PUBLIC;


-- =====================================================
-- 8. Grants
-- =====================================================

GRANT EXECUTE ON FUNCTION public.approve_schedule_by_client(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.reject_schedule_by_client(UUID, TEXT)
TO authenticated;


