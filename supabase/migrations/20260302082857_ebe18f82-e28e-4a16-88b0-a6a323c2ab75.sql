
-- Add flights between ALL city pairs (both directions) where routes don't already exist
INSERT INTO flights (flight_code, from_city, to_city, city_id, country_id, type, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg, airline, airline_logo_url, image_url)
SELECT
  'FL-' || LEFT(c1.name, 3) || '-' || LEFT(c2.name, 3) || '-' || ROW_NUMBER() OVER (ORDER BY c1.name, c2.name),
  c1.name,
  c2.name,
  c2.id,
  c2.country_id,
  CASE WHEN c1.country_id = c2.country_id THEN 'CITY_FLIGHT' ELSE 'COUNTRY_FLIGHT' END,
  '2026-04-01 08:00:00+00'::timestamptz + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 12) * interval '2 hours',
  '2026-04-01 08:00:00+00'::timestamptz + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 12) * interval '2 hours' + 
    CASE WHEN c1.country_id = c2.country_id THEN interval '1 hour 30 minutes' ELSE interval '4 hours' END,
  CASE WHEN c1.country_id = c2.country_id THEN 75 + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 50) ELSE 150 + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 200) END,
  CASE WHEN c1.country_id = c2.country_id THEN 45 + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 30) ELSE 90 + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 120) END,
  120 + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 80),
  20,
  CASE (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 5)
    WHEN 0 THEN 'AirAsia' WHEN 1 THEN 'Singapore Airlines' WHEN 2 THEN 'Emirates' WHEN 3 THEN 'Thai Airways' ELSE 'British Airways'
  END,
  '',
  'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?auto=format&fit=crop&w=400&q=80'
FROM cities c1
CROSS JOIN cities c2
WHERE c1.id != c2.id
  AND NOT EXISTS (
    SELECT 1 FROM flights f WHERE f.from_city = c1.name AND f.to_city = c2.name
  );

-- Add buses between all city pairs within the same country where routes don't exist
INSERT INTO buses (bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator, bus_logo_url, image_url)
SELECT
  'BUS-' || LEFT(c1.name, 3) || '-' || LEFT(c2.name, 3) || '-' || ROW_NUMBER() OVER (ORDER BY c1.name, c2.name),
  c1.name,
  c2.name,
  c2.id,
  c2.country_id,
  '2026-04-01 06:00:00+00'::timestamptz + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 10) * interval '2 hours',
  '2026-04-01 06:00:00+00'::timestamptz + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 10) * interval '2 hours' + interval '3 hours',
  25 + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 30),
  15 + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 20),
  40 + (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 20),
  CASE (ROW_NUMBER() OVER (ORDER BY c1.name, c2.name) % 4)
    WHEN 0 THEN 'JJ Express' WHEN 1 THEN 'NagaBus' WHEN 2 THEN 'Greyhound' ELSE 'FlixBus'
  END,
  '',
  'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?auto=format&fit=crop&w=400&q=80'
FROM cities c1
CROSS JOIN cities c2
WHERE c1.id != c2.id
  AND c1.country_id = c2.country_id
  AND NOT EXISTS (
    SELECT 1 FROM buses b WHERE b.from_city = c1.name AND b.to_city = c2.name
  );
