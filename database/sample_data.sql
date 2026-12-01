USE payroll_attendance;
INSERT INTO department(department_name) VALUES('Engineering'),('Data Science'),('Human Resources'),('QA');
INSERT INTO employee(department_id,full_name,email,phone,job_title,hire_date) VALUES
(1,'Aarav Sharma','employee1@techfirm.com','9876500001','Software Engineer','2023-02-10'),
(1,'Diya Verma','diya@techfirm.com','9876500002','Backend Developer','2022-07-18'),
(2,'Kabir Singh','kabir@techfirm.com','9876500003','Data Analyst','2023-04-03'),
(2,'Ananya Gupta','ananya@techfirm.com','9876500004','ML Engineer','2021-11-21'),
(3,'Ishaan Mehta','ishaan@techfirm.com','9876500005','HR Executive','2022-01-12'),
(4,'Meera Rao','meera@techfirm.com','9876500006','QA Engineer','2023-06-05'),
(1,'Arjun Patel','arjun@techfirm.com','9876500007','Full Stack Developer','2020-09-14'),
(4,'Sara Khan','sara@techfirm.com','9876500008','Test Engineer','2022-12-01'),
(2,'Vivaan Das','vivaan@techfirm.com','9876500009','Data Engineer','2021-05-17'),
(1,'Riya Nair','riya@techfirm.com','9876500010','UI Developer','2024-01-08'),
(1,'Dev Malhotra','dev@techfirm.com','9876500011','DevOps Engineer','2022-08-22'),
(2,'Myra Joshi','myra@techfirm.com','9876500012','AI Engineer','2023-03-13');
INSERT INTO salary(employee_id,effective_from,basic_salary,hra,allowances,deductions) VALUES
(1,'2026-01-01',42000,12000,5000,1500),(2,'2026-01-01',48000,14000,4000,1800),
(3,'2026-01-01',39000,11000,3500,1200),(4,'2026-01-01',55000,16000,6000,2200),
(5,'2026-01-01',35000,10000,3000,1000),(6,'2026-01-01',37000,10500,3000,1100),
(7,'2026-01-01',62000,18000,7000,2500),(8,'2026-01-01',36000,10000,2500,1000),
(9,'2026-01-01',50000,14500,5000,2000),(10,'2026-01-01',40000,11500,3500,1300),
(11,'2026-01-01',52000,15000,5500,2100),(12,'2026-01-01',58000,17000,6500,2300);
INSERT INTO attendance(employee_id,attendance_date,check_in,check_out,status,late_minutes,remarks)
SELECT e.employee_id,d.dt,IF(MOD(e.employee_id+DAY(d.dt),5)=0,'09:25:00','09:00:00'),
'18:00:00','PRESENT',IF(MOD(e.employee_id+DAY(d.dt),5)=0,25,0),'Sample attendance'
FROM employee e CROSS JOIN (
 SELECT DATE('2026-01-05') dt UNION ALL SELECT '2026-01-12' UNION ALL SELECT '2026-01-19' UNION ALL SELECT '2026-01-26'
 UNION ALL SELECT '2026-02-02' UNION ALL SELECT '2026-02-09' UNION ALL SELECT '2026-02-16' UNION ALL SELECT '2026-02-23'
 UNION ALL SELECT '2026-03-02' UNION ALL SELECT '2026-03-09' UNION ALL SELECT '2026-03-16' UNION ALL SELECT '2026-03-23'
) d WHERE e.employee_id<=10;
INSERT INTO leave_request(employee_id,start_date,end_date,leave_type,reason,approval_status,approved_by)
VALUES(2,'2026-02-10','2026-02-11','CASUAL','Personal work','APPROVED',5),
(4,'2026-03-12','2026-03-12','SICK','Unwell','APPROVED',5),
(8,'2026-01-20','2026-01-20','EARNED','Family event','PENDING',NULL);
CALL sp_generate_payroll('2026-01-01');
CALL sp_generate_payroll('2026-02-01');
CALL sp_generate_payroll('2026-03-01');
