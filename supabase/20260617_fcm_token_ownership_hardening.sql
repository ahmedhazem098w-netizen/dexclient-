-- =====================================================
-- DEX Client App — FCM token ownership hardening
-- =====================================================
-- Apply manually in Supabase SQL Editor after reviewing duplicates.
-- Goal: one active FCM token owner at a time, claimed via auth.uid().
-- =====================================================

BEGIN;

DO $$
BEGIN
  IF to_regclass('public.user_fcm_tokens') IS NULL THEN
    RAISE EXCEPTION 'public.user_fcm_tokens table is missing. Run CREATE_USER_FCM_TOKENS.sql first.';
  END IF;
END $$;

ALTER TABLE public.user_fcm_tokens ENABLE ROW LEVEL SECURITY;

-- Keep only the most recently updated active row per token before enforcing
-- one active owner. This prevents a token from staying linked to an old user.
WITH ranked AS (
  SELECT
    id,
    row_number() OVER (
      PARTITION BY token
      ORDER BY updated_at DESC NULLS LAST, created_at DESC NULLS LAST, id DESC
    ) AS rn
  FROM public.user_fcm_tokens
  WHERE is_active = true
)
UPDATE public.user_fcm_tokens t
SET is_active = false,
    updated_at = now()
FROM ranked r
WHERE t.id = r.id
  AND r.rn > 1;

CREATE UNIQUE INDEX IF NOT EXISTS idx_user_fcm_tokens_one_active_owner
  ON public.user_fcm_tokens (token)
  WHERE is_active = true;

CREATE OR REPLACE FUNCTION public.claim_fcm_token(
  p_token text,
  p_platform text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_user_id uuid := auth.uid();
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;

  IF p_token IS NULL OR length(trim(p_token)) = 0 THEN
    RAISE EXCEPTION 'invalid_fcm_token';
  END IF;

  IF p_platform NOT IN ('ios', 'android') THEN
    RAISE EXCEPTION 'invalid_platform';
  END IF;

  -- Same physical token cannot remain active for a previous logged-in user.
  UPDATE public.user_fcm_tokens
  SET is_active = false,
      updated_at = now()
  WHERE token = p_token
    AND user_id <> v_user_id
    AND is_active = true;

  -- Keep one active token per user/platform to avoid duplicate pushes.
  UPDATE public.user_fcm_tokens
  SET is_active = false,
      updated_at = now()
  WHERE user_id = v_user_id
    AND platform = p_platform
    AND token <> p_token
    AND is_active = true;

  INSERT INTO public.user_fcm_tokens (user_id, token, platform, is_active)
  VALUES (v_user_id, p_token, p_platform, true)
  ON CONFLICT (user_id, token)
  DO UPDATE SET
    platform = excluded.platform,
    is_active = true,
    updated_at = now();
END;
$$;

CREATE OR REPLACE FUNCTION public.release_fcm_token(p_token text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_user_id uuid := auth.uid();
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;

  UPDATE public.user_fcm_tokens
  SET is_active = false,
      updated_at = now()
  WHERE user_id = v_user_id
    AND token = p_token;
END;
$$;

REVOKE ALL ON FUNCTION public.claim_fcm_token(text, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.release_fcm_token(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.claim_fcm_token(text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.release_fcm_token(text) TO authenticated;

COMMIT;
