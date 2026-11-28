-- 024_profiles_realtime.sql
-- Add profiles table to Supabase Realtime publication so the admin panel
-- receives live INSERT/UPDATE/DELETE events for new user registrations.
-- Run this once in the Supabase SQL Editor: https://supabase.com/dashboard

ALTER PUBLICATION supabase_realtime ADD TABLE public.profiles;
