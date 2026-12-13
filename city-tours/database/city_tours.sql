-- Городские экскурсии: структура, проверки (триггеры) и тестовые данные. Работает в MySQL 8 и MariaDB (XAMPP).
-- Выполнять целиком (MySQL Workbench: Ctrl+Shift+Enter; phpMyAdmin: вкладка «Импорт»). Скрипт сам пересоздаёт базу city_tours.
-- Пароли: admin@test.ru / Admin123!, guide1..4@test.ru / Guide123!, tourist1..8@test.ru / Tourist123!
-- Даты групп считаются от текущего дня, поэтому расписание не устаревает.

DROP DATABASE IF EXISTS city_tours;
CREATE DATABASE city_tours CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE city_tours;

CREATE TABLE users (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(150) NOT NULL,
  phone VARCHAR(20),
  role ENUM('tourist','guide','admin') NOT NULL DEFAULT 'tourist',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE guide_profiles (
  user_id INT UNSIGNED PRIMARY KEY,
  bio TEXT,
  experience_years TINYINT UNSIGNED NOT NULL DEFAULT 0,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE categories (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE excursions (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  category_id INT UNSIGNED NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  duration_min SMALLINT UNSIGNED NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  meeting_point VARCHAR(255) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  FOREIGN KEY (category_id) REFERENCES categories(id),
  CHECK (duration_min > 0),
  CHECK (price >= 0)
);

CREATE TABLE excursion_images (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  excursion_id INT UNSIGNED NOT NULL,
  file_path VARCHAR(500) NOT NULL,
  mime_type ENUM('image/jpeg','image/png','image/webp') NOT NULL,
  size_bytes INT UNSIGNED NOT NULL,
  uploaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (excursion_id) REFERENCES excursions(id) ON DELETE CASCADE,
  CHECK (size_bytes <= 5242880)
);

CREATE TABLE tour_groups (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  excursion_id INT UNSIGNED NOT NULL,
  guide_id INT UNSIGNED NOT NULL,
  starts_at DATETIME NOT NULL,
  capacity SMALLINT UNSIGNED NOT NULL,
  status ENUM('scheduled','cancelled','completed') NOT NULL DEFAULT 'scheduled',
  FOREIGN KEY (excursion_id) REFERENCES excursions(id),
  FOREIGN KEY (guide_id) REFERENCES guide_profiles(user_id),
  UNIQUE KEY uq_guide_start (guide_id, starts_at),
  KEY idx_starts_at (starts_at),
  CHECK (capacity > 0)
);

CREATE TABLE bookings (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  group_id INT UNSIGNED NOT NULL,
  user_id INT UNSIGNED NOT NULL,
  seats TINYINT UNSIGNED NOT NULL DEFAULT 1,
  price_per_seat DECIMAL(10,2) NOT NULL,
  status ENUM('confirmed','cancelled','attended') NOT NULL DEFAULT 'confirmed',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  active_flag TINYINT GENERATED ALWAYS AS (IF(status = 'cancelled', NULL, 1)) STORED,
  FOREIGN KEY (group_id) REFERENCES tour_groups(id),
  FOREIGN KEY (user_id) REFERENCES users(id),
  UNIQUE KEY uq_active_booking (group_id, user_id, active_flag),
  CHECK (seats BETWEEN 1 AND 10),
  CHECK (price_per_seat >= 0)
);


-- ===== Проверки, которые не выразить обычными ограничениями =====
DELIMITER $$

-- 1. Профиль гида можно создать только для пользователя с ролью guide
CREATE TRIGGER trg_guide_profiles_role BEFORE INSERT ON guide_profiles
FOR EACH ROW
BEGIN
  IF IFNULL((SELECT role FROM users WHERE id = NEW.user_id), '') <> 'guide' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Профиль гида можно создать только для пользователя с ролью guide';
  END IF;
END$$

-- 2. Нельзя снять роль guide у пользователя, у которого есть профиль гида
CREATE TRIGGER trg_users_keep_guide_role BEFORE UPDATE ON users
FOR EACH ROW
BEGIN
  IF OLD.role = 'guide' AND NEW.role <> 'guide'
     AND EXISTS (SELECT 1 FROM guide_profiles WHERE user_id = OLD.id) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Нельзя снять роль guide: у пользователя есть профиль гида';
  END IF;
END$$

-- 3. Гид не может вести две экскурсии, пересекающиеся по времени
CREATE TRIGGER trg_tour_groups_no_overlap_ins BEFORE INSERT ON tour_groups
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
END$$

CREATE TRIGGER trg_tour_groups_no_overlap_upd BEFORE UPDATE ON tour_groups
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
END$$

DELIMITER ;


-- ===== Тестовые данные =====
INSERT INTO users (id,email,password_hash,full_name,phone,role) VALUES
(1,'admin@test.ru','$2b$10$JIdQByk5Z6F8kld85bFCAO3CVuTjfxEBJBbT45QvERS5NpFtT.CDK','Администратор системы','+79000000001','admin'),
(2,'guide1@test.ru','$2b$10$967M3zOgysW/Q8/soFnq0OL.niFFRUK8W6zEV7gqUoM7aBDap1Ry.','Анна Гидова','+79000000002','guide'),
(3,'guide2@test.ru','$2b$10$cgxd/PnToMBFLIIsK/1zZOQv.Xr4qznutqGyz5PQCmjljSiFuPdvK','Сергей Краеведов','+79000000003','guide'),
(4,'guide3@test.ru','$2b$10$XMIn8OPq6tJjTfk.td5ud.ZpNF3td9NqBwVz6CSRvWa9DHRXvSFIy','Ольга Архитекторова','+79000000004','guide'),
(5,'guide4@test.ru','$2b$10$QilPckAvFuvwBmO9JbyKseNQmIWyL.6TsjeV2d72CI/7rR581pwo.','Дмитрий Природин','+79000000005','guide'),
(6,'tourist1@test.ru','$2b$10$rV6GLrfBmHmqSmzAtGUXNON1sCoziJPk9.GdNJ30SKPmCwkKRIDcy','Иван Петров','+79000000100','tourist'),
(7,'tourist2@test.ru','$2b$10$tHop3ZsZzy9fP6YyjPR27eXxfTQKImyX3hV7lox4IlHuRYA3sjZVe','Мария Орлова','+79000000101','tourist'),
(8,'tourist3@test.ru','$2b$10$/K8eF0VnSBL8fg8iMn9eoOAFBCIy1PaiNeh..IjgR5yj8A5vMroYy','Алексей Смирнов','+79000000102','tourist'),
(9,'tourist4@test.ru','$2b$10$2esDkL3Zy9WTsbU4F1rfdOiwXOOM45s3H07aZrNVu27rhZ5r99jnW','Елена Кузнецова','+79000000103','tourist'),
(10,'tourist5@test.ru','$2b$10$KosAhmStXsphoEJFfPB8J.646RTq/b4Xq71xuqXHExcTs4w1p2xM6','Павел Васильев','+79000000104','tourist'),
(11,'tourist6@test.ru','$2b$10$rcpQ9LmcJWmGAXK4J/Zc2eKDHpbWc15ZN9qTXgcpE1xwYHNLmt3mS','Наталья Попова','+79000000105','tourist'),
(12,'tourist7@test.ru','$2b$10$vWYJcWIZ7iieDG4dYa.oxO.axq/U04bWhvANDAKzoE2JlY34A5fQC','Игорь Соколов','+79000000106','tourist'),
(13,'tourist8@test.ru','$2b$10$YUsg2Q1SjxlELyQpY795Cuz66xcn5BcmLtHyssgrGdLwNgblYuhRi','Татьяна Морозова','+79000000107','tourist');
INSERT INTO guide_profiles (user_id,bio,experience_years) VALUES
(2,'Историк, 8 лет проводит экскурсии по старому центру',8),
(3,'Краевед, автор книги о городских легендах',12),
(4,'Архитектор по образованию, специалист по модерну',6),
(5,'Эколог и гид по паркам и набережным',4);
INSERT INTO categories (id,name) VALUES
(1,'Историческая'),
(2,'Архитектурная'),
(3,'Гастрономическая'),
(4,'Природа и парки');
INSERT INTO excursions (id,category_id,title,description,duration_min,price,meeting_point,is_active) VALUES
(1,1,'Старый город: от основания до наших дней','Пешая прогулка по историческому центру с рассказом о ключевых событиях.',120,800,'Главная площадь, у фонтана',TRUE),
(2,1,'Легенды и тайны подворотен','Малоизвестные истории и городские легенды в старых дворах.',90,700,'Станция метро «Центральная», выход 2',TRUE),
(3,1,'Город в годы войны','Мемориальные места и истории жителей.',150,900,'Памятник Победы',TRUE),
(4,1,'Купеческие дома и ярмарки','Как жили и торговали в XIX веке.',110,750,'Торговая площадь, арка',TRUE),
(5,2,'Модерн и ар-деко','Фасады, лестницы и мозаики в стиле модерн.',100,850,'Театральная площадь',TRUE),
(6,2,'Крыши города','Экскурсия с видом на панораму с обзорной крыши.',80,1200,'Бизнес-центр «Высота», вход А',TRUE),
(7,2,'Советский конструктивизм','Дома-коммуны, клубы и заводы 1920–30-х годов.',120,800,'Площадь Свободы',TRUE),
(8,2,'Церкви и соборы центра','История и архитектура храмов города.',130,700,'Соборная площадь',TRUE),
(9,3,'Вкусы старого рынка','Дегустация местных продуктов на историческом рынке.',120,1500,'Центральный рынок, главный вход',TRUE),
(10,3,'Кофейный маршрут','Знакомство с кофейнями и обжарщиками города.',100,1300,'Кофейня «Зерно», Школьная ул.',TRUE),
(11,3,'Сыроварни и пекарни','Дегустации у местных производителей.',140,1800,'Остановка «Пекарная»',TRUE),
(12,4,'Парки и сады вдоль реки','Неспешная прогулка по зелёной зоне набережной.',100,600,'Набережная, главный вход в парк',TRUE),
(13,4,'Птицы городских парков','Наблюдение за птицами с гидом-экологом.',90,550,'Ботанический сад, касса',TRUE),
(14,4,'Закат на набережной','Вечерняя прогулка с рассказом о реке и мостах.',75,500,'Пристань №1',TRUE),
(15,4,'Велоэкскурсия по зелёному кольцу','Маршрут 12 км, велосипеды предоставляются.',180,1100,'Прокат «Колесо», Парковая ул.',TRUE);
INSERT INTO tour_groups (id,excursion_id,guide_id,starts_at,capacity,status) VALUES
(1,1,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -25 DAY), '10:00:00'),8,'completed'),
(2,5,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -6 DAY), '18:00:00'),12,'completed'),
(3,9,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -17 DAY), '12:00:00'),12,'completed'),
(4,12,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -40 DAY), '10:00:00'),12,'completed'),
(5,3,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -25 DAY), '12:00:00'),8,'completed'),
(6,7,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 23 DAY), '15:00:00'),10,'cancelled'),
(7,1,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 73 DAY), '10:00:00'),12,'scheduled'),
(8,2,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 79 DAY), '15:00:00'),5,'scheduled'),
(9,3,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 26 DAY), '15:00:00'),12,'scheduled'),
(10,4,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 55 DAY), '15:00:00'),20,'scheduled'),
(11,5,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 19 DAY), '18:00:00'),12,'scheduled'),
(12,6,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 62 DAY), '18:00:00'),5,'scheduled'),
(13,7,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 41 DAY), '18:00:00'),15,'scheduled'),
(14,8,4,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 74 DAY), '10:00:00'),15,'scheduled'),
(15,9,4,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 14 DAY), '10:00:00'),8,'scheduled'),
(16,10,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 26 DAY), '18:00:00'),12,'scheduled'),
(17,11,4,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 88 DAY), '18:00:00'),5,'scheduled'),
(18,12,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 77 DAY), '15:00:00'),20,'scheduled'),
(19,13,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 47 DAY), '18:00:00'),20,'scheduled'),
(20,14,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 33 DAY), '15:00:00'),12,'scheduled'),
(21,15,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 12 DAY), '12:00:00'),5,'scheduled'),
(22,1,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 70 DAY), '15:00:00'),15,'scheduled'),
(23,2,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 70 DAY), '18:00:00'),10,'scheduled'),
(24,3,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 79 DAY), '10:00:00'),12,'scheduled'),
(25,4,3,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 66 DAY), '10:00:00'),10,'scheduled'),
(26,5,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 73 DAY), '15:00:00'),20,'scheduled'),
(27,6,4,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 62 DAY), '18:00:00'),8,'scheduled'),
(28,7,2,TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 42 DAY), '18:00:00'),20,'scheduled');
INSERT INTO bookings (group_id,user_id,seats,price_per_seat,status,created_at) VALUES
(1,7,2,800,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -46 DAY), '17:59:00')),
(1,13,1,800,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -47 DAY), '21:12:00')),
(1,11,1,800,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -31 DAY), '18:02:00')),
(2,10,3,850,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -16 DAY), '16:37:00')),
(2,11,1,850,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -28 DAY), '20:32:00')),
(2,12,2,850,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -11 DAY), '15:42:00')),
(2,8,1,850,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -13 DAY), '21:50:00')),
(2,7,2,850,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -18 DAY), '17:26:00')),
(3,12,1,1500,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -21 DAY), '14:41:00')),
(3,13,2,1500,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -20 DAY), '09:32:00')),
(3,7,2,1500,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -30 DAY), '19:19:00')),
(3,10,2,1500,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -30 DAY), '10:31:00')),
(3,11,2,1500,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -38 DAY), '18:51:00')),
(3,9,1,1500,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -24 DAY), '18:33:00')),
(3,6,1,1500,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -33 DAY), '18:21:00')),
(4,13,3,600,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -60 DAY), '09:28:00')),
(4,10,3,600,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -49 DAY), '16:45:00')),
(4,7,2,600,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -43 DAY), '11:41:00')),
(5,9,2,900,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -45 DAY), '15:55:00')),
(5,12,1,900,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -40 DAY), '13:11:00')),
(5,10,2,900,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -33 DAY), '13:29:00')),
(5,7,1,900,'attended',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -41 DAY), '13:29:00')),
(6,8,1,800,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -8 DAY), '09:05:00')),
(6,13,2,800,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -21 DAY), '14:26:00')),
(6,10,3,800,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -26 DAY), '19:11:00')),
(7,6,2,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -19 DAY), '13:42:00')),
(7,8,3,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -5 DAY), '10:50:00')),
(7,7,2,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -4 DAY), '15:10:00')),
(7,12,1,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -22 DAY), '09:48:00')),
(7,11,1,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -24 DAY), '21:11:00')),
(8,7,2,700,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -9 DAY), '10:00:00')),
(8,10,2,700,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -28 DAY), '21:16:00')),
(8,8,1,700,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -1 DAY), '09:06:00')),
(9,9,2,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -20 DAY), '19:41:00')),
(9,6,3,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -20 DAY), '09:59:00')),
(9,8,2,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -11 DAY), '18:13:00')),
(9,12,3,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -15 DAY), '15:43:00')),
(9,10,1,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -22 DAY), '14:55:00')),
(9,11,1,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -22 DAY), '13:24:00')),
(10,10,3,750,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -25 DAY), '21:58:00')),
(10,12,1,750,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -10 DAY), '21:26:00')),
(10,8,2,750,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -19 DAY), '09:34:00')),
(10,6,2,750,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -7 DAY), '17:03:00')),
(10,9,1,750,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -4 DAY), '11:39:00')),
(11,7,3,850,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -5 DAY), '14:26:00')),
(11,6,2,850,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -13 DAY), '12:49:00')),
(11,12,1,850,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -22 DAY), '12:49:00')),
(13,6,1,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -18 DAY), '09:41:00')),
(13,8,1,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -27 DAY), '13:21:00')),
(14,11,3,700,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -29 DAY), '15:45:00')),
(14,6,1,700,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -26 DAY), '12:35:00')),
(15,10,1,1500,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -6 DAY), '19:26:00')),
(15,8,1,1500,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -16 DAY), '09:22:00')),
(15,7,2,1500,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -23 DAY), '15:50:00')),
(16,6,3,1300,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -4 DAY), '09:34:00')),
(16,11,1,1300,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -28 DAY), '20:37:00')),
(16,7,2,1300,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -19 DAY), '09:25:00')),
(16,13,2,1300,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -18 DAY), '17:51:00')),
(16,8,3,1300,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -22 DAY), '11:32:00')),
(18,9,3,600,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -21 DAY), '09:54:00')),
(18,7,3,600,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -21 DAY), '16:27:00')),
(19,11,1,550,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -29 DAY), '10:32:00')),
(19,12,3,550,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -29 DAY), '20:41:00')),
(19,10,1,550,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -27 DAY), '14:04:00')),
(20,11,1,500,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -16 DAY), '10:55:00')),
(21,7,2,1100,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -4 DAY), '17:33:00')),
(21,9,1,1100,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -27 DAY), '14:43:00')),
(22,13,3,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -8 DAY), '11:20:00')),
(22,10,2,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -17 DAY), '17:21:00')),
(22,8,2,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -30 DAY), '20:42:00')),
(22,6,1,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -13 DAY), '14:11:00')),
(23,9,1,700,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -15 DAY), '20:36:00')),
(23,12,2,700,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -24 DAY), '11:27:00')),
(24,10,3,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -9 DAY), '12:21:00')),
(24,8,1,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -18 DAY), '21:07:00')),
(24,6,2,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -10 DAY), '18:29:00')),
(24,12,2,900,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -13 DAY), '15:01:00')),
(25,11,2,750,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -21 DAY), '14:03:00')),
(25,13,2,750,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -24 DAY), '11:00:00')),
(25,9,2,750,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -18 DAY), '20:16:00')),
(27,6,3,1200,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -9 DAY), '18:40:00')),
(27,12,2,1200,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -3 DAY), '17:44:00')),
(27,7,1,1200,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -18 DAY), '21:00:00')),
(27,13,1,1200,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -5 DAY), '14:14:00')),
(28,13,1,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -9 DAY), '15:02:00')),
(28,7,1,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -18 DAY), '20:32:00')),
(28,10,1,800,'confirmed',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -30 DAY), '16:42:00')),
(28,9,2,800,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -2 DAY), '13:31:00')),
(17,8,1,1800,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -16 DAY), '19:31:00')),
(27,10,2,1200,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -7 DAY), '21:23:00')),
(18,12,2,600,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -10 DAY), '14:17:00')),
(26,6,2,850,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -28 DAY), '12:37:00')),
(22,11,2,800,'cancelled',TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL -20 DAY), '10:46:00'));
