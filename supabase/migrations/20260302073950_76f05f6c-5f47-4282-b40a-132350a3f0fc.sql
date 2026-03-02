
-- =============================================
-- SEED: Hotels (11 per city = 396 total) + Places (6 per city = 216 total)
-- Using a DO block for efficiency
-- =============================================
DO $$
DECLARE
  r_city RECORD;
  r_country RECORD;
  hotel_names text[] := ARRAY['Grand Hotel','Central Inn','Skyline Suites','Riverside Resort','Garden Lodge','Heritage House','Boutique Stay','Comfort Residence','Pearl Hotel','Aurora Hotel','Vista Palace'];
  hotel_stars int[] := ARRAY[4,3,4,5,3,4,4,3,5,4,5];
  place_suffixes text[] := ARRAY['Old Town','Night Market','Riverside Walk','Cultural Museum','Viewpoint Park','Food Street'];
  base_price numeric;
  price numeric;
  country_slug text;
  city_slug text;
  hotel_slug text;
  place_slug text;
  i int;
BEGIN
  FOR r_city IN
    SELECT ci.id as city_id, ci.name as city_name, ci.slug as city_slug, co.slug as country_slug, co.name as country_name
    FROM public.cities ci JOIN public.countries co ON ci.country_id = co.id
  LOOP
    country_slug := r_city.country_slug;
    city_slug := r_city.city_slug;

    -- Determine base price tier
    IF country_slug IN ('myanmar','vietnam','thailand') THEN base_price := 35;
    ELSIF country_slug = 'malaysia' THEN base_price := 55;
    ELSIF country_slug IN ('japan','singapore','south-korea') THEN base_price := 120;
    ELSE base_price := 130;
    END IF;

    -- Insert 11 hotels
    FOR i IN 1..11 LOOP
      price := base_price + (i * 12) + (hotel_stars[i] * 8);
      hotel_slug := lower(replace(replace(r_city.city_name || ' ' || hotel_names[i], ' ', '-'), '''', ''));

      INSERT INTO public.hotels (name, slug, city_id, star_rating, price_per_night, max_guests, available_rooms, amenities, image_url, description)
      VALUES (
        r_city.city_name || ' ' || hotel_names[i],
        hotel_slug,
        r_city.city_id,
        hotel_stars[i],
        price,
        CASE WHEN hotel_stars[i] >= 4 THEN 4 ELSE 2 END,
        10 + i,
        CASE WHEN hotel_stars[i] >= 4 THEN ARRAY['WiFi','Pool','Spa','Restaurant','Gym']
             ELSE ARRAY['WiFi','Restaurant'] END,
        'hotel-photos/' || country_slug || '/' || city_slug || '/' || hotel_slug || '.jpg',
        'A ' || hotel_stars[i] || '-star property in the heart of ' || r_city.city_name || ' offering comfortable rooms, excellent service, and easy access to local attractions.'
      )
      ON CONFLICT DO NOTHING;
    END LOOP;

    -- Insert 6 places
    FOR i IN 1..6 LOOP
      place_slug := lower(replace(replace(r_city.city_name || ' ' || place_suffixes[i], ' ', '-'), '''', ''));

      INSERT INTO public.places (name, slug, city_id, description, photo_path)
      VALUES (
        r_city.city_name || ' ' || place_suffixes[i],
        place_slug,
        r_city.city_id,
        'Discover the charm of ' || r_city.city_name || '''s ' || place_suffixes[i] || ' — a must-visit destination for travelers exploring ' || r_city.country_name || '.',
        'place-photos/' || country_slug || '/' || city_slug || '/' || place_slug || '.jpg'
      )
      ON CONFLICT DO NOTHING;
    END LOOP;
  END LOOP;
END $$;
