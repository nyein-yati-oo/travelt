
-- Update status check constraint to include CANCEL_REQUESTED
ALTER TABLE public.bookings DROP CONSTRAINT bookings_status_check;
ALTER TABLE public.bookings ADD CONSTRAINT bookings_status_check 
  CHECK (status = ANY (ARRAY['PAID','CONFIRMED','CANCELED','CANCEL_REQUESTED']));

-- Update booking_type check to include individual service types
ALTER TABLE public.bookings DROP CONSTRAINT bookings_booking_type_check;
ALTER TABLE public.bookings ADD CONSTRAINT bookings_booking_type_check 
  CHECK (booking_type = ANY (ARRAY['PACKAGE','CUSTOMIZE','FLIGHT','BUS','HOTEL']));
