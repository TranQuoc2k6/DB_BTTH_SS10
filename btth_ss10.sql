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
    heart_rate int check (heart_rate > 0) not null,
    blood_pressure varchar(10) not null,
    record_time timestamp default(current_timestamp())
);

insert into patients (patient_id, full_name)
values
	('BN001', 'Nguyen Van A'),
	('BN002', 'Tran Thi B'),
	('BN003', 'Le Van C'),
	('BN004', 'Pham Thi D');

insert into vitals_logs (patient_id, heart_rate, blood_pressure, record_time)
values
	('BN001', 80, '120/80', '2026-05-05 08:00:00'),
	('BN001', 130, '140/90', '2026-05-05 09:00:00'),
	('BN002', 75, '110/70', '2026-05-05 08:30:00'),
	('BN003', 45, '90/60', '2026-05-05 08:45:00');
    
-- Tạo một Composite Index trên hai cột Patient_ID và Record_Time của bảng Vitals_Logs để tăng tốc độ lọc dữ liệu mới nhất.
explain analyze
select *
from vitals_logs
where record_time like '2026-05-05 08:30:00';

-- '-> Filter: (vitals_logs.record_time like \'2026-05-05 08:00:00\')  (cost=0.65 rows=1) (actual time=0.0332..0.0388 rows=1 loops=1)\n    
-- -> Table scan on vitals_logs  (cost=0.65 rows=4) (actual time=0.0247..0.0288 rows=4 loops=1)\n'


create index idx_Composite
on vitals_logs(patient_id, record_time);


-- '-> Filter: (vitals_logs.record_time like \'2026-05-05 08:00:00\')  (cost=0.65 rows=1) (actual time=0.0415..0.0514 rows=1 loops=1)\n  
--   -> Table scan on vitals_logs  (cost=0.65 rows=4) (actual time=0.0337..0.04 rows=4 loops=1)\n'




-- Tạo một View có tên ER_Dashboard_View thực hiện các nhiệm vụ:
-- Kết nối (JOIN) bảng bệnh nhân và bảng dữ liệu sinh tồn.
-- Nếu bệnh nhân mới nhập viện chưa có dữ liệu nhịp tim, hiển thị chữ "Pending" thay vì để trống (NULL). (Gợi ý: Dùng hàm COALESCE hoặc IFNULL).
-- Sử dụng CASE WHEN để tạo cột Urgency_Level:
-- Nếu Heart_Rate > 120 hoặc < 50: Hiển thị 'CRITICAL'.
-- Ngược lại: Hiển thị 'STABLE'.
create view ER_Dashboard_View as
select *
from patients as p
join vitals_logs as v
on p.patient_id = v.patient_id
