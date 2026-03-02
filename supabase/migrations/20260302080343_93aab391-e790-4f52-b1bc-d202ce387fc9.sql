
DO $$
DECLARE
  mm_id uuid := '3ac2ecb1-3d32-47d1-9e51-c01ed885a0cf';
  th_id uuid := 'b8f631b6-3c24-4645-862d-159211c9c5a6';
  jp_id uuid := 'd0d1a80d-939e-4fd9-b56a-726c63026f22';
  kr_id uuid := '159e6229-a7a3-42f2-a6f5-41c69cc945f2';
  my_id uuid := '7ecb4880-1b84-4029-b232-23ba175d81e8';
  sg_id uuid := '5e95d42b-13b7-4d08-ab16-ec7376ba0307';
  vn_id uuid := '5aed533d-12da-45c7-bc6c-0db6b4c8f3e1';
  fr_id uuid := '88f66522-69af-47eb-a245-0b132ad4c4a9';
  it_id uuid := '9965fa36-f233-4f12-97a3-8da36b145e74';
  uk_id uuid := 'b7f3e292-b5e6-457e-9476-a7c1994dcd55';
  us_id uuid := 'd140d60f-4424-4c24-9d82-18f254fa401a';
  au_id uuid := 'e5b07214-2c46-4892-82fb-5359650939e6';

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

  new_id uuid;
  base_ts timestamptz := '2026-04-01 07:00:00+00';
