CREATE DATABASE System_manager;
USE System_manager;

CREATE TABLE Passengers (
	passenger_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE
);

CREATE TABLE Airlines (
	airline_id VARCHAR(5) PRIMARY KEY NOT NULL,
    airline_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Flights (
	flight_id VARCHAR(5) PRIMARY KEY NOT NULL,
    route_name VARCHAR(100) NOT NULL UNIQUE,
    airline_id VARCHAR(5) NOT NULL,
    FOREIGN KEY(airline_id) REFERENCES Airlines(airline_id),
    ticket_price DECIMAL(10, 2) NOT NULL,
    available_seats INT NOT NULL
);

CREATE TABLE Bookings (
	booking_id INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    passenger_id VARCHAR(5) NOT NULL,
    FOREIGN KEY (passenger_id) REFERENCES Passengers(passenger_id),
    flight_id VARCHAR(5) NOT NULL,
	FOREIGN KEY (flight_id) REFERENCES Flights(flight_id),
    status ENUM('Booked', 'Boarded', 'Cancelled') NOT NULL,
    booking_date DATE NOT NULL
);

INSERT INTO Passengers (passenger_id,full_name,email,phone)
VALUES
('P01','Trần Văn Bình','binh.tv@gmail.com','0981111111'),
('P02','Lê Thị Hoa','hoa.lt@gmail.com','0982222222'),
('P03','Nguyễn Trọng Tuấn','tuan.nt@gmail.com','0983333333'),
('P04','Hoàng Minh Châu','chau.hm@gmail.com','0984444444'),
('P05','Đinh Kiều Oanh','oanh.dk@gmail.com','0985555555');

INSERT INTO Airlines (airline_id,airline_name)
VALUES 
('A01','Vietnam Airlines'),
('A02','VietJet Air'),
('A03','Bamboo Airways'),
('A04','Pacific Airlines');

INSERT INTO Flights (flight_id,route_name,airline_id,ticket_price,available_seats)
VALUES 
('F01','HN-HCM','A01',2500000,50),
('F02','HN-DN','A01',1500000,30),
('F03','HCM-DN','A02',1200000,40),
('F04','HN-PQ','A03',3000000,20),
('F05','HCM-DL','A04',1000000,15);

INSERT INTO Bookings (passenger_id,flight_id,status,booking_date)
VALUES 
('P01','F01','Booked','2025-10-01'),
('P02','F03','Boarded','2025-10-02'),
('P01','F02','Boarded','2025-10-03'),
('P04','F05','Cancelled','2025-10-04'),
('P05','F01','Booked','2025-10-05');

SELECT * FROM Passengers ;
SELECT * FROM Airlines ;
SELECT * FROM Flights ;
SELECT * FROM Bookings ;

-- cập nhật ghế trống và tiền vé của chuyến bay HN-PQ
UPDATE Flights
SET available_seats = available_seats + 10, ticket_price = ticket_price * 1.05
WHERE route_name = 'HN-PQ';

-- cập nhật số điện thoại của khách hàng có id là P03
UPDATE Passengers
SET phone = '0999999999'
WHERE passenger_id = 'P03';

-- xóa bookings có vé trạng thái là cancelled và có thời gian trước 2025-10-3
DELETE FROM Bookings 
WHERE status = 'Cancelled' AND booking_date < '2025-10-03';

-- Hiển thị Chuyến bay có giá vé từ 1200000 đến 2500000 có số ghế trống lớn 0
SELECT flight_id, route_name, ticket_price
FROM Flights
WHERE (ticket_price BETWEEN 1200000 AND 2500000) AND available_seats > 0;

-- Hiển thị các khách hàng bắt đầu tên bằng Trần
SELECT full_name, email
FROM Passengers
WHERE full_name LIKE 'Trần%';

-- Hiển thị 3 chuyến bay có giá vé lớn nhất
SELECT flight_id, route_name
FROM Flights
ORDER BY ticket_price DESC
LIMIT 3;

-- Hiển thị 2 chuyến bay sau khi loại 2 chuyến bay đầu
SELECT route_name, available_seats 
FROM Flights
LIMIT 2 OFFSET 2;

-- Hiển thị danh sách có vé là trạng thái booked
SELECT booking_id, full_name, route_name, booking_date
FROM Passengers P
JOIN Bookings B ON P.passenger_id = B.passenger_id
JOIN Flights F ON F.flight_id = B.flight_id
WHERE B.status = 'Booked';

-- Hiển thị các hãng máy bay cả kể có hảng chưa có chuyến bay nào
SELECT A.* , route_name
FROM Airlines A
LEFT JOIN Flights F ON F.airline_id = A.airline_id;

-- hiển thị tổng số booking của từng trạng thái
SELECT status, COUNT(status) Total_Bookings
FROM Bookings 
GROUP BY status;

-- Hiển thị khách hàng có số lần đặt vé từ 2 lần trở lên
SELECT full_name 
FROM Passengers P
JOIN Bookings B ON P.passenger_id = B.passenger_id 
GROUP BY full_name
HAVING COUNT(flight_id) >= 2;

-- Hiển thị các chuyến bay có giá vé bé hơn giá trung bình của tất cả các chuyến bay
SELECT flight_id, route_name, ticket_price
FROM Flights F1
WHERE F1.ticket_price < (SELECT AVG(F2.ticket_price) FROM Flights F2 );

-- Hiển thị tên khách hàng đã từng đi chuyến bay HN-HCM
SELECT P.full_name, P.phone 
FROM Passengers P
WHERE P.passenger_id IN 
(SELECT P1.passenger_id 
FROM Passengers P1
JOIN Bookings B ON P1.passenger_id = B.passenger_id
JOIN Flights F ON F.flight_id = B.flight_id
WHERE route_name = 'HN-HCM');


