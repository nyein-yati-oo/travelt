
-- =============================================
-- SEED: Countries (12)
-- =============================================
INSERT INTO public.countries (name, slug, country_image_url) VALUES
  ('Myanmar', 'myanmar', 'country-photos/myanmar.jpg'),
  ('Japan', 'japan', 'country-photos/japan.jpg'),
  ('United States', 'usa', 'country-photos/usa.jpg'),
  ('United Kingdom', 'uk', 'country-photos/uk.jpg'),
  ('Singapore', 'singapore', 'country-photos/singapore.jpg'),
  ('Thailand', 'thailand', 'country-photos/thailand.jpg'),
  ('South Korea', 'south-korea', 'country-photos/south-korea.jpg'),
  ('France', 'france', 'country-photos/france.jpg'),
  ('Italy', 'italy', 'country-photos/italy.jpg'),
  ('Vietnam', 'vietnam', 'country-photos/vietnam.jpg'),
  ('Malaysia', 'malaysia', 'country-photos/malaysia.jpg'),
  ('Australia', 'australia', 'country-photos/australia.jpg')
ON CONFLICT (name) DO UPDATE SET slug = EXCLUDED.slug, country_image_url = EXCLUDED.country_image_url;

-- =============================================
-- SEED: Cities (36 = 3 per country)
-- =============================================
INSERT INTO public.cities (name, slug, country_id, city_image_url) VALUES
  ('Yangon', 'yangon', (SELECT id FROM public.countries WHERE slug='myanmar'), 'city-photos/myanmar/yangon.jpg'),
  ('Mandalay', 'mandalay', (SELECT id FROM public.countries WHERE slug='myanmar'), 'city-photos/myanmar/mandalay.jpg'),
  ('Bagan', 'bagan', (SELECT id FROM public.countries WHERE slug='myanmar'), 'city-photos/myanmar/bagan.jpg'),
  ('Tokyo', 'tokyo', (SELECT id FROM public.countries WHERE slug='japan'), 'city-photos/japan/tokyo.jpg'),
  ('Osaka', 'osaka', (SELECT id FROM public.countries WHERE slug='japan'), 'city-photos/japan/osaka.jpg'),
  ('Kyoto', 'kyoto', (SELECT id FROM public.countries WHERE slug='japan'), 'city-photos/japan/kyoto.jpg'),
  ('New York', 'new-york', (SELECT id FROM public.countries WHERE slug='usa'), 'city-photos/usa/new-york.jpg'),
  ('Los Angeles', 'los-angeles', (SELECT id FROM public.countries WHERE slug='usa'), 'city-photos/usa/los-angeles.jpg'),
  ('San Francisco', 'san-francisco', (SELECT id FROM public.countries WHERE slug='usa'), 'city-photos/usa/san-francisco.jpg'),
  ('London', 'london', (SELECT id FROM public.countries WHERE slug='uk'), 'city-photos/uk/london.jpg'),
  ('Manchester', 'manchester', (SELECT id FROM public.countries WHERE slug='uk'), 'city-photos/uk/manchester.jpg'),
  ('Edinburgh', 'edinburgh', (SELECT id FROM public.countries WHERE slug='uk'), 'city-photos/uk/edinburgh.jpg'),
  ('Singapore City', 'singapore-city', (SELECT id FROM public.countries WHERE slug='singapore'), 'city-photos/singapore/singapore-city.jpg'),
  ('Sentosa', 'sentosa', (SELECT id FROM public.countries WHERE slug='singapore'), 'city-photos/singapore/sentosa.jpg'),
  ('Jurong', 'jurong', (SELECT id FROM public.countries WHERE slug='singapore'), 'city-photos/singapore/jurong.jpg'),
  ('Bangkok', 'bangkok', (SELECT id FROM public.countries WHERE slug='thailand'), 'city-photos/thailand/bangkok.jpg'),
  ('Chiang Mai', 'chiang-mai', (SELECT id FROM public.countries WHERE slug='thailand'), 'city-photos/thailand/chiang-mai.jpg'),
  ('Phuket', 'phuket', (SELECT id FROM public.countries WHERE slug='thailand'), 'city-photos/thailand/phuket.jpg'),
  ('Seoul', 'seoul', (SELECT id FROM public.countries WHERE slug='south-korea'), 'city-photos/south-korea/seoul.jpg'),
  ('Busan', 'busan', (SELECT id FROM public.countries WHERE slug='south-korea'), 'city-photos/south-korea/busan.jpg'),
  ('Jeju', 'jeju', (SELECT id FROM public.countries WHERE slug='south-korea'), 'city-photos/south-korea/jeju.jpg'),
  ('Paris', 'paris', (SELECT id FROM public.countries WHERE slug='france'), 'city-photos/france/paris.jpg'),
  ('Nice', 'nice', (SELECT id FROM public.countries WHERE slug='france'), 'city-photos/france/nice.jpg'),
  ('Lyon', 'lyon', (SELECT id FROM public.countries WHERE slug='france'), 'city-photos/france/lyon.jpg'),
  ('Rome', 'rome', (SELECT id FROM public.countries WHERE slug='italy'), 'city-photos/italy/rome.jpg'),
  ('Milan', 'milan', (SELECT id FROM public.countries WHERE slug='italy'), 'city-photos/italy/milan.jpg'),
  ('Venice', 'venice', (SELECT id FROM public.countries WHERE slug='italy'), 'city-photos/italy/venice.jpg'),
  ('Hanoi', 'hanoi', (SELECT id FROM public.countries WHERE slug='vietnam'), 'city-photos/vietnam/hanoi.jpg'),
  ('Ho Chi Minh City', 'ho-chi-minh-city', (SELECT id FROM public.countries WHERE slug='vietnam'), 'city-photos/vietnam/ho-chi-minh-city.jpg'),
  ('Da Nang', 'da-nang', (SELECT id FROM public.countries WHERE slug='vietnam'), 'city-photos/vietnam/da-nang.jpg'),
  ('Kuala Lumpur', 'kuala-lumpur', (SELECT id FROM public.countries WHERE slug='malaysia'), 'city-photos/malaysia/kuala-lumpur.jpg'),
  ('Penang', 'penang', (SELECT id FROM public.countries WHERE slug='malaysia'), 'city-photos/malaysia/penang.jpg'),
  ('Langkawi', 'langkawi', (SELECT id FROM public.countries WHERE slug='malaysia'), 'city-photos/malaysia/langkawi.jpg'),
  ('Sydney', 'sydney', (SELECT id FROM public.countries WHERE slug='australia'), 'city-photos/australia/sydney.jpg'),
  ('Melbourne', 'melbourne', (SELECT id FROM public.countries WHERE slug='australia'), 'city-photos/australia/melbourne.jpg'),
  ('Brisbane', 'brisbane', (SELECT id FROM public.countries WHERE slug='australia'), 'city-photos/australia/brisbane.jpg')
