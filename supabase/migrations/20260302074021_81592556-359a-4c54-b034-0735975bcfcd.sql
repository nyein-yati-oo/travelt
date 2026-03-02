
-- =============================================
-- SEED: Flights (5 per city = 180) + Buses (6 per city = 216)
-- + flight_airlines (3-5 per flight) + bus_buslines (2-3 per bus)
-- =============================================
DO $$
DECLARE
  r_city RECORD;
  country_slug text;
  city_code text;
  flight_price_adult numeric;
  flight_price_child numeric;
  bus_price_adult numeric;
  bus_price_child numeric;
  flight_duration_hrs int;
  bus_duration_hrs int;
  base_date timestamp := now() + interval '30 days';
  flight_times int[] := ARRAY[8,10,13,16,19];
  bus_times int[] := ARRAY[7,10,16,20,22,23];
  i int;
  j int;
  new_flight_id uuid;
  new_bus_id uuid;
  airline_ids uuid[];
  busline_ids uuid[];
  picked_ids uuid[];
  total_airlines int;
  total_buslines int;
  seed_val int := 42;
BEGIN
  -- Collect all airline and busline IDs
  SELECT array_agg(id ORDER BY slug) INTO airline_ids FROM public.airlines;
  SELECT array_agg(id ORDER BY slug) INTO busline_ids FROM public.buslines;
  total_airlines := array_length(airline_ids, 1);
  total_buslines := array_length(busline_ids, 1);

  FOR r_city IN
    SELECT ci.id as city_id, ci.name as city_name, ci.slug as city_slug, co.id as country_id, co.slug as country_slug
    FROM public.cities ci JOIN public.countries co ON ci.country_id = co.id
  LOOP
    country_slug := r_city.country_slug;
    city_code := upper(left(r_city.city_slug, 3));
    seed_val := seed_val + 1;

    -- Price tiers for flights
    IF country_slug IN ('myanmar','vietnam','thailand') THEN
      flight_price_adult := 150; flight_price_child := 80; flight_duration_hrs := 2;
      bus_price_adult := 15; bus_price_child := 8; bus_duration_hrs := 8;
    ELSIF country_slug = 'malaysia' THEN
      flight_price_adult := 200; flight_price_child := 110; flight_duration_hrs := 3;
      bus_price_adult := 20; bus_price_child := 12; bus_duration_hrs := 10;
    ELSIF country_slug IN ('japan','singapore','south-korea') THEN
      flight_price_adult := 350; flight_price_child := 200; flight_duration_hrs := 5;
      bus_price_adult := 35; bus_price_child := 20; bus_duration_hrs := 12;
    ELSE
      flight_price_adult := 450; flight_price_child := 280; flight_duration_hrs := 7;
      bus_price_adult := 50; bus_price_child := 30; bus_duration_hrs := 18;
    END IF;

    -- 5 flights per city
    FOR i IN 1..5 LOOP
      new_flight_id := gen_random_uuid();
      INSERT INTO public.flights (id, country_id, city_id, flight_code, from_city, to_city, type, airline,
        depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg,
        image_url, airline_logo_url)
      VALUES (
        new_flight_id,
        r_city.country_id,
        r_city.city_id,
        'F-' || city_code || '-' || lpad(((seed_val * 7 + i) % 900 + 100)::text, 3, '0'),
        'Yangon',
        r_city.city_name,
        CASE WHEN i <= 2 THEN 'COUNTRY_FLIGHT' ELSE 'CITY_FLIGHT' END,
        (SELECT name FROM public.airlines OFFSET ((seed_val + i) % total_airlines) LIMIT 1),
        base_date + (i * interval '2 days') + (flight_times[i] * interval '1 hour'),
        base_date + (i * interval '2 days') + ((flight_times[i] + flight_duration_hrs + i) * interval '1 hour'),
        flight_price_adult + (i * 20),
        flight_price_child + (i * 10),
        80 + (i * 10),
        20 + (CASE WHEN i > 3 THEN 10 ELSE 0 END),
        'https://images.unsplash.com/photo-1436491865332-7a61a109db05?w=400',
        ''
      )
      ON CONFLICT DO NOTHING;

      -- Assign 3-4 airlines to this flight
      FOR j IN 1..( 3 + ((seed_val + i) % 2) ) LOOP
        INSERT INTO public.flight_airlines (flight_id, airline_id)
        VALUES (new_flight_id, airline_ids[((seed_val + i + j) % total_airlines) + 1])
        ON CONFLICT DO NOTHING;
      END LOOP;
    END LOOP;

    -- 6 buses per city
    FOR i IN 1..6 LOOP
      new_bus_id := gen_random_uuid();
      INSERT INTO public.buses (id, country_id, city_id, bus_code, from_city, to_city, operator,
        depart_time, arrive_time, price_per_adult, price_per_child, seats_available,
        image_url, bus_logo_url)
      VALUES (
        new_bus_id,
        r_city.country_id,
        r_city.city_id,
        'B-' || city_code || '-' || lpad(((seed_val * 3 + i) % 900 + 100)::text, 3, '0'),
        'Yangon',
        r_city.city_name,
        (SELECT name FROM public.buslines OFFSET ((seed_val + i) % total_buslines) LIMIT 1),
        base_date + (i * interval '1 day') + (bus_times[i] * interval '1 hour'),
        base_date + (i * interval '1 day') + ((bus_times[i] + bus_duration_hrs + i) * interval '1 hour'),
        bus_price_adult + (i * 3),
        bus_price_child + (i * 2),
        25 + (i * 3),
        'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=400',
        ''
      )
      ON CONFLICT DO NOTHING;

      -- Assign 2-3 buslines
      FOR j IN 1..( 2 + ((seed_val + i) % 2) ) LOOP
        INSERT INTO public.bus_buslines (bus_id, busline_id)
        VALUES (new_bus_id, busline_ids[((seed_val + i + j) % total_buslines) + 1])
        ON CONFLICT DO NOTHING;
      END LOOP;
    END LOOP;
  END LOOP;
END $$;
