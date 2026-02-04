-- Phần 1: Thao tác với dữ liệu
CREATE TABLE Customer(
	customer_id VARCHAR(5) PRIMARY KEY,
	customer_full_name VARCHAR(100) NOT NULL,
	customer_email VARCHAR(100) NOT NULL UNIQUE,
	customer_phone VARCHAR(15) NOT NULL,
	customer_address VARCHAR(255) NOT NULL
);

CREATE TABLE Room(
	room_id VARCHAR(5) PRIMARY KEY,
	room_type VARCHAR(50) NOT NULL,
	room_price DECIMAL(10,2) NOT NULL,
	room_status VARCHAR(20) NOT NULL,
	room_area INT NOT NULL
);

CREATE TABLE Booking(
	booking_id SERIAL PRIMARY KEY,
	customer_id VARCHAR(5) NOT NULL,
	room_id VARCHAR(5) NOT NULL,
	check_in_date DATE NOT NULL,
	check_out_date DATE NOT NULL,
	total_amount DECIMAL(10,2) NOT NULL,
	
	CONSTRAINT FK_booking_customer 
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
	CONSTRAINT FK_booking_room
    FOREIGN KEY (room_id) REFERENCES Room(room_id)
);

CREATE TABLE Payment(
	payment_id SERIAL PRIMARY KEY,
	booking_id INT NOT NULL,
	payment_method VARCHAR(50) NOT NULL,
	payment_date DATE NOT NULL,
	payment_amount DECIMAL(10,2) NOT NULL,

	CONSTRAINT FK_payment_booking
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
);

--1
-- Customer 
INSERT INTO Customer (customer_id, customer_full_name, 
customer_email, customer_phone, customer_address) VALUES
('C001', 'Nguyen Anh Tu', 'tu.nguyen@example.com', '0912345678', 'Hanoi, Vietnam'),
('C002', 'Tran Thi Mai', 'mai.tran@example.com', '0923456789', 'Ho Chi Minh, Vietnam'),
('C003', 'Le Minh Hoang', 'hoang.le@example.com', '0934567890', 'Danang, Vietnam'),
('C004', 'Pham Hoang Nam', 'nam.pham@example.com', '0945678901', 'Hue, Vietnam'),
('C005', 'Vu Minh Thu', 'thu.vu@example.com', '0956789012', 'Hai Phong, Vietnam');

-- Room
INSERT INTO Room (room_id, room_type, room_price, room_status, room_area) VALUES
('R001', 'Single', 100.0, 'Available', 25),
('R002', 'Double', 150.0, 'Booked', 40),
('R003', 'Suite', 250.0, 'Available', 60),
('R004', 'Single', 120.0, 'Booked', 30),
('R005', 'Double', 160.0, 'Available', 35);

-- Booking 
INSERT INTO Booking (customer_id, room_id, 
check_in_date, check_out_date, total_amount) VALUES
('C001', 'R001', '2025-03-01', '2025-03-05', 400.0),
('C002', 'R002', '2025-03-02', '2025-03-06', 600.0),
('C003', 'R003', '2025-03-03', '2025-03-07', 1000.0),
('C004', 'R004', '2025-03-04', '2025-03-08', 480.0),
('C005', 'R005', '2025-03-05', '2025-03-09', 800.0);

-- Payment
INSERT INTO Payment (booking_id, payment_method, 
payment_date, payment_amount) VALUES
(1, 'Cash', '2025-03-05', 400.0),
(2, 'Credit Card', '2025-03-06', 600.0),
(3, 'Bank Transfer', '2025-03-07', 1000.0),
(4, 'Cash', '2025-03-08', 480.0),
(5, 'Credit Card', '2025-03-09', 800.0);


--3. cập nhật total_amount
UPDATE Booking
SET total_amount = R.room_price * (B.check_out_date - B.check_in_date) 
FROM Booking B
JOIN Room R ON B.room_id = R.room_id
WHERE R.room_status = 'Booked' 
 AND B.check_in_date < CURRENT_DATE;

SELECT * 
FROM Booking

--4.XÓA DATA
DELETE FROM Payment
WHERE payment_method = 'Cash'
 AND payment_amount <  500;

--test
SELECT * 
FROM Payment

--Phần 2. Truy vấn dữ liệu
--5. Lấy thông tin khách 
SELECT customer_id, customer_full_name, customer_email, customer_phone, customer_address
FROM Customer
ORDER BY customer_full_name ASC;