BEGIN
  -- MYANMAR
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-MAN-BAG-'||(100+i), 'Mandalay','Bagan', bagan_id, mm_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Myanmar Airways' ELSE 'Air KBZ' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '45min', 85+i*10, 55+i*5, 120+i*10, 20);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-BAG-MAN-'||(100+i), 'Bagan','Mandalay', mandalay_id, mm_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Air KBZ' ELSE 'Myanmar Airways' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '45min', 85+i*10, 55+i*5, 120+i*10, 20);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-MAN-YGN-'||(100+i), 'Mandalay','Yangon', yangon_id, mm_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Myanmar Airways' ELSE 'Air KBZ' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '1h10min', 95+i*10, 60+i*5, 150+i*10, 20);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-BAG-YGN-'||(100+i), 'Bagan','Yangon', yangon_id, mm_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Golden Myanmar' ELSE 'Air KBZ' END, base_ts+(i*interval '4h'), base_ts+(i*interval '4h')+interval '1h20min', 100+i*10, 65+i*5, 130+i*10, 20);
  END LOOP;

  -- THAILAND
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-BKK-CNX-'||(100+i), 'Bangkok','Chiang Mai', chiangmai_id, th_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Thai Airways' ELSE 'AirAsia' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h15min', 75+i*10, 50+i*5, 180+i*10, 25);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-CNX-BKK-'||(100+i), 'Chiang Mai','Bangkok', bangkok_id, th_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'AirAsia' ELSE 'Thai Airways' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h15min', 75+i*10, 50+i*5, 180+i*10, 25);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-BKK-HKT-'||(100+i), 'Bangkok','Phuket', phuket_id, th_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Thai Airways' ELSE 'Bangkok Airways' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '1h30min', 90+i*10, 60+i*5, 170+i*10, 25);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-CNX-HKT-'||(100+i), 'Chiang Mai','Phuket', phuket_id, th_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'AirAsia' ELSE 'Bangkok Airways' END, base_ts+(i*interval '4h'), base_ts+(i*interval '4h')+interval '2h', 110+i*10, 70+i*5, 150+i*10, 25);
  END LOOP;

  -- JAPAN
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-TYO-KYO-'||(100+i), 'Tokyo','Kyoto', kyoto_id, jp_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'ANA' ELSE 'Japan Airlines' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h10min', 130+i*15, 85+i*8, 200+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-TYO-OSA-'||(100+i), 'Tokyo','Osaka', osaka_id, jp_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Japan Airlines' ELSE 'ANA' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h15min', 125+i*15, 80+i*8, 200+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-KYO-OSA-'||(100+i), 'Kyoto','Osaka', osaka_id, jp_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'ANA' ELSE 'Peach Aviation' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '35min', 60+i*8, 40+i*5, 180+i*10, 23);
  END LOOP;

  -- SOUTH KOREA
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-SEL-BUS-'||(100+i), 'Seoul','Busan', busan_id, kr_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Korean Air' ELSE 'Asiana Airlines' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '55min', 80+i*10, 50+i*5, 180+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-SEL-JEJ-'||(100+i), 'Seoul','Jeju', jeju_id, kr_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Asiana Airlines' ELSE 'Korean Air' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h05min', 70+i*10, 45+i*5, 190+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-BUS-SEL-'||(100+i), 'Busan','Seoul', seoul_id, kr_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Korean Air' ELSE 'Asiana Airlines' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '55min', 80+i*10, 50+i*5, 180+i*10, 23);
  END LOOP;

  -- MALAYSIA
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-KL-PEN-'||(100+i), 'Kuala Lumpur','Penang', penang_id, my_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Malaysia Airlines' ELSE 'AirAsia' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '55min', 55+i*8, 35+i*5, 180+i*10, 20);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-KL-LGK-'||(100+i), 'Kuala Lumpur','Langkawi', langkawi_id, my_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'AirAsia' ELSE 'Malaysia Airlines' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '1h', 60+i*8, 38+i*5, 170+i*10, 20);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-PEN-KL-'||(100+i), 'Penang','Kuala Lumpur', kl_id, my_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'AirAsia' ELSE 'Malaysia Airlines' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '55min', 55+i*8, 35+i*5, 180+i*10, 20);
  END LOOP;

  -- VIETNAM
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-HAN-DAN-'||(100+i), 'Hanoi','Da Nang', danang_id, vn_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Vietnam Airlines' ELSE 'VietJet Air' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h20min', 65+i*8, 40+i*5, 180+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-HAN-HCM-'||(100+i), 'Hanoi','Ho Chi Minh City', hcmc_id, vn_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Vietnam Airlines' ELSE 'Bamboo Airways' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '2h05min', 80+i*10, 50+i*6, 190+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-DAN-HCM-'||(100+i), 'Da Nang','Ho Chi Minh City', hcmc_id, vn_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'VietJet Air' ELSE 'Vietnam Airlines' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '1h30min', 60+i*8, 38+i*5, 175+i*10, 23);
  END LOOP;

  -- FRANCE
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-PAR-LYO-'||(100+i), 'Paris','Lyon', lyon_id, fr_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Air France' ELSE 'Transavia' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h05min', 90+i*12, 58+i*6, 180+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-PAR-NIC-'||(100+i), 'Paris','Nice', nice_id, fr_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Air France' ELSE 'EasyJet' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '1h30min', 100+i*12, 65+i*6, 175+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-LYO-NIC-'||(100+i), 'Lyon','Nice', nice_id, fr_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Transavia' ELSE 'Air France' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h', 70+i*10, 45+i*5, 170+i*10, 23);
  END LOOP;

  -- ITALY
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-ROM-MIL-'||(100+i), 'Rome','Milan', milan_id, it_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Alitalia' ELSE 'Ryanair' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h10min', 85+i*10, 55+i*6, 185+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-ROM-VEN-'||(100+i), 'Rome','Venice', venice_id, it_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Alitalia' ELSE 'Ryanair' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h15min', 90+i*10, 58+i*6, 180+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-MIL-VEN-'||(100+i), 'Milan','Venice', venice_id, it_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Ryanair' ELSE 'Alitalia' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '50min', 65+i*8, 42+i*5, 175+i*10, 23);
  END LOOP;

  -- UK
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-LON-EDI-'||(100+i), 'London','Edinburgh', edinburgh_id, uk_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'British Airways' ELSE 'EasyJet' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h20min', 95+i*12, 60+i*6, 190+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-LON-MAN-'||(100+i), 'London','Manchester', manchester_id, uk_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'British Airways' ELSE 'Ryanair' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h', 70+i*10, 45+i*5, 195+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-MAN-EDI-'||(100+i), 'Manchester','Edinburgh', edinburgh_id, uk_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'EasyJet' ELSE 'Ryanair' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '1h', 60+i*8, 38+i*5, 180+i*10, 23);
  END LOOP;

  -- US
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-NYC-LA-'||(100+i), 'New York','Los Angeles', la_id, us_id, 'CITY_FLIGHT', CASE i%3 WHEN 0 THEN 'Delta' WHEN 1 THEN 'United' ELSE 'American Airlines' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '5h30min', 200+i*20, 130+i*12, 220+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-NYC-SF-'||(100+i), 'New York','San Francisco', sf_id, us_id, 'CITY_FLIGHT', CASE i%3 WHEN 0 THEN 'United' WHEN 1 THEN 'Delta' ELSE 'JetBlue' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '5h45min', 210+i*20, 135+i*12, 215+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-SF-LA-'||(100+i), 'San Francisco','Los Angeles', la_id, us_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'United' ELSE 'Southwest' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h20min', 90+i*10, 58+i*6, 190+i*10, 23);
  END LOOP;

  -- AUSTRALIA
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-SYD-MEL-'||(100+i), 'Sydney','Melbourne', melbourne_id, au_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Qantas' ELSE 'Virgin Australia' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h30min', 110+i*12, 70+i*6, 200+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-SYD-BRI-'||(100+i), 'Sydney','Brisbane', brisbane_id, au_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Qantas' ELSE 'Jetstar' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h40min', 100+i*12, 65+i*6, 195+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-MEL-BRI-'||(100+i), 'Melbourne','Brisbane', brisbane_id, au_id, 'CITY_FLIGHT', CASE i%2 WHEN 0 THEN 'Virgin Australia' ELSE 'Jetstar' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '2h10min', 120+i*12, 78+i*6, 185+i*10, 23);
  END LOOP;

  -- CROSS-COUNTRY: Bangkok↔Singapore, Bangkok↔KL, KL↔Singapore, Tokyo↔Seoul, London↔Paris, Paris↔Rome
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-BKK-SIN-'||(100+i), 'Bangkok','Singapore City', sgcity_id, sg_id, 'COUNTRY_FLIGHT', CASE i%2 WHEN 0 THEN 'Singapore Airlines' ELSE 'Thai Airways' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '2h30min', 150+i*15, 95+i*8, 200+i*10, 25);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-BKK-KL-'||(100+i), 'Bangkok','Kuala Lumpur', kl_id, my_id, 'COUNTRY_FLIGHT', CASE i%2 WHEN 0 THEN 'AirAsia' ELSE 'Malaysia Airlines' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '2h15min', 120+i*12, 78+i*6, 190+i*10, 25);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-KL-SIN-'||(100+i), 'Kuala Lumpur','Singapore City', sgcity_id, sg_id, 'COUNTRY_FLIGHT', CASE i%2 WHEN 0 THEN 'Malaysia Airlines' ELSE 'Singapore Airlines' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h', 80+i*10, 52+i*5, 200+i*10, 25);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-TYO-SEL-'||(100+i), 'Tokyo','Seoul', seoul_id, kr_id, 'COUNTRY_FLIGHT', CASE i%2 WHEN 0 THEN 'ANA' ELSE 'Korean Air' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '2h30min', 180+i*15, 115+i*8, 200+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-LON-PAR-'||(100+i), 'London','Paris', paris_id, fr_id, 'COUNTRY_FLIGHT', CASE i%2 WHEN 0 THEN 'British Airways' ELSE 'Air France' END, base_ts+(i*interval '2h'), base_ts+(i*interval '2h')+interval '1h15min', 100+i*12, 65+i*6, 200+i*10, 23);
  END LOOP;
  FOR i IN 0..4 LOOP
    new_id := gen_random_uuid();
    INSERT INTO flights (id, flight_code, from_city, to_city, city_id, country_id, type, airline, depart_time, arrive_time, price_per_adult, price_per_child, seats_available, baggage_kg)
    VALUES (new_id, 'F-PAR-ROM-'||(100+i), 'Paris','Rome', rome_id, it_id, 'COUNTRY_FLIGHT', CASE i%2 WHEN 0 THEN 'Air France' ELSE 'Alitalia' END, base_ts+(i*interval '3h'), base_ts+(i*interval '3h')+interval '2h10min', 120+i*12, 78+i*6, 190+i*10, 23);
  END LOOP;
END $$;
