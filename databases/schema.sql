CREATE DATABASE IF NOT EXISTS world_hotels
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE world_hotels;

CREATE TABLE roles (
  role_id   TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  role_name VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE users (
  user_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  role_id       TINYINT UNSIGNED NOT NULL DEFAULT 1,
  full_name     VARCHAR(100) NOT NULL,
  email         VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  phone         VARCHAR(20) NULL,
  is_active     BOOLEAN NOT NULL DEFAULT TRUE,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_role FOREIGN KEY (role_id)
    REFERENCES roles(role_id)
);

CREATE TABLE cities (
  city_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name    VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE hotels (
  hotel_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  city_id   INT UNSIGNED NOT NULL,
  name      VARCHAR(100) NOT NULL,
  capacity  SMALLINT UNSIGNED NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_hotels_city FOREIGN KEY (city_id)
    REFERENCES cities(city_id)
);

CREATE TABLE room_types (
  type_id          TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name             VARCHAR(30) NOT NULL UNIQUE,
  price_multiplier DECIMAL(4,2) NOT NULL,
  max_guests       TINYINT UNSIGNED NOT NULL,
  extra_guest_pct  DECIMAL(5,2) NOT NULL DEFAULT 0,
  hotel_share_pct  DECIMAL(5,2) NOT NULL
);

CREATE TABLE rooms (
  room_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  hotel_id    INT UNSIGNED NOT NULL,
  type_id     TINYINT UNSIGNED NOT NULL,
  room_number SMALLINT UNSIGNED NOT NULL,
  status      ENUM('available','booked','maintenance') NOT NULL DEFAULT 'available',
  UNIQUE KEY uq_hotel_room (hotel_id, room_number),
  CONSTRAINT fk_rooms_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id),
  CONSTRAINT fk_rooms_type  FOREIGN KEY (type_id)  REFERENCES room_types(type_id)
);

CREATE TABLE features (
  feature_id TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE room_type_features (
  type_id    TINYINT UNSIGNED NOT NULL,
  feature_id TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (type_id, feature_id),
  CONSTRAINT fk_rtf_type    FOREIGN KEY (type_id)    REFERENCES room_types(type_id),
  CONSTRAINT fk_rtf_feature FOREIGN KEY (feature_id) REFERENCES features(feature_id)
);

CREATE TABLE seasons (
  season_id TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name      VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE season_months (
  month_no  TINYINT UNSIGNED PRIMARY KEY,
  season_id TINYINT UNSIGNED NOT NULL,
  CONSTRAINT chk_month CHECK (month_no BETWEEN 1 AND 12),
  CONSTRAINT fk_sm_season FOREIGN KEY (season_id) REFERENCES seasons(season_id)
);

CREATE TABLE hotel_rates (
  hotel_id      INT UNSIGNED NOT NULL,
  season_id     TINYINT UNSIGNED NOT NULL,
  standard_rate DECIMAL(8,2) NOT NULL,
  PRIMARY KEY (hotel_id, season_id),
  CONSTRAINT fk_hr_hotel  FOREIGN KEY (hotel_id)  REFERENCES hotels(hotel_id),
  CONSTRAINT fk_hr_season FOREIGN KEY (season_id) REFERENCES seasons(season_id)
);

CREATE TABLE currencies (
  currency_code CHAR(3) PRIMARY KEY,
  name          VARCHAR(40) NOT NULL,
  symbol        VARCHAR(5) NOT NULL,
  rate_per_gbp  DECIMAL(12,6) NOT NULL,
  updated_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT chk_rate CHECK (rate_per_gbp > 0)
);

CREATE TABLE advance_discounts (
  discount_id  TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  min_days     SMALLINT UNSIGNED NOT NULL,
  max_days     SMALLINT UNSIGNED NOT NULL,
  discount_pct DECIMAL(5,2) NOT NULL,
  CONSTRAINT chk_disc_range CHECK (min_days <= max_days),
  CONSTRAINT chk_disc_pct   CHECK (discount_pct BETWEEN 0 AND 100)
);

CREATE TABLE cancellation_rules (
  rule_id    TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  min_days   SMALLINT UNSIGNED NOT NULL,
  max_days   SMALLINT UNSIGNED NOT NULL,
  charge_pct DECIMAL(5,2) NOT NULL,
  CONSTRAINT chk_canc_range CHECK (min_days <= max_days),
  CONSTRAINT chk_canc_pct   CHECK (charge_pct BETWEEN 0 AND 100)
);

CREATE TABLE bookings (
  booking_id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id                 INT UNSIGNED NOT NULL,
  hotel_id                INT UNSIGNED NOT NULL,
  currency_code           CHAR(3) NOT NULL DEFAULT 'GBP',
  exchange_rate           DECIMAL(12,6) NOT NULL DEFAULT 1,
  check_in                DATE NOT NULL,
  check_out               DATE NOT NULL,
  discount_pct            DECIMAL(5,2) NOT NULL DEFAULT 0,
  total_gbp               DECIMAL(10,2) NOT NULL,
  status                  ENUM('confirmed','cancelled') NOT NULL DEFAULT 'confirmed',
  booked_at               TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  cancelled_at            TIMESTAMP NULL,
  cancellation_charge_gbp DECIMAL(10,2) NOT NULL DEFAULT 0,
  CONSTRAINT chk_stay CHECK (check_out > check_in
                             AND DATEDIFF(check_out, check_in) <= 30),
  CONSTRAINT fk_bk_user     FOREIGN KEY (user_id)       REFERENCES users(user_id),
  CONSTRAINT fk_bk_hotel    FOREIGN KEY (hotel_id)      REFERENCES hotels(hotel_id),
  CONSTRAINT fk_bk_currency FOREIGN KEY (currency_code) REFERENCES currencies(currency_code)
) AUTO_INCREMENT = 100001;

CREATE TABLE booking_rooms (
  booking_room_id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  booking_id              INT UNSIGNED NOT NULL,
  room_id                 INT UNSIGNED NOT NULL,
  guests                  TINYINT UNSIGNED NOT NULL DEFAULT 1,
  unit_price_gbp          DECIMAL(8,2) NOT NULL,
  extra_guest_charge_gbp  DECIMAL(8,2) NOT NULL DEFAULT 0,
  UNIQUE KEY uq_booking_room (booking_id, room_id),
  CONSTRAINT chk_guests CHECK (guests BETWEEN 1 AND 4),
  CONSTRAINT fk_br_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
  CONSTRAINT fk_br_room    FOREIGN KEY (room_id)    REFERENCES rooms(room_id)
);

CREATE TABLE payments (
  payment_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  booking_id  INT UNSIGNED NOT NULL,
  amount_gbp  DECIMAL(10,2) NOT NULL,
  method      ENUM('card','paypal') NOT NULL DEFAULT 'card',
  status      ENUM('paid','refunded','failed') NOT NULL DEFAULT 'paid',
  paid_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_pay_amount CHECK (amount_gbp >= 0),
  CONSTRAINT fk_pay_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

CREATE TABLE hotel_costs (
  hotel_id   INT UNSIGNED NOT NULL,
  cost_month DATE NOT NULL,
  cost_gbp   DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (hotel_id, cost_month),
  CONSTRAINT chk_cost_first CHECK (DAY(cost_month) = 1),
  CONSTRAINT chk_cost_amt   CHECK (cost_gbp >= 0),
  CONSTRAINT fk_hc_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id)
);

CREATE TABLE audit_log (
  log_id     BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id    INT UNSIGNED NULL,
  action     VARCHAR(50) NOT NULL,
  entity     VARCHAR(50) NULL,
  entity_id  INT UNSIGNED NULL,
  ip_address VARCHAR(45) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_audit_user (user_id),
  CONSTRAINT fk_audit_user FOREIGN KEY (user_id)
    REFERENCES users(user_id) ON DELETE SET NULL
);