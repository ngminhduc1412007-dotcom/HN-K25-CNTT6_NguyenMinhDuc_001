-- Kiểm tra kết thúc môn IT202
-- Mã đề 001

-- Tạo và sử dụng database
create database final;
use final;

drop database final;

-- THIẾT KẾ CSDL & CHÈN DỮ LIỆU
-- 1.1. Thiết kế bảng
-- Bảng Shippers
create table Shippers (
	driver_id int primary key auto_increment,
    full_name varchar(100) not null,
    phone_number varchar(15) not null unique,
    license_type varchar(5) not null,
    rating decimal(10,2) not null check(rating between 0 and 5) default 5.0
);

-- Bảng Vehicle_Details
create table Vehicle_Details (
	vehicle_id varchar(5) primary key,
    driver_id int not null,
    foreign key(driver_id) references Shippers(driver_id),
    license_plate varchar(10) not null unique,
    vehicle_type varchar(20) not null check(vehicle_type in ('Truck', 'Motorbike', 'Container')),
    max_payload decimal(18,2) check (max_payload > 0) not null
);

-- Bảng Shipments
create table Shipments (
	shipment_id varchar(5) primary key,
    product_name varchar(100) not null,
    actual_weight decimal(18,2) not null check(actual_weight > 0),
    shipment_value decimal(18,2) not null,
    shipment_status varchar(20) not null check(shipment_status in ('In Transit', 'Delivered', 'Returned'))
);

-- Bảng Delivery_Orders
create table Delivery_Orders (
	order_id varchar(5) primary key,
    shipment_id varchar(5) not null,
    foreign key (shipment_id) references Shipments(shipment_id),
    driver_id int not null,
    foreign key (driver_id) references Shippers(driver_id),
    vehicle_id varchar(5) not null,
    foreign key (vehicle_id) references Vehicle_Details(vehicle_id),
    assigned_time datetime default current_timestamp not null,
    shipping_fee decimal(10,2) not null,
    order_status varchar(20) not null check(order_status in ('Pending', 'Processing', 'Finished', 'Cancelled'))
);

-- Bảng Delivery_Log
create table Delivery_Log (
	log_id int primary key auto_increment,
    order_id varchar(5) not null,
    foreign key (order_id) references Delivery_Orders(order_id),
    current_location varchar(50) not null,
    log_time datetime default current_timestamp not null,
    note varchar(100) not null
);

-- 1.2 Thao tác dữ liệu DML 
-- Viết câu lệnh INSERT dữ liệu mẫu
-- Thêm dữ liệu bảng Shippers
insert into Shippers (driver_id, full_name, phone_number, license_type, rating) values
(1, 'Nguyen Van An', '0901234567', 'C', 4.8),
(2, 'Tran Thi Binh', '0912345678', 'A2', 5.0),
(3, 'Le Hoang Nam', '0983456789', 'FC', 4.2),
(4, 'Pham Minh Duc', '0354567890', 'B2', 4.9),
(5, 'Hoang Quoc Viet', '0775678901', 'C', 4.7);

-- Thêm dữ liệu bảng Vehicle_Details
insert into Vehicle_Details (vehicle_id, driver_id, license_plate, vehicle_type, max_payload) values
('101', 1, '29C-123.45', 'Truck', 3500),
('102', 2, '59A-888.88', 'Motorbike', 500),
('103', 3, '15R-999.99', 'Container', 32000),
('104', 4, '30F-111.22', 'Truck', 1500),
('105', 5, '43C-444.55', 'Truck', 5000);

-- Thêm dữ liệu bảng Shipments
insert into Shipments (shipment_id, product_name, actual_weight, shipment_value, shipment_status) values
('5001', 'Smart TV Samsung 55 inch', 25.5, 15000000, 'In Transit'),
('5002', 'Laptop Dell XPS', 2.0, 35000000, 'Delivered'),
('5003', 'Máy nén khí công nghiệp', 450.0, 120000000, 'In Transit'),
('5004', 'Thùng trái cây nhập khẩu', 115.0, 2500000, 'Returned'),
('5005', 'Máy giặt LG Inverter', 70.0, 9500000, 'In Transit');

-- Thêm dữ liệu bảng Delivery_Orders
insert into Delivery_Orders (order_id, shipment_id, driver_id, vehicle_id, assigned_time, shipping_fee, order_status) values 
('9001', '5001', 1, '101', '2024-05-20 08:00:00', 2000000, 'Processing'),
('9002', '5002', 2, '102', '2024-05-20 09:30:00', 3500000, 'Finished'),
('9003', '5003', 3, '103', '2024-05-20 10:15:00', 2500000, 'Processing'),
('9004', '5004', 4, '104', '2024-05-21 07:00:00', 1500000, 'Finished'),
('9005', '5005', 5, '105', '2024-05-21 08:45:00', 2500000, 'Pending');

