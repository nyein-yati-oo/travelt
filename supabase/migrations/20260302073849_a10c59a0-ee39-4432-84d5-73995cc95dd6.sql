
-- =============================================
-- 1. Add slug columns to existing tables
-- =============================================
ALTER TABLE public.countries ADD COLUMN IF NOT EXISTS slug text UNIQUE;
ALTER TABLE public.cities ADD COLUMN IF NOT EXISTS slug text;
ALTER TABLE public.hotels ADD COLUMN IF NOT EXISTS slug text;
ALTER TABLE public.hotels ADD COLUMN IF NOT EXISTS description text;
ALTER TABLE public.packages ADD COLUMN IF NOT EXISTS slug text;
ALTER TABLE public.packages ADD COLUMN IF NOT EXISTS cover_photo_path text;

-- =============================================
-- 2. Create new tables
-- =============================================

-- Airlines
CREATE TABLE IF NOT EXISTS public.airlines (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  name text NOT NULL UNIQUE,
  slug text NOT NULL UNIQUE,
  logo_path text
);
ALTER TABLE public.airlines ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read airlines" ON public.airlines FOR SELECT USING (true);
CREATE POLICY "Admins can manage airlines" ON public.airlines FOR ALL USING (is_admin(auth.uid()));

-- Buslines
CREATE TABLE IF NOT EXISTS public.buslines (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  name text NOT NULL UNIQUE,
  slug text NOT NULL UNIQUE,
  logo_path text
);
ALTER TABLE public.buslines ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read buslines" ON public.buslines FOR SELECT USING (true);
CREATE POLICY "Admins can manage buslines" ON public.buslines FOR ALL USING (is_admin(auth.uid()));

-- Places
CREATE TABLE IF NOT EXISTS public.places (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  city_id uuid NOT NULL REFERENCES public.cities(id) ON DELETE CASCADE,
  name text NOT NULL,
  slug text NOT NULL,
  description text,
  photo_path text
);
ALTER TABLE public.places ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read places" ON public.places FOR SELECT USING (true);
CREATE POLICY "Admins can manage places" ON public.places FOR ALL USING (is_admin(auth.uid()));

-- Flight-Airlines join table
CREATE TABLE IF NOT EXISTS public.flight_airlines (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  flight_id uuid NOT NULL REFERENCES public.flights(id) ON DELETE CASCADE,
  airline_id uuid NOT NULL REFERENCES public.airlines(id) ON DELETE CASCADE,
  UNIQUE(flight_id, airline_id)
);
ALTER TABLE public.flight_airlines ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read flight_airlines" ON public.flight_airlines FOR SELECT USING (true);
CREATE POLICY "Admins can manage flight_airlines" ON public.flight_airlines FOR ALL USING (is_admin(auth.uid()));

-- Bus-Buslines join table
CREATE TABLE IF NOT EXISTS public.bus_buslines (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  bus_id uuid NOT NULL REFERENCES public.buses(id) ON DELETE CASCADE,
  busline_id uuid NOT NULL REFERENCES public.buslines(id) ON DELETE CASCADE,
  UNIQUE(bus_id, busline_id)
);
ALTER TABLE public.bus_buslines ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read bus_buslines" ON public.bus_buslines FOR SELECT USING (true);
CREATE POLICY "Admins can manage bus_buslines" ON public.bus_buslines FOR ALL USING (is_admin(auth.uid()));

-- Package-Hotels join table
CREATE TABLE IF NOT EXISTS public.package_hotels (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  package_id uuid NOT NULL REFERENCES public.packages(id) ON DELETE CASCADE,
  hotel_id uuid NOT NULL REFERENCES public.hotels(id) ON DELETE CASCADE,
  UNIQUE(package_id, hotel_id)
);
ALTER TABLE public.package_hotels ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read package_hotels" ON public.package_hotels FOR SELECT USING (true);
CREATE POLICY "Admins can manage package_hotels" ON public.package_hotels FOR ALL USING (is_admin(auth.uid()));

