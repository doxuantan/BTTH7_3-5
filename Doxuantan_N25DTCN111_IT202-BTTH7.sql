-- =========================
-- 1. TẠO DATABASE
-- =========================
DROP DATABASE IF EXISTS cine_magic;
CREATE DATABASE cine_magic;
USE cine_magic;

-- =========================
-- 2. TẠO BẢNG
-- =========================

CREATE TABLE movies (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    duration_minutes INT NOT NULL,
    age_restriction INT DEFAULT 0 CHECK (age_restriction IN (0,13,16,18))
);

CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    max_seats INT NOT NULL,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'maintenance'))
);

CREATE TABLE showtimes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    movie_id INT NOT NULL,
    room_id INT NOT NULL,
    show_time DATETIME NOT NULL,
    ticket_price DECIMAL(10,2) NOT NULL CHECK (ticket_price >= 0),

    FOREIGN KEY (movie_id) REFERENCES movies(id),
    FOREIGN KEY (room_id) REFERENCES rooms(id)
);

CREATE TABLE bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    showtime_id INT NOT NULL,
    customer_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    booking_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (showtime_id) REFERENCES showtimes(id)
);

-- =========================
-- 3. INSERT DỮ LIỆU
-- =========================

INSERT INTO movies (title, duration_minutes, age_restriction) VALUES
('Avengers: Secret Wars', 150, 13),
('Fast & Furious 11', 140, 16),
('Doraemon Movie 2026', 100, 0),
('The Nun 3', 120, 18);

INSERT INTO rooms (name, max_seats, status) VALUES
('Room 1', 100, 'active'),
('Room 2', 80, 'active'),
('Room 3', 120, 'maintenance');

INSERT INTO showtimes (movie_id, room_id, show_time, ticket_price) VALUES
(1, 1, '2026-05-02 10:00:00', 90000),
(2, 1, '2026-05-02 14:00:00', 100000),
(3, 2, '2026-05-02 09:00:00', 70000),
(4, 2, '2026-05-02 20:00:00', 110000),
(1, 2, '2026-05-03 18:00:00', 95000);

INSERT INTO bookings (showtime_id, customer_name, phone) VALUES
(1, 'Nguyen Van A', '0901111111'),
(1, 'Tran Thi B', '0902222222'),
(2, 'Le Van C', '0903333333'),
(2, 'Pham Thi D', '0904444444'),
(3, 'Hoang Van E', '0905555555'),
(3, 'Do Thi F', '0906666666'),
(4, 'Nguyen Van G', '0907777777'),
(4, 'Tran Van H', '0908888888'),
(5, 'Le Thi I', '0909999999'),
(5, 'Khach Huy Ve', '0987654321');

-- =========================
-- 4. XỬ LÝ SỰ CỐ
-- =========================

-- Phòng 1 bảo trì
UPDATE rooms
SET status = 'maintenance'
WHERE id = 1;

-- Chuyển lịch từ phòng 1 sang phòng 2
UPDATE showtimes
SET room_id = 2
WHERE room_id = 1;

-- Khách hủy vé
DELETE FROM bookings
WHERE phone = '0987654321';

-- Xóa phim id = 3 (đúng thứ tự FK)
DELETE FROM bookings
WHERE showtime_id IN (
    SELECT id FROM showtimes WHERE movie_id = 3
);

DELETE FROM showtimes
WHERE movie_id = 3;

DELETE FROM movies
WHERE id = 3;

-- =========================
-- 5. TRUY VẤN BÁO CÁO
-- =========================

-- 5.1 Phim 90 - 120 phút
SELECT *
FROM movies
WHERE duration_minutes BETWEEN 90 AND 120;

-- 5.2 Vé của lịch chiếu id = 2 (mới nhất trước)
SELECT *
FROM bookings
WHERE showtime_id = 2
ORDER BY booking_date DESC;

-- 5.3 Phim 18+ hoặc >150 phút
SELECT *
FROM movies
WHERE age_restriction = 18
   OR duration_minutes > 150;

-- 5.4 Lịch chiếu >100k trong tháng hiện tại
SELECT *
FROM showtimes
WHERE ticket_price > 100000
  AND MONTH(show_time) = MONTH(CURRENT_DATE())
  AND YEAR(show_time) = YEAR(CURRENT_DATE());

-- 5.5 (Nâng cao) Report JOIN đẹp
SELECT 
    s.id AS showtime_id,
    m.title AS movie_name,
    r.name AS room_name,
    s.show_time,
    s.ticket_price
FROM showtimes s
JOIN movies m ON s.movie_id = m.id
JOIN rooms r ON s.room_id = r.id
WHERE s.ticket_price > 100000
  AND MONTH(s.show_time) = MONTH(CURRENT_DATE())
  AND YEAR(s.show_time) = YEAR(CURRENT_DATE());