CREATE TABLE IF NOT EXISTS `trucker_drivers` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `owner` varchar(64) NOT NULL,
    `level` int(11) NOT NULL DEFAULT 1,
    `experience` int(11) NOT NULL DEFAULT 0,
    `incomeRate` int(11) NOT NULL DEFAULT 1,
    PRIMARY KEY (`id`)
);