-- Package-Places join table
CREATE TABLE IF NOT EXISTS public.package_places (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  package_id uuid NOT NULL REFERENCES public.packages(id) ON DELETE CASCADE,
  place_id uuid NOT NULL REFERENCES public.places(id) ON DELETE CASCADE,
  UNIQUE(package_id, place_id)
);
ALTER TABLE public.package_places ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read package_places" ON public.package_places FOR SELECT USING (true);
CREATE POLICY "Admins can manage package_places" ON public.package_places FOR ALL USING (is_admin(auth.uid()));

-- Package Transport Options
CREATE TABLE IF NOT EXISTS public.package_transport_options (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  package_id uuid NOT NULL REFERENCES public.packages(id) ON DELETE CASCADE,
  transport_type text NOT NULL, -- 'FLIGHT' or 'BUS'
  flight_id uuid REFERENCES public.flights(id) ON DELETE SET NULL,
  bus_id uuid REFERENCES public.buses(id) ON DELETE SET NULL
);
ALTER TABLE public.package_transport_options ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read package_transport_options" ON public.package_transport_options FOR SELECT USING (true);
CREATE POLICY "Admins can manage package_transport_options" ON public.package_transport_options FOR ALL USING (is_admin(auth.uid()));

-- Package Routes (multi-country)
CREATE TABLE IF NOT EXISTS public.package_routes (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  package_id uuid NOT NULL REFERENCES public.packages(id) ON DELETE CASCADE,
  day_order integer NOT NULL,
  city_id uuid NOT NULL REFERENCES public.cities(id) ON DELETE CASCADE
);
ALTER TABLE public.package_routes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read package_routes" ON public.package_routes FOR SELECT USING (true);
CREATE POLICY "Admins can manage package_routes" ON public.package_routes FOR ALL USING (is_admin(auth.uid()));

-- Offers
CREATE TABLE IF NOT EXISTS public.offers (
  id uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  code text NOT NULL UNIQUE,
  points_cost integer NOT NULL DEFAULT 0,
  type text NOT NULL, -- 'FLAT' or 'PERCENT'
  value numeric NOT NULL DEFAULT 0
);
ALTER TABLE public.offers ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can read offers" ON public.offers FOR SELECT USING (true);
CREATE POLICY "Admins can manage offers" ON public.offers FOR ALL USING (is_admin(auth.uid()));

-- =============================================
-- 3. Storage buckets
-- =============================================
INSERT INTO storage.buckets (id, name, public) VALUES
  ('country-photos', 'country-photos', true),
  ('city-photos', 'city-photos', true),
  ('hotel-photos', 'hotel-photos', true),
  ('place-photos', 'place-photos', true),
  ('airline-logos', 'airline-logos', true),
  ('busline-logos', 'busline-logos', true),
  ('package-covers', 'package-covers', true)
ON CONFLICT (id) DO NOTHING;

-- Storage RLS: public read for all buckets
CREATE POLICY "Public read country-photos" ON storage.objects FOR SELECT USING (bucket_id = 'country-photos');
CREATE POLICY "Public read city-photos" ON storage.objects FOR SELECT USING (bucket_id = 'city-photos');
CREATE POLICY "Public read hotel-photos" ON storage.objects FOR SELECT USING (bucket_id = 'hotel-photos');
CREATE POLICY "Public read place-photos" ON storage.objects FOR SELECT USING (bucket_id = 'place-photos');
CREATE POLICY "Public read airline-logos" ON storage.objects FOR SELECT USING (bucket_id = 'airline-logos');
CREATE POLICY "Public read busline-logos" ON storage.objects FOR SELECT USING (bucket_id = 'busline-logos');
CREATE POLICY "Public read package-covers" ON storage.objects FOR SELECT USING (bucket_id = 'package-covers');
