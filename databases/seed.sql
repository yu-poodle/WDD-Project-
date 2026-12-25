-- Active: 1796749346055@@127.0.0.1@3307@world_hotels
USE world_hotels;

INSERT INTO roles (role_name) VALUES ('standard'), ('admin');

INSERT INTO users (role_id, full_name, email, password_hash)
VALUES (2, 'Admin', 'admin@example.com', '32768:8:1$CvBGmBBFBWhr95A7$158a10ec90eb42325ece3a5b57be703f4b184f01cc6eadeca0df78e36c18a4d3bd8b530dc36a48f34de1b04e5c43ad1c0283e9f438b7f7821fd50d5cef9892e0');

INSERT INTO cities (name) VALUES
('Aberdeen'),('Belfast'),('Birmingham'),('Bristol'),('Cardiff'),
('Edinburgh'),('Glasgow'),('London'),('Manchester'),('New Castle'),
('Norwich'),('Nottingham'),('Oxford'),('Plymouth'),('Swansea'),
('Bournemouth'),('Kent');

INSERT INTO hotels (city_id, name, capacity)
SELECT c.city_id, CONCAT('World Hotels ', c.name), v.cap
FROM cities c
JOIN (
  SELECT 'Aberdeen' n, 90 cap UNION ALL SELECT 'Belfast',80
  UNION ALL SELECT 'Birmingham',110 UNION ALL SELECT 'Bristol',100
  UNION ALL SELECT 'Cardiff',90 UNION ALL SELECT 'Edinburgh',120
  UNION ALL SELECT 'Glasgow',140 UNION ALL SELECT 'London',160
  UNION ALL SELECT 'Manchester',150 UNION ALL SELECT 'New Castle',90
  UNION ALL SELECT 'Norwich',90 UNION ALL SELECT 'Nottingham',110
  UNION ALL SELECT 'Oxford',90 UNION ALL SELECT 'Plymouth',80
  UNION ALL SELECT 'Swansea',70 UNION ALL SELECT 'Bournemouth',90
  UNION ALL SELECT 'Kent',100
) v ON v.n = c.name;

INSERT INTO room_types
(name, price_multiplier, max_guests, extra_guest_pct, hotel_share_pct) VALUES
('Standard', 1.00, 1, 0,  30),
('Double',   1.20, 2, 10, 50),
('Family',   1.50, 4, 0,  20);

INSERT INTO rooms (hotel_id, type_id, room_number)
WITH RECURSIVE n AS (
  SELECT 1 AS i UNION ALL SELECT i + 1 FROM n WHERE i < 160
)
SELECT h.hotel_id,
       CASE WHEN n.i <= h.capacity * 0.30 THEN 1
            WHEN n.i <= h.capacity * 0.80 THEN 2
            ELSE 3 END,
       n.i
FROM hotels h
JOIN n ON n.i <= h.capacity;

INSERT INTO features (name) VALUES
('Wifi'),('TV'),('Mini-bar'),('Breakfast'),('Air conditioning'),('Tea/coffee maker');

INSERT INTO room_type_features (type_id, feature_id)
SELECT t.type_id, f.feature_id
FROM room_types t JOIN features f
WHERE (t.name = 'Standard' AND f.name IN ('Wifi','TV','Tea/coffee maker'))
   OR (t.name = 'Double'   AND f.name IN ('Wifi','TV','Tea/coffee maker','Mini-bar','Breakfast'))
   OR (t.name = 'Family'   AND f.name IN ('Wifi','TV','Tea/coffee maker','Mini-bar','Breakfast','Air conditioning'));

INSERT INTO seasons (name) VALUES ('peak'), ('off-peak');

INSERT INTO season_months (month_no, season_id)
SELECT m.n, IF(m.n IN (4,5,6,7,8,11,12), 1, 2)
FROM (SELECT 1 n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12) m;

INSERT INTO hotel_rates (hotel_id, season_id, standard_rate)
SELECT h.hotel_id, s.season_id,
       IF(s.name = 'peak', v.peak, v.off)
FROM hotels h
JOIN cities c ON c.city_id = h.city_id
JOIN seasons s
JOIN (
  SELECT 'Aberdeen' n,140 peak,70 off UNION ALL SELECT 'Belfast',130,70
  UNION ALL SELECT 'Birmingham',150,75 UNION ALL SELECT 'Bristol',140,70
  UNION ALL SELECT 'Cardiff',130,70 UNION ALL SELECT 'Edinburgh',160,80
  UNION ALL SELECT 'Glasgow',150,75 UNION ALL SELECT 'London',200,100
  UNION ALL SELECT 'Manchester',180,90 UNION ALL SELECT 'New Castle',120,70
  UNION ALL SELECT 'Norwich',130,70 UNION ALL SELECT 'Nottingham',130,70
  UNION ALL SELECT 'Oxford',180,90 UNION ALL SELECT 'Plymouth',180,90
  UNION ALL SELECT 'Swansea',130,70 UNION ALL SELECT 'Bournemouth',130,70
  UNION ALL SELECT 'Kent',140,80
) v ON v.n = c.name;

INSERT INTO currencies (currency_code, name, symbol, rate_per_gbp) VALUES
('GBP','British Pound','£',1.000000),
('USD','US Dollar','$',1.270000),
('EUR','Euro','€',1.170000),
('JPY','Japanese Yen','¥',190.000000),
('AUD','Australian Dollar','A$',1.950000),
('INR','Indian Rupee','₹',106.000000);

INSERT INTO advance_discounts (min_days, max_days, discount_pct) VALUES
(80, 90, 30), (60, 79, 20), (45, 59, 10), (0, 44, 0);

INSERT INTO cancellation_rules (min_days, max_days, charge_pct) VALUES
(60, 9999, 0), (30, 59, 50), (0, 29, 100);

INSERT INTO hotel_costs (hotel_id, cost_month, cost_gbp)
WITH RECURSIVE m AS (
  SELECT DATE('2026-12-01') AS d
  UNION ALL SELECT d + INTERVAL 1 MONTH FROM m WHERE d < '2027-12-01'
)
SELECT h.hotel_id, m.d, h.capacity * 1200
FROM hotels h CROSS JOIN m;