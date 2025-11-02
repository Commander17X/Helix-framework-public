-- Helix-Core Complete Database Setup
-- Run this SQL script to set up all database tables for a complete server

-- Create database (uncomment and modify if needed)
-- CREATE DATABASE IF NOT EXISTS `helix_core` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE `helix_core`;

-- =============================================================================
-- CORE PLAYER SYSTEM
-- =============================================================================

CREATE TABLE IF NOT EXISTS `players` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `steam_id` varchar(50) NOT NULL,
    `license` varchar(100) DEFAULT NULL,
    `discord_id` varchar(50) DEFAULT NULL,
    `fivem_id` varchar(50) DEFAULT NULL,
    `first_join` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_join` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `playtime` int(11) DEFAULT 0,
    `name` varchar(100) DEFAULT NULL,
    `position` text DEFAULT NULL,
    `model` varchar(100) DEFAULT 'mp_m_freemode_01',
    `health` int(11) DEFAULT 200,
    `armor` int(11) DEFAULT 0,
    `hunger` float DEFAULT 100.0,
    `thirst` float DEFAULT 100.0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `steam_id` (`steam_id`),
    KEY `license` (`license`),
    KEY `discord_id` (`discord_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- INVENTORY SYSTEM
-- =============================================================================

CREATE TABLE IF NOT EXISTS `items` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `name` varchar(50) NOT NULL,
    `label` varchar(100) NOT NULL,
    `description` text,
    `category` varchar(50) NOT NULL DEFAULT 'misc',
    `weight` float NOT NULL DEFAULT 0,
    `price` int(11) NOT NULL DEFAULT 0,
    `rare` tinyint(1) NOT NULL DEFAULT 0,
    `can_remove` tinyint(1) NOT NULL DEFAULT 1,
    `usable` tinyint(1) NOT NULL DEFAULT 0,
    `max_amount` int(11) NOT NULL DEFAULT 100,
    `metadata` text,
    PRIMARY KEY (`id`),
    UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `player_inventory` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `player_id` int(11) NOT NULL,
    `item` varchar(50) NOT NULL,
    `amount` int(11) NOT NULL DEFAULT 1,
    `slot` int(11) DEFAULT NULL,
    `metadata` text DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `player_id` (`player_id`),
    KEY `item` (`item`),
    CONSTRAINT `fk_inventory_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- JOBS & ECONOMY SYSTEM
-- =============================================================================

CREATE TABLE IF NOT EXISTS `jobs` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `name` varchar(50) NOT NULL,
    `label` varchar(100) NOT NULL,
    `whitelisted` tinyint(1) DEFAULT 0,
    `grades` text NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `player_jobs` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `player_id` int(11) NOT NULL,
    `job` varchar(50) NOT NULL DEFAULT 'unemployed',
    `grade` int(11) NOT NULL DEFAULT 0,
    `duty` tinyint(1) NOT NULL DEFAULT 0,
    `salary_count` int(11) DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `player_id` (`player_id`),
    KEY `job` (`job`),
    CONSTRAINT `fk_jobs_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `player_accounts` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `player_id` int(11) NOT NULL,
    `balance` int(11) NOT NULL DEFAULT 0,
    `account_type` varchar(20) NOT NULL DEFAULT 'personal',
    `account_number` varchar(20) DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `player_id` (`player_id`),
    KEY `account_number` (`account_number`),
    CONSTRAINT `fk_accounts_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- VEHICLES SYSTEM
-- =============================================================================

CREATE TABLE IF NOT EXISTS `vehicles` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `model` varchar(50) NOT NULL,
    `name` varchar(100) NOT NULL,
    `category` varchar(50) NOT NULL DEFAULT 'car',
    `price` int(11) NOT NULL DEFAULT 0,
    `dealer` varchar(100) DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `model` (`model`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `player_vehicles` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `player_id` int(11) NOT NULL,
    `model` varchar(50) NOT NULL,
    `plate` varchar(20) NOT NULL,
    `garage` varchar(50) DEFAULT 'default',
    `fuel` float DEFAULT 100.0,
    `engine` float DEFAULT 1000.0,
    `body` float DEFAULT 1000.0,
    `mods` text,
    `stored` tinyint(1) DEFAULT 1,
    `purchased_at` datetime DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `plate` (`plate`),
    KEY `player_id` (`player_id`),
    CONSTRAINT `fk_player_vehicles` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `garages` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `name` varchar(100) NOT NULL,
    `type` varchar(50) NOT NULL DEFAULT 'public',
    `location` text NOT NULL,
    `spawn_point` text,
    `marker` text,
    `blip` text,
    PRIMARY KEY (`id`),
    UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- HOUSING SYSTEM
-- =============================================================================

CREATE TABLE IF NOT EXISTS `properties` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `name` varchar(100) NOT NULL,
    `type` varchar(50) NOT NULL DEFAULT 'house',
    `price` int(11) NOT NULL DEFAULT 0,
    `entrance` text NOT NULL,
    `exit_location` text,
    `garage` text,
    `wardrobe` text,
    `storage` text,
    `owner` varchar(100) DEFAULT NULL,
    `rented` tinyint(1) DEFAULT 0,
    `rent_price` int(11) DEFAULT 0,
    `locked` tinyint(1) DEFAULT 1,
    `furnished` tinyint(1) DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `property_keys` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `property_id` int(11) NOT NULL,
    `player_id` int(11) NOT NULL,
    `key_type` varchar(20) NOT NULL DEFAULT 'guest',
    PRIMARY KEY (`id`),
    KEY `property_id` (`property_id`),
    KEY `player_id` (`player_id`),
    CONSTRAINT `fk_property_keys` FOREIGN KEY (`property_id`) REFERENCES `properties` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_property_keys_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- SHOPS SYSTEM
-- =============================================================================

CREATE TABLE IF NOT EXISTS `shops` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `name` varchar(100) NOT NULL,
    `type` varchar(50) NOT NULL DEFAULT 'general',
    `owner` varchar(100) DEFAULT NULL,
    `location` text,
    `blip` int(11) DEFAULT NULL,
    `marker` text,
    `npc` text,
    PRIMARY KEY (`id`),
    UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `shop_items` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `shop_id` int(11) NOT NULL,
    `item` varchar(50) NOT NULL,
    `price` int(11) NOT NULL DEFAULT 0,
    `stock` int(11) NOT NULL DEFAULT -1,
    PRIMARY KEY (`id`),
    KEY `shop_id` (`shop_id`),
    KEY `item` (`item`),
    CONSTRAINT `fk_shop_items` FOREIGN KEY (`shop_id`) REFERENCES `shops` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- STAFF SYSTEM
-- =============================================================================

CREATE TABLE IF NOT EXISTS `staff_members` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `player_id` int(11) NOT NULL,
    `staff_level` int(11) NOT NULL DEFAULT 1,
    `department` varchar(50) NOT NULL DEFAULT 'general',
    `hire_date` datetime DEFAULT CURRENT_TIMESTAMP,
    `last_active` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `total_duty_time` int(11) DEFAULT 0,
    `actions_count` int(11) DEFAULT 0,
    `warnings` int(11) DEFAULT 0,
    `is_active` tinyint(1) DEFAULT 1,
    PRIMARY KEY (`id`),
    UNIQUE KEY `player_id` (`player_id`),
    KEY `department` (`department`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `staff_duty` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `staff_id` int(11) NOT NULL,
    `clock_in_time` datetime DEFAULT CURRENT_TIMESTAMP,
    `clock_out_time` datetime DEFAULT NULL,
    `total_time` int(11) DEFAULT 0,
    `actions_performed` int(11) DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `staff_id` (`staff_id`),
    CONSTRAINT `fk_staff_duty` FOREIGN KEY (`staff_id`) REFERENCES `staff_members` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `staff_logs` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `staff_id` int(11) NOT NULL,
    `action` varchar(100) NOT NULL,
    `target_player` int(11) DEFAULT NULL,
    `target_identifier` varchar(100) DEFAULT NULL,
    `details` text,
    `location` varchar(100) DEFAULT NULL,
    `timestamp` datetime DEFAULT CURRENT_TIMESTAMP,
    `severity` enum('low','medium','high','critical') DEFAULT 'low',
    PRIMARY KEY (`id`),
    KEY `staff_id` (`staff_id`),
    KEY `action` (`action`),
    KEY `timestamp` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- WEBSTORE SYSTEM
-- =============================================================================

CREATE TABLE IF NOT EXISTS `webstore_packages` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `package_id` varchar(50) NOT NULL,
    `name` varchar(100) NOT NULL,
    `description` text,
    `price` decimal(10,2) NOT NULL,
    `currency` varchar(10) NOT NULL DEFAULT 'USD',
    `items` text NOT NULL,
    `is_active` tinyint(1) DEFAULT 1,
    `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `package_id` (`package_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `webstore_deliveries` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `transaction_id` varchar(100) NOT NULL,
    `player_identifier` varchar(100) NOT NULL,
    `package_id` varchar(50) NOT NULL,
    `items_delivered` text,
    `status` enum('pending','processing','completed','failed') DEFAULT 'pending',
    `delivered_at` datetime DEFAULT NULL,
    `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `transaction_id` (`transaction_id`),
    KEY `player_identifier` (`player_identifier`),
    KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- LOGGING & MONITORING
-- =============================================================================

CREATE TABLE IF NOT EXISTS `server_logs` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `level` enum('INFO','WARN','ERROR','FATAL','DEBUG') NOT NULL,
    `message` text NOT NULL,
    `source` varchar(100) DEFAULT NULL,
    `timestamp` datetime DEFAULT CURRENT_TIMESTAMP,
    `metadata` text,
    PRIMARY KEY (`id`),
    KEY `level` (`level`),
    KEY `timestamp` (`timestamp`),
    KEY `source` (`source`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `player_logs` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `player_id` int(11) NOT NULL,
    `action` varchar(100) NOT NULL,
    `details` text,
    `location` varchar(100) DEFAULT NULL,
    `timestamp` datetime DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `player_id` (`player_id`),
    KEY `action` (`action`),
    KEY `timestamp` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- SYSTEM TABLES
-- =============================================================================

CREATE TABLE IF NOT EXISTS `server_stats` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `timestamp` datetime DEFAULT CURRENT_TIMESTAMP,
    `players_online` int(11) DEFAULT 0,
    `cpu_usage` float DEFAULT 0,
    `memory_usage` float DEFAULT 0,
    `uptime` int(11) DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `timestamp` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================================================
-- DEFAULT DATA INSERTION
-- =============================================================================

-- Insert default jobs
INSERT IGNORE INTO `jobs` (`name`, `label`, `grades`) VALUES
('unemployed', 'Unemployed', '[{"grade": 0, "label": "Unemployed", "salary": 0}]'),
('police', 'Police', '[{"grade": 0, "label": "Recruit", "salary": 1500}, {"grade": 1, "label": "Officer", "salary": 2000}, {"grade": 2, "label": "Sergeant", "salary": 2500}, {"grade": 3, "label": "Lieutenant", "salary": 3000}]'),
('ambulance', 'EMS', '[{"grade": 0, "label": "Trainee", "salary": 1200}, {"grade": 1, "label": "Paramedic", "salary": 1800}, {"grade": 2, "label": "Doctor", "salary": 2200}]'),
('mechanic', 'Mechanic', '[{"grade": 0, "label": "Trainee", "salary": 1000}, {"grade": 1, "label": "Mechanic", "salary": 1400}, {"grade": 2, "label": "Chief", "salary": 1800}]'),
('staff', 'Staff', '[{"grade": 0, "label": "Trainee", "salary": 0}, {"grade": 1, "label": "Moderator", "salary": 0}, {"grade": 2, "label": "Administrator", "salary": 0}, {"grade": 3, "label": "Senior Admin", "salary": 0}]');

-- Insert default items
INSERT IGNORE INTO `items` (`name`, `label`, `category`, `weight`, `price`, `usable`, `max_amount`) VALUES
('bread', 'Bread', 'food', 0.5, 5, 1, 50),
('water', 'Water', 'food', 1.0, 3, 1, 50),
('burger', 'Burger', 'food', 0.8, 12, 1, 20),
('bandage', 'Bandage', 'medical', 0.1, 25, 1, 20),
('medkit', 'Medkit', 'medical', 2.5, 150, 1, 5),
('lockpick', 'Lockpick', 'tools', 0.2, 75, 1, 10),
('repair_kit', 'Repair Kit', 'tools', 3.0, 200, 1, 5),
('cash', 'Cash', 'misc', 0.0, 0, 0, 999999),
('iron', 'Iron', 'materials', 2.0, 20, 0, 100),
('steel', 'Steel', 'materials', 1.5, 35, 0, 100);

-- Insert default vehicles
INSERT IGNORE INTO `vehicles` (`model`, `name`, `category`, `price`) VALUES
('asea', 'Asea', 'sedans', 12000),
('primo', 'Primo', 'sedans', 15000),
('baller', 'Baller', 'suvs', 22000),
('ninef', '9F', 'sports', 65000),
('bati', 'Bati 801', 'motorcycles', 15000),
('police', 'Police Cruiser', 'emergency', 0),
('ambulance', 'Ambulance', 'emergency', 0);

-- Insert default garages
INSERT IGNORE INTO `garages` (`name`, `type`, `location`, `spawn_point`) VALUES
('legion_square', 'public', '[215.0, -809.0, 30.0]', '[229.0, -803.0, 30.0, 160.0]'),
('airport', 'public', '[-1037.0, -2737.0, 20.0]', '[-1041.0, -2745.0, 20.0, 330.0]'),
('police_garage', 'police', '[454.6, -1024.0, 28.5]', '[438.4, -1018.3, 27.7, 90.0]'),
('hospital_garage', 'ambulance', '[295.0, -605.0, 43.0]', '[297.0, -616.0, 43.0, 70.0]');

-- Insert default properties
INSERT IGNORE INTO `properties` (`name`, `type`, `entrance`, `exit_location`) VALUES
('south_ls_apartment', 'apartment', '[25.7, -1347.1, 14.6, 242.0]', '[25.7, -1347.1, 14.6]'),
('motel_room', 'motel', '[310.0, -220.0, 54.2, 160.0]', '[310.0, -220.0, 54.2]'),
('police_station', 'government', '[425.0, -979.0, 30.7, 90.0]', '[425.0, -979.0, 30.7]'),
('hospital', 'government', '[298.0, -584.0, 43.3, 70.0]', '[298.0, -584.0, 43.3]');

-- Insert default webstore packages
INSERT IGNORE INTO `webstore_packages` (`package_id`, `name`, `description`, `price`, `currency`, `items`) VALUES
('starter_pack', 'Starter Package', 'Perfect for new players getting started', 4.99, 'USD', '[{"item": "bread", "amount": 10}, {"item": "water", "amount": 10}, {"item": "bandage", "amount": 5}]'),
('vip_pack', 'VIP Package', 'Exclusive VIP items and bonuses', 9.99, 'USD', '[{"item": "burger", "amount": 25}, {"item": "medkit", "amount": 3}, {"item": "repair_kit", "amount": 2}]'),
('weapon_pack', 'Weapon Package', 'Complete weapon package with ammo', 14.99, 'USD', '[{"item": "weapon_pistol", "amount": 1}, {"item": "ammo_pistol", "amount": 100}]'),
('money_pack_100k', '100K Cash Pack', 'Instant $100,000 in-game cash', 7.99, 'USD', '[{"item": "cash", "amount": 100000}]');

COMMIT;