ON CONFLICT DO NOTHING;

-- =============================================
-- SEED: Airlines (15)
-- =============================================
INSERT INTO public.airlines (name, slug, logo_path) VALUES
  ('Myanmar Airways', 'myanmar-airways', 'airline-logos/myanmar-airways.png'),
  ('Japan Airlines', 'japan-airlines', 'airline-logos/japan-airlines.png'),
  ('All Nippon Airways', 'ana', 'airline-logos/ana.png'),
  ('Singapore Airlines', 'singapore-airlines', 'airline-logos/singapore-airlines.png'),
  ('Thai Airways', 'thai-airways', 'airline-logos/thai-airways.png'),
  ('Korean Air', 'korean-air', 'airline-logos/korean-air.png'),
  ('Asiana Airlines', 'asiana', 'airline-logos/asiana.png'),
  ('Air France', 'air-france', 'airline-logos/air-france.png'),
  ('ITA Airways', 'ita-airways', 'airline-logos/ita-airways.png'),
  ('Vietnam Airlines', 'vietnam-airlines', 'airline-logos/vietnam-airlines.png'),
  ('Malaysia Airlines', 'malaysia-airlines', 'airline-logos/malaysia-airlines.png'),
  ('Qantas', 'qantas', 'airline-logos/qantas.png'),
  ('British Airways', 'british-airways', 'airline-logos/british-airways.png'),
  ('American Airlines', 'american-airlines', 'airline-logos/american-airlines.png'),
  ('Delta Air Lines', 'delta', 'airline-logos/delta.png')
ON CONFLICT (name) DO NOTHING;

-- =============================================
-- SEED: Buslines (12)
-- =============================================
INSERT INTO public.buslines (name, slug, logo_path) VALUES
  ('Golden Express', 'golden-express', 'busline-logos/golden-express.png'),
  ('Asia Coach', 'asia-coach', 'busline-logos/asia-coach.png'),
  ('Sakura Bus', 'sakura-bus', 'busline-logos/sakura-bus.png'),
  ('Han River Coach', 'han-river-coach', 'busline-logos/han-river-coach.png'),
  ('Riviera Lines', 'riviera-lines', 'busline-logos/riviera-lines.png'),
  ('Roma Travel Bus', 'roma-travel-bus', 'busline-logos/roma-travel-bus.png'),
  ('Mekong Shuttle', 'mekong-shuttle', 'busline-logos/mekong-shuttle.png'),
  ('Lion City Transit', 'lion-city-transit', 'busline-logos/lion-city-transit.png'),
  ('ThamesLink Coach', 'thameslink-coach', 'busline-logos/thameslink-coach.png'),
  ('Pacific Roadliner', 'pacific-roadliner', 'busline-logos/pacific-roadliner.png'),
  ('Outback Cruiser', 'outback-cruiser', 'busline-logos/outback-cruiser.png'),
  ('Mandalay Cruiser', 'mandalay-cruiser', 'busline-logos/mandalay-cruiser.png')
ON CONFLICT (name) DO NOTHING;

-- =============================================
-- SEED: Offers (3)
-- =============================================
INSERT INTO public.offers (code, points_cost, type, value) VALUES
  ('PTS500', 500, 'FLAT', 50),
  ('PTS1000', 1000, 'PERCENT', 0.05),
  ('PTS2000', 2000, 'PERCENT', 0.10)
ON CONFLICT (code) DO NOTHING;
