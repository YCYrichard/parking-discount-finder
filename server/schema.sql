-- Parking Discount Finder — Phase 0 schema.
-- Requires MySQL 5.7.6+ for ST_Distance_Sphere (used by the /malls?near and /nearest queries).

-- Force the connection charset: clients (incl. the MySQL 8.4 CLI) can default to latin1,
-- which silently double-encodes UTF-8 on load and corrupts Chinese mall names.
SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS parking_info
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE parking_info;

CREATE TABLE IF NOT EXISTS malls (
  id                      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name                    VARCHAR(128) NOT NULL,
  address                 VARCHAR(255),
  lat                     DECIMAL(10,7) NOT NULL,
  lng                     DECIMAL(10,7) NOT NULL,
  city                    VARCHAR(64),
  category                ENUM('department_store','mall','outlet','hypermarket') NOT NULL,
  online_payment_provider VARCHAR(64)  NULL,   -- e.g. 'ParkPay'; NULL if no known portal
  online_payment_url      VARCHAR(512) NULL,
  created_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Reference data, not authoritative — policies change and vary by branch and card tier.
CREATE TABLE IF NOT EXISTS mall_discount_policies (
  id                INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  mall_id           INT UNSIGNED NOT NULL,
  vehicle_type      ENUM('car','motorcycle') NOT NULL DEFAULT 'car',
  policy_type       ENUM('spend_threshold','membership_points','free_unlimited') NOT NULL,
  spend_threshold   INT UNSIGNED NULL,   -- NT$; NULL unless policy_type='spend_threshold'
  minutes_granted   INT UNSIGNED NULL,   -- minutes earned per threshold reached
  max_free_minutes  INT UNSIGNED NULL,   -- NULL = uncapped
  base_rate_weekday INT UNSIGNED NULL,   -- NT$/hr; unused in Phase 0, feeds the deferred timer
  base_rate_weekend INT UNSIGNED NULL,
  notes             TEXT,
  source_url        VARCHAR(512),
  last_verified_at  DATE,
  FOREIGN KEY (mall_id) REFERENCES malls(id) ON DELETE CASCADE,
  UNIQUE KEY uniq_mall_vehicle (mall_id, vehicle_type)
) ENGINE=InnoDB;

-- ponytail: one row per (mall, vehicle) models only linear repeating tiers — NT$X buys Y
-- minutes, repeatedly, up to a cap. Genuinely stepped policies (NT$500=1hr but NT$1000=3hr)
-- cannot be represented. Upgrade path: a policy_tiers(policy_id, min_spend, minutes) child
-- table, with the calculator picking the highest matching row. Re-check this the moment the
-- researched seed data lands — Costco/Far Eastern-style terms are the likely first casualty.
