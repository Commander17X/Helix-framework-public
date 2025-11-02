-- Helix-Core Database Schema
-- Run this to initialize the database

CREATE TABLE IF NOT EXISTS `players` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `steam_id` varchar(50) NOT NULL,
    `license` varchar(100) DEFAULT NULL,
    `first_join` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_join` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `playtime` int(11) DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `steam_id` (`steam_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Example additional tables for future expansion
CREATE TABLE IF NOT EXISTS `player_inventory` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `player_id` int(11) NOT NULL,
    `item` varchar(50) NOT NULL,
    `amount` int(11) NOT NULL DEFAULT 1,
    PRIMARY KEY (`id`),
    KEY `player_id` (`player_id`),
    CONSTRAINT `fk_player_inventory` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