--6. Lấy thông tin các phòng khách sạn
SELECT room_id, room_type, room_price, room_area
FROM Room
ORDER BY room_price DESC;


--7. Lấy thông tin khách và phòng đã đặt
SELECT c.customer_id, c.customer_full_name, b.room_id, 
	b.check_in_date, b.check_out_date
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id;

--8. Lấy thông tin khách và tổng tiền
SELECT c.customer_id, c.customer_full_name, p.payment_method, p.payment_amount    
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Payment p ON b.booking_id = p.booking_id
ORDER BY p.payment_amount DESC;

--9. lấy thoogn tin khách từ vị trí thứ 2 đến 4 
-- sắp xếp theo tên khách
SELECT c.customer_id, c.customer_full_name, c.customer_email, c.customer_phone,
c.customer_address
FROM Customer c
ORDER BY customer_full_name
LIMIT 3 OFFSET 1;

--10. lấy ds khách đã đặt ít nhất 2 phòng và tổng tiền trên 1000
SELECT c.customer_id, c.customer_full_name, COUNT(b.room_id) as SOLUONGPHONGDAT
FROM Customer c
JOIN Booking b ON c.customer_id = b.customer_id
JOIN Payment p ON b.booking_id = p.booking_id
GROUP BY c.customer_id, c.customer_full_name
HAVING COUNT(b.room_id) >= 2 AND SUM(p.payment_amount) > 1000;


--11 Lấy danh sách các phòng có tổng số tiền thanh toán 
--dưới 1000 và có ít nhất 3 khách hàng đặt, 
--gồm mã phòng, loại phòng, giá phòng và tổng số tiền thanh toán
SELECT r.room_id, r.room_type, r.room_price,
	SUM(p.payment_amount) as "tổng số tiền thanh toán"
FROM Room r
JOIN Booking b ON b.room_id = r.room_id
JOIN Payment p ON b.booking_id = p.booking_id
GROUP BY r.room_id, r.room_type, r.room_price
HAVING SUM(p.payment_amount) <1000 AND 
		COUNT(DISTINCT b.customer_id) >= 3;


--12. Lấy danh sách các khách hàng 
--có tổng số tiền thanh toán lớn hơn 1000, 
--gồm mã khách hàng, họ tên khách hàng, mã phòng, tổng số tiền thanh toán.
SELECT c.customer_id, c.customer_full_name, 
	SUM(p.payment_amount) as "tổng số tiền thanh toán"
FROM Customer c
JOIN Booking b ON b.customer_id = c.customer_id
JOIN Payment p ON b.booking_id = p.booking_id
GROUP BY c.customer_id, c.customer_full_name, b.room_id
HAVING SUM(p.payment_amount) <1000; 

--13. Lấy danh sách các khách 
--hàng Mmã KH, Họ tên, Email, SĐT) có họ tên chứa chữ "Minh" 
--hoặc địa chỉ (address) ở "Hanoi". 
--Sắp xếp kết quả theo họ tên tăng dần.
SELECT c.customer_id, c.customer_full_name, c.customer_email, c.customer_phone
FROM Customer c
WHERE c.customer_full_name LIKE '%Minh%' OR c.customer_address LIKE '%Hà Nội%'
ORDER BY c.customer_full_name ASC;


--14. Lấy danh sách tất cả các phòng (Mã phòng, Loại phòng, Giá), 
--sắp xếp theo giá phòng giảm dần. 
--Hiển thị 5 phòng tiếp theo sau 5 phòng đầu tiên 
--(tức là lấy kết quả của trang thứ 2, biết mỗi trang có 5 phòng).
SELECT room_id, room_type, room_price
FROM Room
ORDER BY room_price DESC
LIMIT 5 OFFSET 5;

--Phần 3: Tạo view
--15. Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt, 
--với điều kiện ngày nhận phòng nhỏ hơn ngày 2025-03-10. 
--Cần hiển thị các thông tin sau: Mã phòng, Loại phòng, Mã khách hàng, họ tên khách hàng
CREATE VIEW v_booking_truoc_2025_03_10 AS
SELECT r.room_id, r.room_type, b.customer_id, c.customer_full_name
FROM Room r
JOIN Booking b ON b.room_id = r.room_id
JOIN Customer c ON c.customer_id = b.customer_id
WHERE  b.check_in_date < '2025-03-10';

