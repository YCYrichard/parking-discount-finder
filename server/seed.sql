-- ============================================================================
--  PLACEHOLDER DATA — NOT REAL PARKING POLICIES. DO NOT LAUNCH WITH THIS.
--
--  The spec references seed_malls_and_discount_policies.sql (8 malls + 4
--  hypermarkets, researched) which was not supplied. These rows exist only so
--  the app runs end to end and exercises every policy_type branch. Every name,
--  coordinate, threshold, and rate below is invented. Replace wholesale before
--  any public launch.
-- ============================================================================

SET NAMES utf8mb4;   -- see schema.sql: without this, UTF-8 loads as latin1

USE parking_info;

DELETE FROM malls;   -- cascades to mall_discount_policies
ALTER TABLE malls AUTO_INCREMENT = 1;

INSERT INTO malls (name, address, lat, lng, city, category, online_payment_provider, online_payment_url) VALUES
  ('[PLACEHOLDER] Xinyi Department Store', '100 Example Rd, Xinyi Dist', 25.0330000, 121.5654000, 'Taipei', 'department_store', 'ParkPay', 'https://example.invalid/parkpay'),
  ('[PLACEHOLDER] Riverside Mall',         '200 Example Rd, Zhongshan Dist', 25.0520000, 121.5200000, 'Taipei', 'mall', NULL, NULL),
  ('[PLACEHOLDER] Northgate Hypermarket',  '300 Example Rd, Shilin Dist', 25.0880000, 121.5250000, 'Taipei', 'hypermarket', NULL, NULL),
  ('[PLACEHOLDER] Harbour Outlet',         '400 Example Rd, Banqiao Dist', 25.0140000, 121.4670000, 'New Taipei', 'outlet', 'ParkPay', 'https://example.invalid/parkpay'),
  ('[PLACEHOLDER] Southside Store',        '500 Example Rd, Da''an Dist', 25.0260000, 121.5430000, 'Taipei', 'department_store', NULL, NULL);

-- Cars: one policy per mall, covering all three policy_type branches.
INSERT INTO mall_discount_policies
  (mall_id, vehicle_type, policy_type, spend_threshold, minutes_granted, max_free_minutes,
   base_rate_weekday, base_rate_weekend, notes, source_url, last_verified_at) VALUES
  (1, 'car', 'spend_threshold',  500,  60,  240, 40, 60, 'PLACEHOLDER: NT$500 spend = 1hr free, stacks to a 4hr cap.', NULL, '2026-08-01'),
  (2, 'car', 'spend_threshold', 1000, 120, NULL, 30, 50, 'PLACEHOLDER: NT$1000 spend = 2hr free, no stated cap.',     NULL, '2026-08-01'),
  (3, 'car', 'free_unlimited',  NULL, NULL,  120, 20, 20, 'PLACEHOLDER: 2hr free for all shoppers, no spend needed.',  NULL, '2026-08-01'),
  (4, 'car', 'membership_points', NULL, NULL, 180, 40, 60, 'PLACEHOLDER: redeem via membership points at the service counter — amount varies by tier.', NULL, '2026-08-01'),
  (5, 'car', 'spend_threshold',  300,  30,   90, 50, 70, 'PLACEHOLDER: NT$300 spend = 30min free, stacks to 90min.',   NULL, '2026-08-01');

-- One motorcycle policy, so the vehicle_type switch has something to switch to.
INSERT INTO mall_discount_policies
  (mall_id, vehicle_type, policy_type, spend_threshold, minutes_granted, max_free_minutes,
   base_rate_weekday, base_rate_weekend, notes, source_url, last_verified_at) VALUES
  (1, 'motorcycle', 'spend_threshold', 300, 120, 480, 10, 20, 'PLACEHOLDER: NT$300 spend = 2hr free for scooters.', NULL, '2026-08-01');
