-- =====================================================
-- DEX Client App — FCM Tokens Table
-- =====================================================
-- جدول لحفظ FCM Device Tokens لإرسال Push Notifications
-- يُنفَّذ مرة واحدة في Supabase Dashboard → SQL Editor
-- =====================================================

-- 1. إنشاء الجدول
CREATE TABLE IF NOT EXISTS public.user_fcm_tokens (
  id          UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id     UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  token       TEXT        NOT NULL,
  platform    TEXT        NOT NULL CHECK (platform IN ('ios', 'android')),
  is_active   BOOLEAN     DEFAULT true,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE (user_id, token)
);

-- 2. Index للبحث السريع بـ user_id
CREATE INDEX IF NOT EXISTS idx_user_fcm_tokens_user_id
  ON public.user_fcm_tokens (user_id);

-- Index على is_active لتسريع استعلام الـ Worker
CREATE INDEX IF NOT EXISTS idx_user_fcm_tokens_active
  ON public.user_fcm_tokens (user_id, is_active)
  WHERE is_active = true;

-- 3. Function لتحديث updated_at تلقائياً
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_user_fcm_tokens_updated_at
  BEFORE UPDATE ON public.user_fcm_tokens
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- 4. تفعيل RLS
ALTER TABLE public.user_fcm_tokens ENABLE ROW LEVEL SECURITY;

-- المستخدم يرى ويدير tokens الخاصة به فقط
CREATE POLICY "user_fcm_tokens_own_access"
  ON public.user_fcm_tokens
  FOR ALL
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Service Role (الـ Cloudflare Worker) يقرأ بدون قيود — مدار عبر service_role key
-- لا حاجة لـ policy إضافية — service_role يتجاوز RLS تلقائياً

-- 5. منح الصلاحيات
GRANT ALL ON public.user_fcm_tokens TO authenticated;
GRANT SELECT, DELETE ON public.user_fcm_tokens TO service_role;
