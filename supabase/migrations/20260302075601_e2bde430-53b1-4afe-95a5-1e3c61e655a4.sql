
-- Add inter-city bus routes within each country (not just from Yangon)
-- Using realistic local routes with appropriate operators

DO $$
DECLARE
  -- Country IDs
  mm_id uuid := '3ac2ecb1-3d32-47d1-9e51-c01ed885a0cf'; -- Myanmar
  th_id uuid := 'b8f631b6-3c24-4645-862d-159211c9c5a6'; -- Thailand
  jp_id uuid := 'd0d1a80d-939e-4fd9-b56a-726c63026f22'; -- Japan
  kr_id uuid := '159e6229-a7a3-42f2-a6f5-41c69cc945f2'; -- South Korea
  my_id uuid := '7ecb4880-1b84-4029-b232-23ba175d81e8'; -- Malaysia
  sg_id uuid := '5e95d42b-13b7-4d08-ab16-ec7376ba0307'; -- Singapore
  vn_id uuid := '5aed533d-12da-45c7-bc6c-0db6b4c8f3e1'; -- Vietnam
  fr_id uuid := '88f66522-69af-47eb-a245-0b132ad4c4a9'; -- France
  it_id uuid := '9965fa36-f233-4f12-97a3-8da36b145e74'; -- Italy
  uk_id uuid := 'b7f3e292-b5e6-457e-9476-a7c1994dcd55'; -- UK
  us_id uuid := 'd140d60f-4424-4c24-9d82-18f254fa401a'; -- US
  au_id uuid := 'e5b07214-2c46-4892-82fb-5359650939e6'; -- Australia

  -- City IDs
  yangon_id uuid := '25b940af-aa1a-414f-82e4-e4a1b470b112';
  mandalay_id uuid := 'f77424cc-40cd-4756-9404-d175bbe20d6b';
  bagan_id uuid := '6adf2633-c8dd-4438-b5cb-5b5270eb7bd8';
  bangkok_id uuid := 'a0fc2343-e7e8-4c7e-9ab1-bc854027a446';
  chiangmai_id uuid := 'd87c50f2-e469-4fe0-9070-0e7a9290728a';
  phuket_id uuid := 'c69bdbe9-106b-4140-b0b7-2c17423dbc9b';
  tokyo_id uuid := '5100c744-7245-47aa-bfc1-085e65fbaf04';
  kyoto_id uuid := '888bc036-b271-4afb-9d68-990146c723e5';
  osaka_id uuid := '31bfa6aa-c83b-4c3d-b22c-876649b3d721';
  seoul_id uuid := '2159130d-b488-4462-b5cf-491167931d3e';
  busan_id uuid := '5252ff10-24f2-4dd1-9a8d-3e06e4d5e573';
  jeju_id uuid := '54fbed48-a943-4c70-ba6a-17817ed9c4f2';
  kl_id uuid := '14813a16-c092-4cbe-8a06-86daa158a037';
  penang_id uuid := '8732b9b8-17c6-43d9-9eee-16801087fc40';
  langkawi_id uuid := '96fc7a7f-acca-4393-bffe-3bc604476d58';
  sgcity_id uuid := '33b2ee6f-5681-415c-b63a-36d266267b77';
  jurong_id uuid := 'c0a57eb9-5df7-4a0a-b4d6-910f863141ae';
  sentosa_id uuid := 'cfb1e27f-a369-4dd0-b5b8-5aa99d23f14c';
  hanoi_id uuid := 'fd33e73f-8741-4bad-a4ac-14681ee93b33';
  hcmc_id uuid := '3e9cbfd4-9751-484a-96aa-c8dd279cbe0c';
  danang_id uuid := '3b69102e-9db7-4a14-a572-43320c2ea4fc';
  paris_id uuid := 'cc64304d-79d4-4912-9156-91bf175c2fc7';
  lyon_id uuid := '6f515463-ac5d-4fea-ac05-95338413320e';
  nice_id uuid := '4966ed98-3333-4996-bd56-7e07a75a6a37';
  rome_id uuid := '1f593f54-d14c-4dd7-b71d-7e750bb28ef3';
  milan_id uuid := '5912d561-2bd5-4cf4-bae7-f9aa54888bf9';
  venice_id uuid := '3b60dd6c-9842-4c56-850f-98b2484ea846';
  london_id uuid := '52995ecb-7726-4ed8-a30a-977ff5ab0f83';
  edinburgh_id uuid := '69a2abc3-934d-4641-96d7-49b118136c7b';
  manchester_id uuid := '78ee2e6a-8aa1-4b8e-a2f0-44b3b0dc8572';
  ny_id uuid := '21f21241-f6e9-45ce-89df-1d25e743fd48';
  la_id uuid := 'a33348bf-1307-4a48-80ab-55f4c95112eb';
  sf_id uuid := '3f3fa280-f888-4dec-b4c9-be384811d480';
  sydney_id uuid := '8fa50bd5-964d-4c84-8ea2-7292587739c5';
  melbourne_id uuid := '2aae01f4-0a06-409d-90c0-5d5933d45f65';
  brisbane_id uuid := 'f65226dd-f004-42df-aeb4-9aeb7f4a827c';

  -- Busline IDs
  bl_mandalay uuid := '4eab109b-f622-4751-b548-d8cc75ed894a'; -- Mandalay Cruiser
  bl_golden uuid := '8f32240f-dc41-4893-af65-4205e5b25063'; -- Golden Express
  bl_asia uuid := 'c6343eb5-78a2-416e-b729-cd7934683e1b'; -- Asia Coach
  bl_sakura uuid := '2e533ea9-f124-45c6-9f7c-a0d1dbc9d72f'; -- Sakura Bus
  bl_han uuid := '8077315d-5af0-412f-9f95-e0f1125a85ef'; -- Han River Coach
  bl_mekong uuid := 'abeca8c2-fd06-462f-b883-38e27f96e9b8'; -- Mekong Shuttle
  bl_riviera uuid := 'befd0500-3d5b-401d-bce0-431f5ea22a1b'; -- Riviera Lines
  bl_roma uuid := '9ea11a2f-1c74-4beb-83de-930b1b4fee72'; -- Roma Travel Bus
  bl_thames uuid := '80d80fcb-cb2e-4692-8181-dd56ec1bfcb8'; -- ThamesLink Coach
  bl_pacific uuid := 'ab48e422-66d6-4d6a-ab19-22aa58ba36c6'; -- Pacific Roadliner
  bl_outback uuid := '0aa47015-2385-4cc4-a33c-6b9e9636f1ee'; -- Outback Cruiser
  bl_lion uuid := '50967a1a-0c83-4713-abfb-c81b64816ba9'; -- Lion City Transit

  new_bus_id uuid;
  base_ts timestamptz := '2026-04-01 06:00:00+00';
