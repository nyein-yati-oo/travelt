
-- Fix restrictive RLS policies on cancellation_requests for admin updates
DROP POLICY IF EXISTS "Admins can update cancellation requests" ON public.cancellation_requests;
DROP POLICY IF EXISTS "Admins can view all cancellation requests" ON public.cancellation_requests;
DROP POLICY IF EXISTS "Users can insert own cancellation requests" ON public.cancellation_requests;
DROP POLICY IF EXISTS "Users can view own cancellation requests" ON public.cancellation_requests;

CREATE POLICY "Admins can update cancellation requests" ON public.cancellation_requests
  FOR UPDATE USING (is_admin(auth.uid()));

CREATE POLICY "Admins can view all cancellation requests" ON public.cancellation_requests
  FOR SELECT USING (is_admin(auth.uid()));

CREATE POLICY "Users can insert own cancellation requests" ON public.cancellation_requests
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own cancellation requests" ON public.cancellation_requests
  FOR SELECT USING (auth.uid() = user_id);

-- Also fix bookings SELECT policies to be permissive
DROP POLICY IF EXISTS "Users can view own bookings" ON public.bookings;
DROP POLICY IF EXISTS "Admins can view all bookings" ON public.bookings;

CREATE POLICY "Users can view own bookings" ON public.bookings
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Admins can view all bookings" ON public.bookings
  FOR SELECT USING (is_admin(auth.uid()));
