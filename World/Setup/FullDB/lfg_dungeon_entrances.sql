-- ---------------------------------------- 
-- --        CLEAR DOWN THE TABLE        -- 
-- ---------------------------------------- 
TRUNCATE TABLE `lfg_dungeon_entrances`; 
-- ---------------------------------------- 
-- MySQL dump 10.13  Distrib 5.5.37, for Win32 (x86)
--
-- Host: localhost    Database: mangos3
-- ------------------------------------------------------
-- Server version	11.5.2-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@SESSION.TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Dumping data for table `lfg_dungeon_entrances`
--

LOCK TABLES `lfg_dungeon_entrances` WRITE;
/*!40000 ALTER TABLE `lfg_dungeon_entrances` DISABLE KEYS */;
INSERT INTO `lfg_dungeon_entrances` (`dungeonId`, `position_x`, `position_y`, `position_z`, `orientation`, `comment`) VALUES 
(18,1688.99,1053.48,18.6775,0.00117,'Scarlet Monastery - Graveyard'),
(26,1019.69,-458.31,-43.43,0.31,'Maraudon - Foulspore Cavern'),
(34,44.4499,-154.822,-2.71201,0,'Dire Maul - Warpwood Quarter'),
(36,-62.9658,159.867,-3.46206,3.14788,'Dire Maul - Capital Gardens'),
(38,255.249,-16.0561,-2.58737,4.7,'Dire Maul - Gordok Commons'),
(40,3395.09,-3380.25,142.702,0.1,'Stratholme - Main Gate'),
(163,1610.83,-323.433,18.6738,6.28022,'Scarlet Monastery - Armory'),
(164,855.683,1321.5,18.6709,0.001747,'Scarlet Monastery - Cathedral'),
(165,255.346,-209.09,18.6773,6.26656,'Scarlet Monastery - Library'),
(255,5239.01,1932.64,707.695,0.800565,'Halls of Reflection'),
(256,5239.01,1932.64,707.695,0.800565,'Halls of Reflection - Heroic'),
(272,752.91,-616.53,-33.11,1.37,'Maraudon - The Wicked Grotto'),
(273,495.702,17.3372,-96.3128,3.11854,'Maraudon - Earth Song Falls'),
(274,3593.15,-3646.56,138.5,5.33,'Stratholme - Service Entrance'),
(285,1797.52,1347.38,18.8876,3.142,'The Headless Horseman'),
(286,-100.396,-95.9996,-4.28423,4.71239,'The Frost Lord Ahune'),
(287,897.495,-141.976,-49.7563,2.1255,'Coren Direbrew'),
(288,-238.075,2166.43,88.853,1.13446,'The Crown Chemical Co.');
/*!40000 ALTER TABLE `lfg_dungeon_entrances` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2024-08-31 20:16:52
