
DO $$
DECLARE
  r_city RECORD;
  country_slug text;
  pkg_id uuid;
  pkg_types text[] := ARRAY['GROUP','INDIVIDUAL','INDIVIDUAL','GROUP','FAMILY'];
  pkg_labels text[] := ARRAY['Group Tour','Explorer','Explorer Plus','Group Getaway','Family Adventure'];
  pkg_durations int[] := ARRAY[5,4,6,4,7];
  inc_roundtrip boolean[] := ARRAY[true,false,false,false,true];
  inc_meals boolean[] := ARRAY[true,false,true,false,true];
  rec_adults int[] := ARRAY[2,2,2,2,3];
  rec_children int[] := ARRAY[0,0,0,0,1];
  base_fee numeric;
  hotel_ppn numeric;
  meals_adult numeric;
  meals_child numeric;
  transport_base numeric;
  min_budget numeric;
  i int;
  j int;
  hotel_ids uuid[];
  place_ids uuid[];
  flight_id_val uuid;
  bus_id_val uuid;
  pkg_slug text;
BEGIN
  FOR r_city IN
    SELECT ci.id as city_id, ci.name as city_name, ci.slug as city_slug, co.slug as country_slug, co.id as country_id
    FROM public.cities ci JOIN public.countries co ON ci.country_id = co.id
  LOOP
    country_slug := r_city.country_slug;
    IF country_slug IN ('myanmar','vietnam','thailand') THEN
      base_fee := 60; hotel_ppn := 40; meals_adult := 10; meals_child := 6; transport_base := 15;
    ELSIF country_slug = 'malaysia' THEN
      base_fee := 80; hotel_ppn := 60; meals_adult := 15; meals_child := 10; transport_base := 25;
    ELSIF country_slug IN ('japan','singapore','south-korea') THEN
      base_fee := 150; hotel_ppn := 130; meals_adult := 30; meals_child := 20; transport_base := 50;
    ELSE
      base_fee := 170; hotel_ppn := 140; meals_adult := 35; meals_child := 22; transport_base := 55;
    END IF;

    SELECT array_agg(id ORDER BY name) INTO hotel_ids FROM public.hotels WHERE city_id = r_city.city_id;
    SELECT array_agg(id ORDER BY name) INTO place_ids FROM public.places WHERE city_id = r_city.city_id;
    SELECT id INTO flight_id_val FROM public.flights WHERE city_id = r_city.city_id LIMIT 1;
    SELECT id INTO bus_id_val FROM public.buses WHERE city_id = r_city.city_id LIMIT 1;

    FOR i IN 1..5 LOOP
      pkg_id := gen_random_uuid();
      pkg_slug := lower(replace(r_city.city_name || '-' || pkg_labels[i], ' ', '-'));
      min_budget := base_fee + (hotel_ppn * pkg_durations[i]) + transport_base;

      INSERT INTO public.packages (id, title, slug, package_type, destination_city_id, description, highlights,
        package_duration_nights, includes_hotel, includes_transportation, includes_round_trip, includes_meals,
        hotel_price_per_night, meals_price_adult_per_day, meals_price_child_per_day, transportation_base,
        min_budget, base_package_fee, recommended_adults, recommended_children,
        default_flight_id, default_bus_id, default_transport_type, transport_allowed, cover_photo_path)
      VALUES (
        pkg_id, r_city.city_name || ' ' || pkg_labels[i], pkg_slug, pkg_types[i], r_city.city_id,
        'Experience the best of ' || r_city.city_name || ' with our ' || pkg_labels[i] || ' package.',
        'Guided tours • Local cuisine • Cultural experiences • Scenic views',
        pkg_durations[i], true, true, inc_roundtrip[i], inc_meals[i],
        hotel_ppn + (i * 5), meals_adult + i, meals_child + i, transport_base + (i * 3),
        min_budget, base_fee + (i * 10), rec_adults[i], rec_children[i],
        flight_id_val, bus_id_val, 'FLIGHT', 'FLIGHT_OR_BUS',
        'package-covers/' || pkg_slug || '.jpg'
      ) ON CONFLICT DO NOTHING;

      IF hotel_ids IS NOT NULL AND array_length(hotel_ids, 1) >= 3 THEN
        FOR j IN 1..3 LOOP
          INSERT INTO public.package_hotels (package_id, hotel_id) VALUES (pkg_id, hotel_ids[j + i - 1]) ON CONFLICT DO NOTHING;
        END LOOP;
      END IF;
      IF place_ids IS NOT NULL AND array_length(place_ids, 1) >= 5 THEN
        FOR j IN 1..5 LOOP
          INSERT INTO public.package_places (package_id, place_id) VALUES (pkg_id, place_ids[((i + j - 1) % array_length(place_ids, 1)) + 1]) ON CONFLICT DO NOTHING;
        END LOOP;
      END IF;
      IF flight_id_val IS NOT NULL THEN
        INSERT INTO public.package_transport_options (package_id, transport_type, flight_id) VALUES (pkg_id, 'FLIGHT', flight_id_val) ON CONFLICT DO NOTHING;
      END IF;
      IF bus_id_val IS NOT NULL THEN
        INSERT INTO public.package_transport_options (package_id, transport_type, bus_id) VALUES (pkg_id, 'BUS', bus_id_val) ON CONFLICT DO NOTHING;
      END IF;
    END LOOP;
  END LOOP;

  -- Multi-country 2-country (12)
  DECLARE
    mc_slugs text[][] := ARRAY[
      ARRAY['japan','south-korea'], ARRAY['japan','singapore'], ARRAY['thailand','vietnam'],
      ARRAY['france','italy'], ARRAY['uk','france'], ARRAY['usa','australia'],
      ARRAY['malaysia','singapore'], ARRAY['thailand','malaysia'], ARRAY['vietnam','malaysia'],
      ARRAY['italy','france'], ARRAY['south-korea','japan'], ARRAY['uk','italy']
    ];
    mc_idx int;
    city1_id uuid; city2_id uuid;
  BEGIN
    FOR mc_idx IN 1..12 LOOP
      SELECT ci.id INTO city1_id FROM public.cities ci JOIN public.countries co ON ci.country_id = co.id WHERE co.slug = mc_slugs[mc_idx][1] ORDER BY ci.name LIMIT 1;
      SELECT ci.id INTO city2_id FROM public.cities ci JOIN public.countries co ON ci.country_id = co.id WHERE co.slug = mc_slugs[mc_idx][2] ORDER BY ci.name LIMIT 1;
      IF city1_id IS NOT NULL AND city2_id IS NOT NULL THEN
        pkg_id := gen_random_uuid();
        INSERT INTO public.packages (id, title, slug, package_type, destination_city_id, description, highlights,
          package_duration_nights, includes_hotel, includes_transportation, includes_round_trip, includes_meals,
          hotel_price_per_night, meals_price_adult_per_day, meals_price_child_per_day, transportation_base,
          min_budget, base_package_fee, recommended_adults, recommended_children,
          default_transport_type, transport_allowed, cover_photo_path)
        VALUES (pkg_id, initcap(mc_slugs[mc_idx][1]) || ' & ' || initcap(mc_slugs[mc_idx][2]) || ' Discovery',
          mc_slugs[mc_idx][1] || '-' || mc_slugs[mc_idx][2] || '-discovery', 'MULTI_COUNTRY', city1_id,
          'A 5-day journey spanning two incredible countries.', 'Cross-country • Cultural immersion • Guided tours',
          5, true, true, true, true, 120, 25, 15, 50, 800, 200, 2, 0, 'FLIGHT', 'FLIGHT_OR_BUS',
          'package-covers/' || mc_slugs[mc_idx][1] || '-' || mc_slugs[mc_idx][2] || '-discovery.jpg'
        ) ON CONFLICT DO NOTHING;
        FOR j IN 1..3 LOOP INSERT INTO public.package_routes (package_id, day_order, city_id) VALUES (pkg_id, j, city1_id); END LOOP;
        FOR j IN 4..5 LOOP INSERT INTO public.package_routes (package_id, day_order, city_id) VALUES (pkg_id, j, city2_id); END LOOP;
        INSERT INTO public.package_hotels (package_id, hotel_id) SELECT pkg_id, id FROM public.hotels WHERE city_id = city1_id ORDER BY name LIMIT 2 ON CONFLICT DO NOTHING;
        INSERT INTO public.package_hotels (package_id, hotel_id) SELECT pkg_id, id FROM public.hotels WHERE city_id = city2_id ORDER BY name LIMIT 2 ON CONFLICT DO NOTHING;
        INSERT INTO public.package_places (package_id, place_id) SELECT pkg_id, id FROM public.places WHERE city_id = city1_id ORDER BY name LIMIT 3 ON CONFLICT DO NOTHING;
        INSERT INTO public.package_places (package_id, place_id) SELECT pkg_id, id FROM public.places WHERE city_id = city2_id ORDER BY name LIMIT 3 ON CONFLICT DO NOTHING;
        INSERT INTO public.package_transport_options (package_id, transport_type, flight_id) SELECT pkg_id, 'FLIGHT', id FROM public.flights WHERE city_id = city1_id LIMIT 1 ON CONFLICT DO NOTHING;
        INSERT INTO public.package_transport_options (package_id, transport_type, bus_id) SELECT pkg_id, 'BUS', id FROM public.buses WHERE city_id = city1_id LIMIT 1 ON CONFLICT DO NOTHING;
      END IF;
    END LOOP;
  END;

  -- Multi-country 3-country (8)
  DECLARE
    mc3 text[][] := ARRAY[
      ARRAY['japan','south-korea','singapore'], ARRAY['thailand','vietnam','malaysia'],
      ARRAY['france','italy','uk'], ARRAY['usa','uk','australia'],
      ARRAY['singapore','malaysia','thailand'], ARRAY['france','italy','singapore'],
      ARRAY['japan','thailand','vietnam'], ARRAY['south-korea','singapore','malaysia']
    ];
    mc_idx int;
    c1 uuid; c2 uuid; c3 uuid;
  BEGIN
    FOR mc_idx IN 1..8 LOOP
      SELECT ci.id INTO c1 FROM public.cities ci JOIN public.countries co ON ci.country_id = co.id WHERE co.slug = mc3[mc_idx][1] ORDER BY ci.name LIMIT 1;
      SELECT ci.id INTO c2 FROM public.cities ci JOIN public.countries co ON ci.country_id = co.id WHERE co.slug = mc3[mc_idx][2] ORDER BY ci.name LIMIT 1;
      SELECT ci.id INTO c3 FROM public.cities ci JOIN public.countries co ON ci.country_id = co.id WHERE co.slug = mc3[mc_idx][3] ORDER BY ci.name LIMIT 1;
      IF c1 IS NOT NULL AND c2 IS NOT NULL AND c3 IS NOT NULL THEN
        pkg_id := gen_random_uuid();
        INSERT INTO public.packages (id, title, slug, package_type, destination_city_id, description, highlights,
          package_duration_nights, includes_hotel, includes_transportation, includes_round_trip, includes_meals,
          hotel_price_per_night, meals_price_adult_per_day, meals_price_child_per_day, transportation_base,
          min_budget, base_package_fee, recommended_adults, recommended_children,
          default_transport_type, transport_allowed, cover_photo_path)
        VALUES (pkg_id, initcap(mc3[mc_idx][1]) || ', ' || initcap(mc3[mc_idx][2]) || ' & ' || initcap(mc3[mc_idx][3]) || ' Grand Tour',
          mc3[mc_idx][1] || '-' || mc3[mc_idx][2] || '-' || mc3[mc_idx][3] || '-grand-tour', 'MULTI_COUNTRY', c1,
          'An epic 12-day journey across three countries.', 'Triple-country • Comprehensive tours • Premium stays',
          12, true, true, true, true, 140, 30, 18, 60, 1500, 350, 2, 0, 'FLIGHT', 'FLIGHT_OR_BUS',
          'package-covers/' || mc3[mc_idx][1] || '-' || mc3[mc_idx][2] || '-' || mc3[mc_idx][3] || '-grand-tour.jpg'
        ) ON CONFLICT DO NOTHING;
        FOR j IN 1..4 LOOP INSERT INTO public.package_routes (package_id, day_order, city_id) VALUES (pkg_id, j, c1); END LOOP;
        FOR j IN 5..8 LOOP INSERT INTO public.package_routes (package_id, day_order, city_id) VALUES (pkg_id, j, c2); END LOOP;
        FOR j IN 9..12 LOOP INSERT INTO public.package_routes (package_id, day_order, city_id) VALUES (pkg_id, j, c3); END LOOP;
        INSERT INTO public.package_hotels (package_id, hotel_id) SELECT pkg_id, id FROM public.hotels WHERE city_id IN (c1,c2,c3) ORDER BY name LIMIT 6 ON CONFLICT DO NOTHING;
        INSERT INTO public.package_places (package_id, place_id) SELECT pkg_id, id FROM public.places WHERE city_id IN (c1,c2,c3) ORDER BY name LIMIT 6 ON CONFLICT DO NOTHING;
        INSERT INTO public.package_transport_options (package_id, transport_type, flight_id) SELECT pkg_id, 'FLIGHT', id FROM public.flights WHERE city_id = c1 LIMIT 1 ON CONFLICT DO NOTHING;
        INSERT INTO public.package_transport_options (package_id, transport_type, bus_id) SELECT pkg_id, 'BUS', id FROM public.buses WHERE city_id = c1 LIMIT 1 ON CONFLICT DO NOTHING;
      END IF;
    END LOOP;
  END;
END $$;
