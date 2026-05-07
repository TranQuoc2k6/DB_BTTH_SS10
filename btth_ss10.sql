drop database if exists db_emergency;
create database db_emergency;
use db_emergency;

create table patients (
	patient_id char(5) primary key,
    full_name varchar(100) not null,
    admission_time timestamp default(current_timestamp())
);

create table vitals_logs (
	log_id int primary key auto_increment,
    patient_id char(5) not null, 
    foreign key	(patient_id) references patients(patient_id),
    heart_rate int,
    blood_pressure varchar(10) not null,
    record_time timestamp default(current_timestamp())
);

insert into patients (patient_id, full_name)
values
	('BN001', 'Nguyen Van A'),
	('BN002', 'Tran Thi B'),
	('BN003', 'Le Van C'),
	('BN004', 'Pham Thi D'),
    ('BN005', 'Hoang Van E'),
	('BN006', 'Do Thi F'),
	('BN007', 'Vu Van G'),
	('BN008', 'Bui Thi H'),
	('BN009', 'Dang Van I'),
	('BN010', 'Ngo Thi K'),
	('BN011', 'Pham Van L'),
	('BN012', 'Le Thi M'),
	('BN013', 'Tran Van N'),
	('BN014', 'Nguyen Thi O'),
	('BN015', 'Hoang Minh P'),
	('BN016', 'Vo Thi Q'),
	('BN017', 'Mai Van R'),
	('BN018', 'Huynh Thi S'),
	('BN019', 'Phan Van T'),
	('BN020', 'Truong Thi U'),
	('BN021', 'Dinh Van V'),
	('BN022', 'Cao Thi W'),
	('BN023', 'Ly Van X'),
	('BN024', 'Dao Thi Y'),
	('BN025', 'Kieu Van Z'),
	('BN026', 'Ton That A'),
	('BN027', 'Ta Thi B'),
	('BN028', 'Luu Van C'),
	('BN029', 'Chau Thi D'),
	('BN030', 'Nguyen Quoc E'),
	('BN031', 'Tran Gia F'),
	('BN032', 'Le Minh G'),
	('BN033', 'Pham Duc H'),
	('BN034', 'Vo Thanh I');

insert into vitals_logs (patient_id, heart_rate, blood_pressure, record_time)
values
	('BN001', 80, '120/80', '2026-05-05 08:00:00'),
	('BN001', 130, '140/90', '2026-05-05 09:00:00'),
	('BN002', 75, '110/70', '2026-05-05 08:30:00'),
	('BN003', 45, '90/60', '2026-05-05 08:45:00'),
    ('BN005', 82, '118/78', '2026-05-05 09:10:00'),
	('BN006', 95, '125/85', '2026-05-05 09:15:00'),
	('BN007', null, '110/70', '2026-05-05 09:20:00'),
	('BN008', 101, '135/88', '2026-05-05 09:25:00'),
	('BN009', 67, '105/65', '2026-05-05 09:30:00'),
	('BN010', 120, '145/95', '2026-05-05 09:35:00'),
	('BN011', null, '112/72', '2026-05-05 09:40:00'),
	('BN012', 89, '122/80', '2026-05-05 09:45:00'),
	('BN013', 58, '98/60', '2026-05-05 09:50:00'),
	('BN014', 110, '138/90', '2026-05-05 09:55:00'),

	('BN015', 84, '119/79', '2026-05-05 10:00:00'),
	('BN016', 97, '128/84', '2026-05-05 10:05:00'),
	('BN017', 73, '111/71', '2026-05-05 10:10:00'),
	('BN018', 115, '142/92', '2026-05-05 10:15:00'),
	('BN019', 65, '100/60', '2026-05-05 10:20:00'),
	('BN020', 92, '126/82', '2026-05-05 10:25:00'),
	('BN021', 78, '117/76', '2026-05-05 10:30:00'),
	('BN022', 88, '121/79', '2026-05-05 10:35:00'),
	('BN023', 54, '92/58', '2026-05-05 10:40:00'),
	('BN024', 108, '136/89', '2026-05-05 10:45:00'),

	('BN025', 81, '116/77', '2026-05-05 10:50:00'),
	('BN026', 99, '130/86', '2026-05-05 10:55:00'),
	('BN027', 74, '109/69', '2026-05-05 11:00:00'),
	('BN028', 118, '144/93', '2026-05-05 11:05:00'),
	('BN029', 69, '107/67', '2026-05-05 11:10:00'),
	('BN030', 86, '120/80', '2026-05-05 11:15:00'),
	('BN031', 77, '114/74', '2026-05-05 11:20:00'),
	('BN032', 91, '124/83', '2026-05-05 11:25:00'),
	('BN033', 49, '89/55', '2026-05-05 11:30:00'),
	('BN034', 112, '140/91', '2026-05-05 11:35:00');
    
-- Tạo một Composite Index trên hai cột Patient_ID và Record_Time của bảng Vitals_Logs để tăng tốc độ lọc dữ liệu mới nhất.
create index idx_Composite
on vitals_logs(patient_id, record_time);


-- Tạo một View có tên ER_Dashboard_View thực hiện các nhiệm vụ:
-- Kết nối (JOIN) bảng bệnh nhân và bảng dữ liệu sinh tồn.
-- Nếu bệnh nhân mới nhập viện chưa có dữ liệu nhịp tim, hiển thị chữ "Pending" thay vì để trống (NULL). (Gợi ý: Dùng hàm COALESCE hoặc IFNULL).
-- Sử dụng CASE WHEN để tạo cột Urgency_Level:
-- Nếu Heart_Rate > 120 hoặc < 50: Hiển thị 'CRITICAL'.
-- Ngược lại: Hiển thị 'STABLE'.

create or replace view ER_Dashboard_View as
select 
	p.full_name, 
    p.admission_time, 
    v.patient_id, 
    v.heart_rate,
    v.blood_pressure,
    v.record_time,
    ifnull(v.heart_rate, 'Pending') as hear_rate,
	case
		when v.heart_rate > 120 or v.heart_rate < 50 then 'CRITICAL'
		else 'STABLE'
	end as Urgency_Level
from patients as p
left join vitals_logs as v
on p.patient_id = v.patient_id
where v.record_time = (
	select max(v2.record_time)
    from vitals_logs as v2
    where v2.patient_id = p.patient_id
)
or record_time is null;

update ER_Dashboard_View
set v.heart_rate = 50
where p.patient_id = 'BN002';
-- Error Code: 1288. The target table ER_Dashboard_View of the UPDATE is not updatable
-- không thể update vì view này đã bị join bảng