-- Thêm dữ liệu bảng Delivery_Log
insert into Delivery_Log ( log_id, order_id, current_location, log_time, note) values 
(1, '9001', 'Kho tổng (Hà Nội)', '2024-05-20 08:15:00', 'Rời kho'),
(2, '9001', 'Trạm thu phí Phủ Lý', '2024-05-20 10:00:00', 'Đang giao'),
(3, '9002', 'Quận 1, TP.HCM', '2024-05-20 10:30:00', 'Đã đến điểm đích'),
(4, '9003', 'Cảng Hải Phòng', '2024-05-21 11:00:00', 'Rời kho'),
(5, '9004', 'Kho hoàn hàng (Đà Nẵng)', '2024-05-21 14:00:00', 'Đã nhập kho trả hàng');

set sql_safe_updates = 0;

-- Yêu cầu thao tác dữ liệu: 
-- 1. Tăng phí vận chuyển thêm 10% cho tất cả phiếu điều phối:
	-- có trạng thái 'Finished'
	-- và có trọng lượng hàng hóa lớn hơn 100kg
update Delivery_Orders
set shipping_fee = shipping_fee * 1.1
where status = 'Finished';

-- 2. Xóa các bản ghi trong Delivery_Log có thời điểm ghi nhận trước ngày: 2024-05-21
delete from Delivery_Log 
where year(log_time) < 2024-05-21;

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- Câu 1: 
-- Liệt kê:
	-- Biển số xe.
	-- Loại xe.
	-- Tải trọng tối đa.
-- của các phương tiện:
	-- có trọng tải lớn hơn 5000kg.
	-- hoặc thuộc loại 'Container'.
select license_plate, vehicle_type, max_payload
from Vehicle_Details
where max_payload > 5000 and vehicle_type = 'Container';

-- Câu 2: 
-- Lấy:
	-- Họ và tên đầy đủ.
	-- Số điện thoại.
-- của các tài xế:
	-- có Rating từ 4.5 đến 5.0.
	-- và số điện thoại bắt đầu bằng '090'.
select full_name, phone_number
from Shippers
where (rating between 4.5 and 5.0) and phone_number like '090%';

-- Câu 3: 
-- Hiển thị danh sách vận đơn ở trang thứ 2.
-- Điều kiện:
	-- mỗi trang có 2 bản ghi
	-- sắp xếp giảm dần theo Shipment Value
select shipment_id, product_name, actual_weight, shipment_value, shipment_status
from Shipments
order by shipment_value desc
limit 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- Câu 1: 
-- Hiển thị:
	-- Họ tên tài xế
	-- Mã vận đơn
	-- Tên hàng hóa
	-- Phí vận chuyển
	-- Ngày điều phối
select s.full_name, sm.shipment_id, sm.product_name, dor.shipping_fee, dor.assigned_time
from Shippers s
join Delivery_Orders dor
on s.driver_id = dor.driver_id
join Shipments sm
on sm.shipment_id = dor.shipment_id;

-- Câu 2: 
-- Tính tổng phí vận chuyển của mỗi tài xế.
-- Chỉ hiển thị:
-- các tài xế có tổng phí vận chuyển > 3.000.000 VNĐ
select s.driver_id, s.full_name, sum(dor.shipping_fee) as total_shipping_fee
from Shippers s
join Delivery_Orders dor
on s.driver_id = dor.driver_id
group by s.driver_id
having sum(dor.shipping_fee) > 3000000;

-- Câu 3: Tìm thông tin tài xế có điểm đánh giá cao nhất.
select driver_id, full_name, phone_number, license_type, max(rating) as highest_rating
from Shippers
group by driver_id
having max(rating)
order by max(rating) desc
limit 1;

-- PHẦN 4: INDEX VÀ VIEW
-- Câu 1: Tạo một Composite Index tên: idx_shipment_status_value trên bảng Shipments gồm:
	-- Shipment Status
	-- Shipment Value
create index idx_shipment_status_value
on Shipments(shipment_status, shipment_value);

-- Câu 2: Tạo một View tên:  vw_driver_performance 
-- Hiển thị: 
	-- Họ tên tài xế
	-- Tổng số đơn đã nhận
	-- Tổng doanh thu phí vận chuyển
-- Không tính các đơn có trạng thái: Cancelled 


