-- SmartFactory MES - Sample Seed Data
-- Run database/schema.sql first, or simply run setup.php in your browser/CLI.
-- Default credentials:
--   Admin:      admin@smartfactory.local / Admin@123
--   Supervisor: supervisor@smartfactory.local / Super@123
--   Operator:   operator@smartfactory.local / Oper@123

USE `smartfactory_mes`;

INSERT INTO `users` (`name`, `email`, `password`, `role`) VALUES
('Alex Mercer', 'admin@smartfactory.local', '$2y$10$Cvk.qdVzb2b6PbJ4FO/T..v8CawkNpEBh8ZuQ9Nhe8/RKupTsF9H6', 'Admin'),
('Elena Rostova', 'supervisor@smartfactory.local', '$2y$10$4AYVIJupYJNLFDobMAUWtuM4DM/uoebFWGzVzqhMfdtIVKcqihnVS', 'Supervisor'),
('Marcus Vance', 'operator@smartfactory.local', '$2y$10$GeymQ6YewcImJT/npvrFvOaKwBUhVx0orG7VLYcxjT2l66tEfuDDe', 'Operator'),
('Priya Nair', 'priya.operator@smartfactory.local', '$2y$10$GeymQ6YewcImJT/npvrFvOaKwBUhVx0orG7VLYcxjT2l66tEfuDDe', 'Operator');

INSERT INTO `machines` (`machine_name`, `machine_code`, `machine_type`, `status`, `location`) VALUES
('CNC Milling Center Alpha', 'CNC-001', 'CNC Mill', 'Active', 'Bay A - Line 1'),
('Hydraulic Press 250T', 'HYD-002', 'Hydraulic Press', 'Active', 'Bay A - Line 2'),
('Robotic Weld Cell R4', 'WLD-003', 'Welding Robot', 'Maintenance', 'Bay B - Line 1'),
('Injection Molder M12', 'INJ-004', 'Injection Molder', 'Active', 'Bay B - Line 2'),
('Laser Cutter L800', 'LSR-005', 'Fiber Laser', 'Idle', 'Bay C - Line 1'),
('Automated Assembly Line 3', 'ASM-006', 'Assembly Line', 'Active', 'Bay C - Line 2');

INSERT INTO `work_orders`
(`order_number`, `product_name`, `quantity`, `completed_quantity`, `machine_id`, `assigned_operator`, `priority`, `status`, `start_date`, `due_date`) VALUES
('WO-2026-0001', 'Precision Gearbox Housing', 200, 200, 1, 3, 'High', 'Completed', DATE_SUB(CURDATE(), INTERVAL 5 DAY), DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
('WO-2026-0002', 'Reinforced Chassis Bracket', 500, 340, 2, 4, 'Critical', 'In Progress', DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 3 DAY)),
('WO-2026-0003', 'Polymer Valve Casing', 1000, 620, 4, 3, 'Medium', 'In Progress', DATE_SUB(CURDATE(), INTERVAL 1 DAY), DATE_ADD(CURDATE(), INTERVAL 5 DAY)),
('WO-2026-0004', 'Stainless Exhaust Flange', 300, 0, 5, 4, 'Low', 'Pending', CURDATE(), DATE_ADD(CURDATE(), INTERVAL 7 DAY)),
('WO-2026-0005', 'Tubular Subframe Assembly', 150, 45, 3, 3, 'High', 'On Hold', DATE_SUB(CURDATE(), INTERVAL 3 DAY), DATE_ADD(CURDATE(), INTERVAL 3 DAY)),
('WO-2026-0006', 'Drive Control Module', 400, 400, 6, 4, 'Medium', 'Completed', DATE_SUB(CURDATE(), INTERVAL 5 DAY), CURDATE());

INSERT INTO `production_logs`
(`work_order_id`, `produced_quantity`, `rejected_quantity`, `notes`, `recorded_by`, `created_at`) VALUES
(1, 120, 3, 'Shift A run completed within tolerance.', 3, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(1, 80, 1, 'Final batch inspected and passed QA.', 3, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(2, 190, 5, 'Die alignment verified after 100 strokes.', 4, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(2, 150, 2, 'Steady cycle time at 14s/unit.', 4, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 320, 6, 'Resin batch #44B loaded; minor flash on 6 units.', 3, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 300, 4, 'Temperature stabilized at 215C.', 3, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(5, 45, 2, 'Paused due to weld torch cooling fault.', 3, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(6, 400, 3, 'Full automated run completed on schedule.', 4, DATE_SUB(NOW(), INTERVAL 6 HOUR));

INSERT INTO `downtime_logs`
(`machine_id`, `reason`, `description`, `start_time`, `end_time`, `status`, `recorded_by`) VALUES
(3, 'Torch Coolant Leak', 'Primary cooling line pressure dropped below threshold; technician replacing manifold seal.', DATE_SUB(NOW(), INTERVAL 4 HOUR), NULL, 'Active', 3),
(1, 'Spindle Tool Calibration', 'Scheduled tool-changer recalibration after 500 operating hours.', DATE_SUB(NOW(), INTERVAL 72 HOUR), DATE_SUB(NOW(), INTERVAL 70 HOUR), 'Resolved', 2),
(2, 'Hydraulic Sensor Fault', 'Pressure transducer replaced and tested at 250T.', DATE_SUB(NOW(), INTERVAL 48 HOUR), DATE_SUB(NOW(), INTERVAL 46 HOUR), 'Resolved', 1);