--test
SELECT * FROM v_booking_truoc_2025_03_10;

--16.Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt, 
--với điều kiện diện tích phòng lớn hơn 30 m². 
--Cần hiển thị các thông tin sau: Mã khách hàng, Họ tên khách hàng, Mã phòng, Diện tích phòng
CREATE VIEW v_booking_khach_dat_DT_hon_30m AS
SELECT c.customer_id, c.customer_full_name, r.room_id, r.room_area
FROM Customer c
JOIN Booking b ON b.customer_id = c.customer_id
JOIN Room  r ON r.room_id = b.room_id
WHERE  r.room_area > 30;

SELECT * FROM v_booking_khach_dat_DT_hon_30m;


--Phần 4: Tạo Trigger
--17. Hãy tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vào bảng Booking. 
--Kiểm tra nếu ngày đặt phòng mà sau ngày trả phòng thì 
--thông báo lỗi với nội dung “Ngày đặt phòng không thể sau ngày trả phòng được !” 
--và hủy thao tác chèn dữ liệu vào bảng.
CREATE OR REPLACE FUNCTION check_insert_booking()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.check_in_date >= NEW.check_out_date THEN
        RAISE EXCEPTION 'Ngày nhận phòng không thể sau ngày trả phòng được!';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

--
CREATE TRIGGER check_insert_booking
    BEFORE INSERT ON Booking
    FOR EACH ROW
    EXECUTE FUNCTION check_insert_booking();

INSERT INTO Booking (customer_id, room_id, check_in_date, check_out_date, total_amount) 
VALUES ('C001', 'R001', '2026-04-10', '2025-04-05', 50000);

--18.  Hãy tạo một trigger có tên là update_room_status_on_booking 
--để tự động cập nhật trạng thái phòng thành "Booked" 
--khi một phòng được đặt (khi có bản ghi được INSERT vào bảng Booking).
CREATE OR REPLACE FUNCTION update_room_status_on_booking()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE Room 
    SET room_status = 'Booked'
    WHERE room_id = NEW.room_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
-- gắng trigger
CREATE TRIGGER update_room_status_on_booking
    AFTER INSERT ON Booking
    FOR EACH ROW
    EXECUTE FUNCTION update_room_status_on_booking();

--test
INSERT INTO Booking (customer_id, room_id, check_in_date, check_out_date, total_amount) 
VALUES ('C001', 'R003', '2026-02-10', '2026-02-15', 9900);

--Phần 5: Tạo Store Procedure
--19.  Viết store procedure có tên add_customer 
--để thêm mới một khách hàng với đầy đủ các thông tin cần thiết.
--Procedure này nhận các tham số đầu vào:
-- p_booking_id: Mã đặt phòng (booking_id).
-- p_payment_method: Phương thức thanh toán (payment_method).
-- p_payment_amount: Số tiền thanh toán (payment_amount).
-- p_payment_date: Ngày thanh toán (payment_date).
CREATE OR REPLACE PROCEDURE add_customer(
    p_customer_id VARCHAR(5),
    p_full_name VARCHAR(100),
    p_email VARCHAR(100),
    p_phone VARCHAR(15),
    p_address VARCHAR(255)
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Customer (customer_id, customer_full_name, customer_email, customer_phone, customer_address)
    VALUES (p_customer_id, p_full_name, p_email, p_phone, p_address);
    
    RAISE NOTICE 'Thêm khách hàng % thành công!', p_full_name;
END;
$$;
--test
CALL add_customer('C006', 'Thạch Quốc Điền', 'test@example.com', '0967890123', 'TP.HCM');

--20.Hãy tạo một Stored Procedure  có tên là add_payment 
--để thực hiện việc thêm một thanh toán mới cho một lần đặt phòng.
CREATE OR REPLACE PROCEDURE add_payment(
    p_booking_id INT,
    p_payment_method VARCHAR(50),
    p_payment_date DATE,
    p_payment_amount DECIMAL(10,2)
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Payment (booking_id, payment_method, payment_date, payment_amount)
    VALUES (p_booking_id, p_payment_method, p_payment_date, p_payment_amount);
    
    RAISE NOTICE 'Thêm thanh toán % cho booking % thành công!', p_payment_method, p_booking_id;
END;
$$;

-- test
CALL add_payment(1, 'Credit Card', CURRENT_DATE, 500.00);






