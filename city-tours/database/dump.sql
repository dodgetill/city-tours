/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `city_tours` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `city_tours`;
DROP TABLE IF EXISTS `bookings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `bookings` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `group_id` int(10) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `seats` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `price_per_seat` decimal(10,2) NOT NULL,
  `status` enum('confirmed','cancelled','attended') NOT NULL DEFAULT 'confirmed',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `active_flag` tinyint(4) GENERATED ALWAYS AS (if(`status` = 'cancelled',NULL,1)) STORED,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_active_booking` (`group_id`,`user_id`,`active_flag`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `bookings_ibfk_1` FOREIGN KEY (`group_id`) REFERENCES `tour_groups` (`id`),
  CONSTRAINT `bookings_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`seats` between 1 and 10),
  CONSTRAINT `CONSTRAINT_2` CHECK (`price_per_seat` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=94 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `bookings` WRITE;
/*!40000 ALTER TABLE `bookings` DISABLE KEYS */;
INSERT INTO `bookings` VALUES
(1,1,7,2,800.00,'attended','2026-10-28 17:59:00',1),
(2,1,13,1,800.00,'attended','2026-10-27 21:12:00',1),
(3,1,11,1,800.00,'attended','2026-11-12 18:02:00',1),
(4,2,10,3,850.00,'attended','2026-11-27 16:37:00',1),
(5,2,11,1,850.00,'attended','2026-11-15 20:32:00',1),
(6,2,12,2,850.00,'attended','2026-12-02 15:42:00',1),
(7,2,8,1,850.00,'attended','2026-11-30 21:50:00',1),
(8,2,7,2,850.00,'attended','2026-11-25 17:26:00',1),
(9,3,12,1,1500.00,'attended','2026-11-22 14:41:00',1),
(10,3,13,2,1500.00,'attended','2026-11-23 09:32:00',1),
(11,3,7,2,1500.00,'attended','2026-11-13 19:19:00',1),
(12,3,10,2,1500.00,'attended','2026-11-13 10:31:00',1),
(13,3,11,2,1500.00,'attended','2026-11-05 18:51:00',1),
(14,3,9,1,1500.00,'attended','2026-11-19 18:33:00',1),
(15,3,6,1,1500.00,'attended','2026-11-10 18:21:00',1),
(16,4,13,3,600.00,'attended','2026-10-14 09:28:00',1),
(17,4,10,3,600.00,'attended','2026-10-25 16:45:00',1),
(18,4,7,2,600.00,'attended','2026-10-31 11:41:00',1),
(19,5,9,2,900.00,'attended','2026-10-29 15:55:00',1),
(20,5,12,1,900.00,'attended','2026-11-03 13:11:00',1),
(21,5,10,2,900.00,'attended','2026-11-10 13:29:00',1),
(22,5,7,1,900.00,'attended','2026-11-02 13:29:00',1),
(23,6,8,1,800.00,'cancelled','2026-12-05 09:05:00',NULL),
(24,6,13,2,800.00,'cancelled','2026-11-22 14:26:00',NULL),
(25,6,10,3,800.00,'cancelled','2026-11-17 19:11:00',NULL),
(26,7,6,2,800.00,'confirmed','2026-11-24 13:42:00',1),
(27,7,8,3,800.00,'confirmed','2026-12-08 10:50:00',1),
(28,7,7,2,800.00,'confirmed','2026-12-09 15:10:00',1),
(29,7,12,1,800.00,'confirmed','2026-11-21 09:48:00',1),
(30,7,11,1,800.00,'confirmed','2026-11-19 21:11:00',1),
(31,8,7,2,700.00,'confirmed','2026-12-04 10:00:00',1),
(32,8,10,2,700.00,'confirmed','2026-11-15 21:16:00',1),
(33,8,8,1,700.00,'confirmed','2026-12-12 09:06:00',1),
(34,9,9,2,900.00,'confirmed','2026-11-23 19:41:00',1),
(35,9,6,3,900.00,'confirmed','2026-11-23 09:59:00',1),
(36,9,8,2,900.00,'confirmed','2026-12-02 18:13:00',1),
(37,9,12,3,900.00,'confirmed','2026-11-28 15:43:00',1),
(38,9,10,1,900.00,'confirmed','2026-11-21 14:55:00',1),
(39,9,11,1,900.00,'confirmed','2026-11-21 13:24:00',1),
(40,10,10,3,750.00,'confirmed','2026-11-18 21:58:00',1),
(41,10,12,1,750.00,'confirmed','2026-12-03 21:26:00',1),
(42,10,8,2,750.00,'confirmed','2026-11-24 09:34:00',1),
(43,10,6,2,750.00,'confirmed','2026-12-06 17:03:00',1),
(44,10,9,1,750.00,'confirmed','2026-12-09 11:39:00',1),
(45,11,7,3,850.00,'confirmed','2026-12-08 14:26:00',1),
(46,11,6,2,850.00,'confirmed','2026-11-30 12:49:00',1),
(47,11,12,1,850.00,'confirmed','2026-11-21 12:49:00',1),
(48,13,6,1,800.00,'confirmed','2026-11-25 09:41:00',1),
(49,13,8,1,800.00,'confirmed','2026-11-16 13:21:00',1),
(50,14,11,3,700.00,'confirmed','2026-11-14 15:45:00',1),
(51,14,6,1,700.00,'confirmed','2026-11-17 12:35:00',1),
(52,15,10,1,1500.00,'confirmed','2026-12-07 19:26:00',1),
(53,15,8,1,1500.00,'confirmed','2026-11-27 09:22:00',1),
(54,15,7,2,1500.00,'confirmed','2026-11-20 15:50:00',1),
(55,16,6,3,1300.00,'confirmed','2026-12-09 09:34:00',1),
(56,16,11,1,1300.00,'confirmed','2026-11-15 20:37:00',1),
(57,16,7,2,1300.00,'confirmed','2026-11-24 09:25:00',1),
(58,16,13,2,1300.00,'confirmed','2026-11-25 17:51:00',1),
(59,16,8,3,1300.00,'confirmed','2026-11-21 11:32:00',1),
(60,18,9,3,600.00,'confirmed','2026-11-22 09:54:00',1),
(61,18,7,3,600.00,'confirmed','2026-11-22 16:27:00',1),
(62,19,11,1,550.00,'confirmed','2026-11-14 10:32:00',1),
(63,19,12,3,550.00,'confirmed','2026-11-14 20:41:00',1),
(64,19,10,1,550.00,'confirmed','2026-11-16 14:04:00',1),
(65,20,11,1,500.00,'confirmed','2026-11-27 10:55:00',1),
(66,21,7,2,1100.00,'confirmed','2026-12-09 17:33:00',1),
(67,21,9,1,1100.00,'confirmed','2026-11-16 14:43:00',1),
(68,22,13,3,800.00,'confirmed','2026-12-05 11:20:00',1),
(69,22,10,2,800.00,'confirmed','2026-11-26 17:21:00',1),
(70,22,8,2,800.00,'confirmed','2026-11-13 20:42:00',1),
(71,22,6,1,800.00,'confirmed','2026-11-30 14:11:00',1),
(72,23,9,1,700.00,'confirmed','2026-11-28 20:36:00',1),
(73,23,12,2,700.00,'confirmed','2026-11-19 11:27:00',1),
(74,24,10,3,900.00,'confirmed','2026-12-04 12:21:00',1),
(75,24,8,1,900.00,'confirmed','2026-11-25 21:07:00',1),
(76,24,6,2,900.00,'confirmed','2026-12-03 18:29:00',1),
(77,24,12,2,900.00,'confirmed','2026-11-30 15:01:00',1),
(78,25,11,2,750.00,'confirmed','2026-11-22 14:03:00',1),
(79,25,13,2,750.00,'confirmed','2026-11-19 11:00:00',1),
(80,25,9,2,750.00,'confirmed','2026-11-25 20:16:00',1),
(81,27,6,3,1200.00,'confirmed','2026-12-04 18:40:00',1),
(82,27,12,2,1200.00,'confirmed','2026-12-10 17:44:00',1),
(83,27,7,1,1200.00,'confirmed','2026-11-25 21:00:00',1),
(84,27,13,1,1200.00,'confirmed','2026-12-08 14:14:00',1),
(85,28,13,1,800.00,'confirmed','2026-12-04 15:02:00',1),
(86,28,7,1,800.00,'confirmed','2026-11-25 20:32:00',1),
(87,28,10,1,800.00,'confirmed','2026-11-13 16:42:00',1),
(88,28,9,2,800.00,'cancelled','2026-12-11 13:31:00',NULL),
(89,17,8,1,1800.00,'cancelled','2026-11-27 19:31:00',NULL),
(90,27,10,2,1200.00,'cancelled','2026-12-06 21:23:00',NULL),
(91,18,12,2,600.00,'cancelled','2026-12-03 14:17:00',NULL),
(92,26,6,2,850.00,'cancelled','2026-11-15 12:37:00',NULL),
(93,22,11,2,800.00,'cancelled','2026-11-23 10:46:00',NULL);
/*!40000 ALTER TABLE `bookings` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES
(2,'Архитектурная'),
(3,'Гастрономическая'),
(1,'Историческая'),
(4,'Природа и парки');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `excursion_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `excursion_images` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `excursion_id` int(10) unsigned NOT NULL,
  `file_path` varchar(500) NOT NULL,
  `mime_type` enum('image/jpeg','image/png','image/webp') NOT NULL,
  `size_bytes` int(10) unsigned NOT NULL,
  `uploaded_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `excursion_id` (`excursion_id`),
  CONSTRAINT `excursion_images_ibfk_1` FOREIGN KEY (`excursion_id`) REFERENCES `excursions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `CONSTRAINT_1` CHECK (`size_bytes` <= 5242880)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `excursion_images` WRITE;
/*!40000 ALTER TABLE `excursion_images` DISABLE KEYS */;
/*!40000 ALTER TABLE `excursion_images` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `excursions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `excursions` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `category_id` int(10) unsigned NOT NULL,
  `title` varchar(200) NOT NULL,
  `description` text NOT NULL,
  `duration_min` smallint(5) unsigned NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `meeting_point` varchar(255) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `excursions_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`duration_min` > 0),
  CONSTRAINT `CONSTRAINT_2` CHECK (`price` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `excursions` WRITE;
/*!40000 ALTER TABLE `excursions` DISABLE KEYS */;
INSERT INTO `excursions` VALUES
(1,1,'Старый город: от основания до наших дней','Пешая прогулка по историческому центру с рассказом о ключевых событиях.',120,800.00,'Главная площадь, у фонтана',1),
(2,1,'Легенды и тайны подворотен','Малоизвестные истории и городские легенды в старых дворах.',90,700.00,'Станция метро «Центральная», выход 2',1),
(3,1,'Город в годы войны','Мемориальные места и истории жителей.',150,900.00,'Памятник Победы',1),
(4,1,'Купеческие дома и ярмарки','Как жили и торговали в XIX веке.',110,750.00,'Торговая площадь, арка',1),
(5,2,'Модерн и ар-деко','Фасады, лестницы и мозаики в стиле модерн.',100,850.00,'Театральная площадь',1),
(6,2,'Крыши города','Экскурсия с видом на панораму с обзорной крыши.',80,1200.00,'Бизнес-центр «Высота», вход А',1),
(7,2,'Советский конструктивизм','Дома-коммуны, клубы и заводы 1920–30-х годов.',120,800.00,'Площадь Свободы',1),
(8,2,'Церкви и соборы центра','История и архитектура храмов города.',130,700.00,'Соборная площадь',1),
(9,3,'Вкусы старого рынка','Дегустация местных продуктов на историческом рынке.',120,1500.00,'Центральный рынок, главный вход',1),
(10,3,'Кофейный маршрут','Знакомство с кофейнями и обжарщиками города.',100,1300.00,'Кофейня «Зерно», Школьная ул.',1),
(11,3,'Сыроварни и пекарни','Дегустации у местных производителей.',140,1800.00,'Остановка «Пекарная»',1),
(12,4,'Парки и сады вдоль реки','Неспешная прогулка по зелёной зоне набережной.',100,600.00,'Набережная, главный вход в парк',1),
(13,4,'Птицы городских парков','Наблюдение за птицами с гидом-экологом.',90,550.00,'Ботанический сад, касса',1),
(14,4,'Закат на набережной','Вечерняя прогулка с рассказом о реке и мостах.',75,500.00,'Пристань №1',1),
(15,4,'Велоэкскурсия по зелёному кольцу','Маршрут 12 км, велосипеды предоставляются.',180,1100.00,'Прокат «Колесо», Парковая ул.',1);
/*!40000 ALTER TABLE `excursions` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `guide_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `guide_profiles` (
  `user_id` int(10) unsigned NOT NULL,
  `bio` text DEFAULT NULL,
  `experience_years` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`user_id`),
  CONSTRAINT `guide_profiles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `guide_profiles` WRITE;
/*!40000 ALTER TABLE `guide_profiles` DISABLE KEYS */;
INSERT INTO `guide_profiles` VALUES
(2,'Историк, 8 лет проводит экскурсии по старому центру',8),
(3,'Краевед, автор книги о городских легендах',12),
(4,'Архитектор по образованию, специалист по модерну',6),
(5,'Эколог и гид по паркам и набережным',4);
/*!40000 ALTER TABLE `guide_profiles` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER trg_guide_profiles_role BEFORE INSERT ON guide_profiles
FOR EACH ROW
BEGIN
  IF IFNULL((SELECT role FROM users WHERE id = NEW.user_id), '') <> 'guide' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Профиль гида можно создать только для пользователя с ролью guide';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `tour_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tour_groups` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `excursion_id` int(10) unsigned NOT NULL,
  `guide_id` int(10) unsigned NOT NULL,
  `starts_at` datetime NOT NULL,
  `capacity` smallint(5) unsigned NOT NULL,
  `status` enum('scheduled','cancelled','completed') NOT NULL DEFAULT 'scheduled',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_guide_start` (`guide_id`,`starts_at`),
  KEY `excursion_id` (`excursion_id`),
  KEY `idx_starts_at` (`starts_at`),
  CONSTRAINT `tour_groups_ibfk_1` FOREIGN KEY (`excursion_id`) REFERENCES `excursions` (`id`),
  CONSTRAINT `tour_groups_ibfk_2` FOREIGN KEY (`guide_id`) REFERENCES `guide_profiles` (`user_id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`capacity` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `tour_groups` WRITE;
/*!40000 ALTER TABLE `tour_groups` DISABLE KEYS */;
INSERT INTO `tour_groups` VALUES
(1,1,2,'2026-11-18 10:00:00',8,'completed'),
(2,5,2,'2026-12-07 18:00:00',12,'completed'),
(3,9,3,'2026-11-26 12:00:00',12,'completed'),
(4,12,3,'2026-11-03 10:00:00',12,'completed'),
(5,3,3,'2026-11-18 12:00:00',8,'completed'),
(6,7,2,'2027-01-05 15:00:00',10,'cancelled'),
(7,1,3,'2027-02-24 10:00:00',12,'scheduled'),
(8,2,3,'2027-03-02 15:00:00',5,'scheduled'),
(9,3,2,'2027-01-08 15:00:00',12,'scheduled'),
(10,4,3,'2027-02-06 15:00:00',20,'scheduled'),
(11,5,2,'2027-01-01 18:00:00',12,'scheduled'),
(12,6,2,'2027-02-13 18:00:00',5,'scheduled'),
(13,7,2,'2027-01-23 18:00:00',15,'scheduled'),
(14,8,4,'2027-02-25 10:00:00',15,'scheduled'),
(15,9,4,'2026-12-27 10:00:00',8,'scheduled'),
(16,10,3,'2027-01-08 18:00:00',12,'scheduled'),
(17,11,4,'2027-03-11 18:00:00',5,'scheduled'),
(18,12,3,'2027-02-28 15:00:00',20,'scheduled'),
(19,13,3,'2027-01-29 18:00:00',20,'scheduled'),
(20,14,3,'2027-01-15 15:00:00',12,'scheduled'),
(21,15,3,'2026-12-25 12:00:00',5,'scheduled'),
(22,1,2,'2027-02-21 15:00:00',15,'scheduled'),
(23,2,3,'2027-02-21 18:00:00',10,'scheduled'),
(24,3,3,'2027-03-02 10:00:00',12,'scheduled'),
(25,4,3,'2027-02-17 10:00:00',10,'scheduled'),
(26,5,2,'2027-02-24 15:00:00',20,'scheduled'),
(27,6,4,'2027-02-13 18:00:00',8,'scheduled'),
(28,7,2,'2027-01-24 18:00:00',20,'scheduled');
/*!40000 ALTER TABLE `tour_groups` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER trg_tour_groups_no_overlap_ins BEFORE INSERT ON tour_groups
FOR EACH ROW
BEGIN
  DECLARE v_dur INT;
  DECLARE v_clash INT;
  IF NEW.status <> 'cancelled' THEN
    SELECT duration_min INTO v_dur FROM excursions WHERE id = NEW.excursion_id;
    SELECT COUNT(*) INTO v_clash
      FROM tour_groups g JOIN excursions e ON e.id = g.excursion_id
     WHERE g.guide_id = NEW.guide_id
       AND g.status <> 'cancelled'
       AND g.starts_at < DATE_ADD(NEW.starts_at, INTERVAL v_dur MINUTE)
       AND DATE_ADD(g.starts_at, INTERVAL e.duration_min MINUTE) > NEW.starts_at;
    IF v_clash > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'У гида уже есть другая экскурсия в это время';
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER trg_tour_groups_no_overlap_upd BEFORE UPDATE ON tour_groups
FOR EACH ROW
BEGIN
  DECLARE v_dur INT;
  DECLARE v_clash INT;
  IF NEW.status <> 'cancelled' THEN
    SELECT duration_min INTO v_dur FROM excursions WHERE id = NEW.excursion_id;
    SELECT COUNT(*) INTO v_clash
      FROM tour_groups g JOIN excursions e ON e.id = g.excursion_id
     WHERE g.guide_id = NEW.guide_id
       AND g.id <> NEW.id
       AND g.status <> 'cancelled'
       AND g.starts_at < DATE_ADD(NEW.starts_at, INTERVAL v_dur MINUTE)
       AND DATE_ADD(g.starts_at, INTERVAL e.duration_min MINUTE) > NEW.starts_at;
    IF v_clash > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'У гида уже есть другая экскурсия в это время';
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `role` enum('tourist','guide','admin') NOT NULL DEFAULT 'tourist',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'admin@test.ru','$2b$10$JIdQByk5Z6F8kld85bFCAO3CVuTjfxEBJBbT45QvERS5NpFtT.CDK','Администратор системы','+79000000001','admin','2026-12-13 04:49:18'),
(2,'guide1@test.ru','$2b$10$967M3zOgysW/Q8/soFnq0OL.niFFRUK8W6zEV7gqUoM7aBDap1Ry.','Анна Гидова','+79000000002','guide','2026-12-13 04:49:18'),
(3,'guide2@test.ru','$2b$10$cgxd/PnToMBFLIIsK/1zZOQv.Xr4qznutqGyz5PQCmjljSiFuPdvK','Сергей Краеведов','+79000000003','guide','2026-12-13 04:49:18'),
(4,'guide3@test.ru','$2b$10$XMIn8OPq6tJjTfk.td5ud.ZpNF3td9NqBwVz6CSRvWa9DHRXvSFIy','Ольга Архитекторова','+79000000004','guide','2026-12-13 04:49:18'),
(5,'guide4@test.ru','$2b$10$QilPckAvFuvwBmO9JbyKseNQmIWyL.6TsjeV2d72CI/7rR581pwo.','Дмитрий Природин','+79000000005','guide','2026-12-13 04:49:18'),
(6,'tourist1@test.ru','$2b$10$rV6GLrfBmHmqSmzAtGUXNON1sCoziJPk9.GdNJ30SKPmCwkKRIDcy','Иван Петров','+79000000100','tourist','2026-12-13 04:49:18'),
(7,'tourist2@test.ru','$2b$10$tHop3ZsZzy9fP6YyjPR27eXxfTQKImyX3hV7lox4IlHuRYA3sjZVe','Мария Орлова','+79000000101','tourist','2026-12-13 04:49:18'),
(8,'tourist3@test.ru','$2b$10$/K8eF0VnSBL8fg8iMn9eoOAFBCIy1PaiNeh..IjgR5yj8A5vMroYy','Алексей Смирнов','+79000000102','tourist','2026-12-13 04:49:18'),
(9,'tourist4@test.ru','$2b$10$2esDkL3Zy9WTsbU4F1rfdOiwXOOM45s3H07aZrNVu27rhZ5r99jnW','Елена Кузнецова','+79000000103','tourist','2026-12-13 04:49:18'),
(10,'tourist5@test.ru','$2b$10$KosAhmStXsphoEJFfPB8J.646RTq/b4Xq71xuqXHExcTs4w1p2xM6','Павел Васильев','+79000000104','tourist','2026-12-13 04:49:18'),
(11,'tourist6@test.ru','$2b$10$rcpQ9LmcJWmGAXK4J/Zc2eKDHpbWc15ZN9qTXgcpE1xwYHNLmt3mS','Наталья Попова','+79000000105','tourist','2026-12-13 04:49:18'),
(12,'tourist7@test.ru','$2b$10$vWYJcWIZ7iieDG4dYa.oxO.axq/U04bWhvANDAKzoE2JlY34A5fQC','Игорь Соколов','+79000000106','tourist','2026-12-13 04:49:18'),
(13,'tourist8@test.ru','$2b$10$YUsg2Q1SjxlELyQpY795Cuz66xcn5BcmLtHyssgrGdLwNgblYuhRi','Татьяна Морозова','+79000000107','tourist','2026-12-13 04:49:18');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER trg_users_keep_guide_role BEFORE UPDATE ON users
FOR EACH ROW
BEGIN
  IF OLD.role = 'guide' AND NEW.role <> 'guide'
     AND EXISTS (SELECT 1 FROM guide_profiles WHERE user_id = OLD.id) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Нельзя снять роль guide: у пользователя есть профиль гида';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

