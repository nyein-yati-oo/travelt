
-- Fix restrictive RLS policies on bookings table - make them PERMISSIVE so either user OR admin can update
DROP POLICY IF EXISTS "Users can update own bookings" ON public.bookings;
DROP POLICY IF EXISTS "Admins can update all bookings" ON public.bookings;

CREATE POLICY "Users can update own bookings" ON public.bookings
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Admins can update all bookings" ON public.bookings
  FOR UPDATE USING (is_admin(auth.uid()));