BEGIN
  -- ===================== MYANMAR =====================
  -- Mandalay → Bagan
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-MAN-BAG-' || (300+i), 'Mandalay', 'Bagan', bagan_id, mm_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '4 hours',
      15 + i*2, 10 + i, 25 + i*3,
      CASE i%3 WHEN 0 THEN 'Mandalay Cruiser' WHEN 1 THEN 'Golden Express' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%3 WHEN 0 THEN bl_mandalay WHEN 1 THEN bl_golden ELSE bl_asia END);
  END LOOP;

  -- Bagan → Mandalay
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-BAG-MAN-' || (300+i), 'Bagan', 'Mandalay', mandalay_id, mm_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '4 hours',
      15 + i*2, 10 + i, 25 + i*3,
      CASE i%3 WHEN 0 THEN 'Golden Express' WHEN 1 THEN 'Mandalay Cruiser' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%3 WHEN 0 THEN bl_golden WHEN 1 THEN bl_mandalay ELSE bl_asia END);
  END LOOP;

  -- Mandalay → Yangon
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-MAN-YGN-' || (300+i), 'Mandalay', 'Yangon', yangon_id, mm_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '9 hours',
      25 + i*2, 15 + i, 30 + i*2,
      CASE i%3 WHEN 0 THEN 'Mandalay Cruiser' WHEN 1 THEN 'Golden Express' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%3 WHEN 0 THEN bl_mandalay WHEN 1 THEN bl_golden ELSE bl_asia END);
  END LOOP;

  -- Bagan → Yangon
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-BAG-YGN-' || (300+i), 'Bagan', 'Yangon', yangon_id, mm_id,
      base_ts + (i * interval '4 hours'), base_ts + (i * interval '4 hours') + interval '10 hours',
      28 + i*3, 18 + i*2, 28 + i*2,
      CASE i%2 WHEN 0 THEN 'Golden Express' ELSE 'Mandalay Cruiser' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_golden ELSE bl_mandalay END);
  END LOOP;

  -- ===================== THAILAND =====================
  -- Bangkok → Chiang Mai
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-BKK-CNX-' || (300+i), 'Bangkok', 'Chiang Mai', chiangmai_id, th_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '10 hours',
      22 + i*3, 14 + i*2, 35 + i*2,
      CASE i%3 WHEN 0 THEN 'Asia Coach' WHEN 1 THEN 'Golden Express' ELSE 'Mekong Shuttle' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%3 WHEN 0 THEN bl_asia WHEN 1 THEN bl_golden ELSE bl_mekong END);
  END LOOP;

  -- Chiang Mai → Bangkok
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-CNX-BKK-' || (300+i), 'Chiang Mai', 'Bangkok', bangkok_id, th_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '10 hours',
      22 + i*3, 14 + i*2, 35 + i*2,
      CASE i%3 WHEN 0 THEN 'Golden Express' WHEN 1 THEN 'Asia Coach' ELSE 'Mekong Shuttle' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%3 WHEN 0 THEN bl_golden WHEN 1 THEN bl_asia ELSE bl_mekong END);
  END LOOP;

  -- Bangkok → Phuket
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-BKK-HKT-' || (300+i), 'Bangkok', 'Phuket', phuket_id, th_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '12 hours',
      30 + i*3, 20 + i*2, 32 + i*2,
      CASE i%2 WHEN 0 THEN 'Asia Coach' ELSE 'Mekong Shuttle' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_asia ELSE bl_mekong END);
  END LOOP;

  -- Chiang Mai → Phuket
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-CNX-HKT-' || (300+i), 'Chiang Mai', 'Phuket', phuket_id, th_id,
      base_ts + (i * interval '5 hours'), base_ts + (i * interval '5 hours') + interval '16 hours',
      40 + i*3, 25 + i*2, 28 + i*2,
      CASE i%2 WHEN 0 THEN 'Golden Express' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_golden ELSE bl_asia END);
  END LOOP;

  -- ===================== JAPAN =====================
  -- Tokyo → Kyoto
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-TYO-KYO-' || (300+i), 'Tokyo', 'Kyoto', kyoto_id, jp_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '8 hours',
      45 + i*5, 30 + i*3, 30 + i*2,
      CASE i%2 WHEN 0 THEN 'Sakura Bus' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_sakura ELSE bl_asia END);
  END LOOP;

  -- Kyoto → Osaka
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-KYO-OSA-' || (300+i), 'Kyoto', 'Osaka', osaka_id, jp_id,
      base_ts + (i * interval '90 minutes'), base_ts + (i * interval '90 minutes') + interval '1 hour 30 minutes',
      18 + i*3, 12 + i*2, 35 + i*2,
      CASE i%2 WHEN 0 THEN 'Sakura Bus' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_sakura ELSE bl_asia END);
  END LOOP;

  -- Tokyo → Osaka
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-TYO-OSA-' || (300+i), 'Tokyo', 'Osaka', osaka_id, jp_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '9 hours',
      50 + i*5, 35 + i*3, 28 + i*2,
      CASE i%2 WHEN 0 THEN 'Sakura Bus' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_sakura ELSE bl_asia END);
  END LOOP;

  -- ===================== SOUTH KOREA =====================
  -- Seoul → Busan
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-SEL-BUS-' || (300+i), 'Seoul', 'Busan', busan_id, kr_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '4 hours 30 minutes',
      30 + i*4, 20 + i*2, 32 + i*2,
      CASE i%2 WHEN 0 THEN 'Han River Coach' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_han ELSE bl_asia END);
  END LOOP;

  -- Busan → Seoul
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-BUS-SEL-' || (300+i), 'Busan', 'Seoul', seoul_id, kr_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '4 hours 30 minutes',
      30 + i*4, 20 + i*2, 32 + i*2,
      CASE i%2 WHEN 0 THEN 'Han River Coach' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_han ELSE bl_asia END);
  END LOOP;

  -- ===================== MALAYSIA =====================
  -- KL → Penang
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-KL-PEN-' || (300+i), 'Kuala Lumpur', 'Penang', penang_id, my_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '5 hours',
      18 + i*3, 12 + i*2, 35 + i*2,
      CASE i%3 WHEN 0 THEN 'Golden Express' WHEN 1 THEN 'Asia Coach' ELSE 'Lion City Transit' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%3 WHEN 0 THEN bl_golden WHEN 1 THEN bl_asia ELSE bl_lion END);
  END LOOP;

  -- Penang → KL
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-PEN-KL-' || (300+i), 'Penang', 'Kuala Lumpur', kl_id, my_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '5 hours',
      18 + i*3, 12 + i*2, 35 + i*2,
      CASE i%3 WHEN 0 THEN 'Asia Coach' WHEN 1 THEN 'Golden Express' ELSE 'Lion City Transit' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%3 WHEN 0 THEN bl_asia WHEN 1 THEN bl_golden ELSE bl_lion END);
  END LOOP;

  -- ===================== VIETNAM =====================
  -- Hanoi → Da Nang
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-HAN-DAN-' || (300+i), 'Hanoi', 'Da Nang', danang_id, vn_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '14 hours',
      20 + i*3, 12 + i*2, 30 + i*3,
      CASE i%2 WHEN 0 THEN 'Mekong Shuttle' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_mekong ELSE bl_asia END);
  END LOOP;

  -- Da Nang → Ho Chi Minh City
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-DAN-HCM-' || (300+i), 'Da Nang', 'Ho Chi Minh City', hcmc_id, vn_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '18 hours',
      25 + i*3, 15 + i*2, 28 + i*3,
      CASE i%2 WHEN 0 THEN 'Mekong Shuttle' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_mekong ELSE bl_asia END);
  END LOOP;

  -- Hanoi → Ho Chi Minh City
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-HAN-HCM-' || (300+i), 'Hanoi', 'Ho Chi Minh City', hcmc_id, vn_id,
      base_ts + (i * interval '6 hours'), base_ts + (i * interval '6 hours') + interval '30 hours',
      35 + i*5, 22 + i*3, 25 + i*2,
      CASE i%2 WHEN 0 THEN 'Mekong Shuttle' ELSE 'Asia Coach' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_mekong ELSE bl_asia END);
  END LOOP;

  -- ===================== FRANCE =====================
  -- Paris → Lyon
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-PAR-LYO-' || (300+i), 'Paris', 'Lyon', lyon_id, fr_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '5 hours',
      35 + i*5, 22 + i*3, 40 + i*2,
      CASE i%2 WHEN 0 THEN 'Riviera Lines' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_riviera ELSE bl_golden END);
  END LOOP;

  -- Lyon → Nice
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-LYO-NIC-' || (300+i), 'Lyon', 'Nice', nice_id, fr_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '4 hours 30 minutes',
      30 + i*4, 18 + i*2, 38 + i*2,
      CASE i%2 WHEN 0 THEN 'Riviera Lines' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_riviera ELSE bl_golden END);
  END LOOP;

  -- Paris → Nice
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-PAR-NIC-' || (300+i), 'Paris', 'Nice', nice_id, fr_id,
      base_ts + (i * interval '4 hours'), base_ts + (i * interval '4 hours') + interval '10 hours',
      45 + i*5, 28 + i*3, 35 + i*2,
      CASE i%2 WHEN 0 THEN 'Riviera Lines' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_riviera ELSE bl_golden END);
  END LOOP;

  -- ===================== ITALY =====================
  -- Rome → Milan
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-ROM-MIL-' || (300+i), 'Rome', 'Milan', milan_id, it_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '6 hours',
      32 + i*4, 20 + i*2, 38 + i*2,
      CASE i%2 WHEN 0 THEN 'Roma Travel Bus' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_roma ELSE bl_golden END);
  END LOOP;

  -- Rome → Venice
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-ROM-VEN-' || (300+i), 'Rome', 'Venice', venice_id, it_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '7 hours',
      35 + i*4, 22 + i*2, 35 + i*2,
      CASE i%2 WHEN 0 THEN 'Roma Travel Bus' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_roma ELSE bl_golden END);
  END LOOP;

  -- Milan → Venice
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-MIL-VEN-' || (300+i), 'Milan', 'Venice', venice_id, it_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '4 hours',
      25 + i*3, 15 + i*2, 40 + i*2,
      CASE i%2 WHEN 0 THEN 'Roma Travel Bus' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_roma ELSE bl_golden END);
  END LOOP;

  -- ===================== UK =====================
  -- London → Edinburgh
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-LON-EDI-' || (300+i), 'London', 'Edinburgh', edinburgh_id, uk_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '9 hours',
      40 + i*5, 25 + i*3, 42 + i*2,
      CASE i%2 WHEN 0 THEN 'ThamesLink Coach' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_thames ELSE bl_golden END);
  END LOOP;

  -- London → Manchester
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-LON-MAN-' || (300+i), 'London', 'Manchester', manchester_id, uk_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '5 hours',
      30 + i*4, 18 + i*2, 44 + i*2,
      CASE i%2 WHEN 0 THEN 'ThamesLink Coach' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_thames ELSE bl_golden END);
  END LOOP;

  -- Manchester → Edinburgh
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-MAN-EDI-' || (300+i), 'Manchester', 'Edinburgh', edinburgh_id, uk_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '4 hours',
      25 + i*4, 15 + i*2, 40 + i*2,
      CASE i%2 WHEN 0 THEN 'ThamesLink Coach' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_thames ELSE bl_golden END);
  END LOOP;

  -- ===================== US =====================
  -- New York → Los Angeles (long haul)
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-NYC-LA-' || (300+i), 'New York', 'Los Angeles', la_id, us_id,
      base_ts + (i * interval '6 hours'), base_ts + (i * interval '6 hours') + interval '42 hours',
      90 + i*10, 60 + i*5, 30 + i*2,
      CASE i%2 WHEN 0 THEN 'Pacific Roadliner' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_pacific ELSE bl_golden END);
  END LOOP;

  -- San Francisco → Los Angeles
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-SF-LA-' || (300+i), 'San Francisco', 'Los Angeles', la_id, us_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '7 hours',
      45 + i*5, 30 + i*3, 35 + i*2,
      CASE i%2 WHEN 0 THEN 'Pacific Roadliner' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_pacific ELSE bl_golden END);
  END LOOP;

  -- New York → San Francisco
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-NYC-SF-' || (300+i), 'New York', 'San Francisco', sf_id, us_id,
      base_ts + (i * interval '6 hours'), base_ts + (i * interval '6 hours') + interval '40 hours',
      85 + i*10, 55 + i*5, 28 + i*2,
      CASE i%2 WHEN 0 THEN 'Pacific Roadliner' ELSE 'Golden Express' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_pacific ELSE bl_golden END);
  END LOOP;

  -- ===================== AUSTRALIA =====================
  -- Sydney → Melbourne
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-SYD-MEL-' || (300+i), 'Sydney', 'Melbourne', melbourne_id, au_id,
      base_ts + (i * interval '2 hours'), base_ts + (i * interval '2 hours') + interval '11 hours',
      50 + i*5, 32 + i*3, 38 + i*2,
      CASE i%2 WHEN 0 THEN 'Outback Cruiser' ELSE 'Pacific Roadliner' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_outback ELSE bl_pacific END);
  END LOOP;

  -- Sydney → Brisbane
  FOR i IN 0..5 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-SYD-BRI-' || (300+i), 'Sydney', 'Brisbane', brisbane_id, au_id,
      base_ts + (i * interval '3 hours'), base_ts + (i * interval '3 hours') + interval '13 hours',
      55 + i*5, 35 + i*3, 36 + i*2,
      CASE i%2 WHEN 0 THEN 'Outback Cruiser' ELSE 'Pacific Roadliner' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_outback ELSE bl_pacific END);
  END LOOP;

  -- Melbourne → Brisbane
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-MEL-BRI-' || (300+i), 'Melbourne', 'Brisbane', brisbane_id, au_id,
      base_ts + (i * interval '6 hours'), base_ts + (i * interval '6 hours') + interval '20 hours',
      70 + i*8, 45 + i*5, 32 + i*2,
      CASE i%2 WHEN 0 THEN 'Outback Cruiser' ELSE 'Pacific Roadliner' END);
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, CASE i%2 WHEN 0 THEN bl_outback ELSE bl_pacific END);
  END LOOP;

  -- ===================== SINGAPORE (inter-city) =====================
  -- Singapore City → Jurong
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-SGC-JUR-' || (300+i), 'Singapore City', 'Jurong', jurong_id, sg_id,
      base_ts + (i * interval '1 hour'), base_ts + (i * interval '1 hour') + interval '45 minutes',
      5 + i, 3 + i, 45 + i*3,
      'Lion City Transit');
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, bl_lion);
  END LOOP;

  -- Singapore City → Sentosa
  FOR i IN 0..3 LOOP
    new_bus_id := gen_random_uuid();
    INSERT INTO buses (id, bus_code, from_city, to_city, city_id, country_id, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, operator)
    VALUES (new_bus_id, 'B-SGC-SEN-' || (300+i), 'Singapore City', 'Sentosa', sentosa_id, sg_id,
      base_ts + (i * interval '1 hour'), base_ts + (i * interval '1 hour') + interval '30 minutes',
      4 + i, 2 + i, 50 + i*3,
      'Lion City Transit');
    INSERT INTO bus_buslines (bus_id, busline_id) VALUES (new_bus_id, bl_lion);
  END LOOP;

END $$;
