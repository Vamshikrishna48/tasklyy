-- 025_fix_auth_trigger.sql
-- Replace the auth trigger with a robust version that uses INSERT ... ON CONFLICT DO NOTHING
-- so it NEVER fails (even if profile already exists or columns differ).
-- Run this in Supabase SQL Editor: https://supabase.com/dashboard

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, email, avatar_url, role)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', SPLIT_PART(NEW.email, '@', 1)),
    NEW.email,
    NEW.raw_user_meta_data->>'avatar_url',
    CASE 
      WHEN NEW.email IN (
        'karthikmethuku180@gmail.com',
        'shrikarakarapu@gmail.com',
        'karshikalamvamshi48@gmail.com',
        'karshikalamvamshi34@gmail.com',
        'tasskly@admin.com',
        'admin@tasskly.com'
      ) THEN 'admin'::user_role
      ELSE 'worker'::user_role
    END
  )
  ON CONFLICT (id) DO NOTHING;  -- never fail if profile already exists
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- Also enable realtime for profiles table (needed for admin panel live updates)
ALTER PUBLICATION supabase_realtime ADD TABLE public.profiles;
