DROP DATABASE IF EXISTS payroll_attendance;
CREATE DATABASE payroll_attendance CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE payroll_attendance;

CREATE TABLE department (
 department_id INT AUTO_INCREMENT PRIMARY KEY,
 department_name VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE employee (
 employee_id INT AUTO_INCREMENT PRIMARY KEY,
 department_id INT NOT NULL,
 full_name VARCHAR(120) NOT NULL,
 email VARCHAR(150) NOT NULL UNIQUE,
 phone VARCHAR(20), job_title VARCHAR(80) NOT NULL, hire_date DATE NOT NULL,
 employment_status ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
 FOREIGN KEY(department_id) REFERENCES department(department_id)
);
CREATE TABLE attendance (
 attendance_id BIGINT AUTO_INCREMENT PRIMARY KEY,
 employee_id INT NOT NULL, attendance_date DATE NOT NULL,
 check_in TIME, check_out TIME,
 status ENUM('PRESENT','ABSENT','HALF_DAY','HOLIDAY','ON_LEAVE') NOT NULL,
 late_minutes INT NOT NULL DEFAULT 0, remarks VARCHAR(255),
 UNIQUE(employee_id,attendance_date),
 CHECK(late_minutes>=0),
 CHECK(check_out IS NULL OR check_in IS NULL OR check_out>check_in),
 FOREIGN KEY(employee_id) REFERENCES employee(employee_id)
);
CREATE TABLE leave_request (
 leave_id BIGINT AUTO_INCREMENT PRIMARY KEY,
 employee_id INT NOT NULL, start_date DATE NOT NULL, end_date DATE NOT NULL,
 leave_type ENUM('CASUAL','SICK','EARNED','UNPAID') NOT NULL,
 reason VARCHAR(255),
 approval_status ENUM('PENDING','APPROVED','REJECTED') NOT NULL DEFAULT 'PENDING',
 approved_by INT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CHECK(end_date>=start_date),
 FOREIGN KEY(employee_id) REFERENCES employee(employee_id),
 FOREIGN KEY(approved_by) REFERENCES employee(employee_id)
);
CREATE TABLE salary (
 salary_id INT AUTO_INCREMENT PRIMARY KEY, employee_id INT NOT NULL,
 effective_from DATE NOT NULL, basic_salary DECIMAL(12,2) NOT NULL,
 hra DECIMAL(12,2) NOT NULL DEFAULT 0, allowances DECIMAL(12,2) NOT NULL DEFAULT 0,
 deductions DECIMAL(12,2) NOT NULL DEFAULT 0,
 UNIQUE(employee_id,effective_from),
 CHECK(basic_salary>=0 AND hra>=0 AND allowances>=0 AND deductions>=0),
 FOREIGN KEY(employee_id) REFERENCES employee(employee_id)
);
CREATE TABLE payroll (
 payroll_id BIGINT AUTO_INCREMENT PRIMARY KEY, employee_id INT NOT NULL,
 salary_month DATE NOT NULL, gross_salary DECIMAL(12,2) NOT NULL,
 tax_amount DECIMAL(12,2) NOT NULL, other_deductions DECIMAL(12,2) NOT NULL,
 net_salary DECIMAL(12,2) NOT NULL,
 payment_status ENUM('DRAFT','PROCESSED','PAID') NOT NULL DEFAULT 'DRAFT',
 generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 UNIQUE(employee_id,salary_month),
 CHECK(gross_salary>=0 AND tax_amount>=0 AND other_deductions>=0 AND net_salary>=0),
 FOREIGN KEY(employee_id) REFERENCES employee(employee_id)
);

CREATE INDEX idx_attendance_date_employee ON attendance(attendance_date,employee_id);
CREATE INDEX idx_attendance_employee_date ON attendance(employee_id,attendance_date);
CREATE INDEX idx_leave_employee_dates ON leave_request(employee_id,start_date,end_date);
CREATE INDEX idx_payroll_month_employee ON payroll(salary_month,employee_id);

DELIMITER $$
CREATE TRIGGER trg_leave_insert BEFORE INSERT ON leave_request FOR EACH ROW
BEGIN
 IF NEW.end_date<NEW.start_date THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid leave dates'; END IF;
 IF NEW.approval_status='APPROVED' AND EXISTS(
  SELECT 1 FROM leave_request l WHERE l.employee_id=NEW.employee_id AND l.approval_status='APPROVED'
  AND NEW.start_date<=l.end_date AND NEW.end_date>=l.start_date)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Overlapping approved leave'; END IF;
END$$
CREATE TRIGGER trg_leave_update BEFORE UPDATE ON leave_request FOR EACH ROW
BEGIN
 IF NEW.end_date<NEW.start_date THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid leave dates'; END IF;
 IF NEW.approval_status='APPROVED' AND EXISTS(
  SELECT 1 FROM leave_request l WHERE l.employee_id=NEW.employee_id AND l.leave_id<>OLD.leave_id
  AND l.approval_status='APPROVED' AND NEW.start_date<=l.end_date AND NEW.end_date>=l.start_date)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Overlapping approved leave'; END IF;
END$$
CREATE TRIGGER trg_salary_insert BEFORE INSERT ON salary FOR EACH ROW
BEGIN
 IF NEW.basic_salary<0 OR NEW.hra<0 OR NEW.allowances<0 OR NEW.deductions<0
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Salary values cannot be negative'; END IF;
END$$
CREATE FUNCTION fn_tax_amount(gross DECIMAL(12,2)) RETURNS DECIMAL(12,2) DETERMINISTIC
BEGIN
 RETURN ROUND(IF(gross<=50000,gross*0.05,2500+(gross-50000)*0.10),2);
END$$
CREATE FUNCTION fn_net_salary(gross DECIMAL(12,2),tax DECIMAL(12,2),ded DECIMAL(12,2))
RETURNS DECIMAL(12,2) DETERMINISTIC
BEGIN RETURN GREATEST(0,gross-tax-ded); END$$

CREATE PROCEDURE sp_generate_payroll(IN p_month DATE)
BEGIN
 DECLARE finished INT DEFAULT 0;
 DECLARE emp INT; DECLARE b DECIMAL(12,2); DECLARE h DECIMAL(12,2);
 DECLARE a DECIMAL(12,2); DECLARE d DECIMAL(12,2);
 DECLARE g DECIMAL(12,2); DECLARE t DECIMAL(12,2);
 DECLARE c CURSOR FOR
  SELECT e.employee_id,s.basic_salary,s.hra,s.allowances,s.deductions
  FROM employee e JOIN salary s ON s.employee_id=e.employee_id
  WHERE e.employment_status='ACTIVE'
  AND s.effective_from=(SELECT MAX(s2.effective_from) FROM salary s2
    WHERE s2.employee_id=e.employee_id AND s2.effective_from<=LAST_DAY(p_month));
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET finished=1;
 START TRANSACTION; OPEN c;
 payroll_loop: LOOP
  FETCH c INTO emp,b,h,a,d;
  IF finished=1 THEN LEAVE payroll_loop; END IF;
  SET g=b+h+a; SET t=fn_tax_amount(g);
  INSERT INTO payroll(employee_id,salary_month,gross_salary,tax_amount,other_deductions,net_salary,payment_status)
  VALUES(emp,DATE_FORMAT(p_month,'%Y-%m-01'),g,t,d,fn_net_salary(g,t,d),'PROCESSED')
  ON DUPLICATE KEY UPDATE gross_salary=VALUES(gross_salary),tax_amount=VALUES(tax_amount),
   other_deductions=VALUES(other_deductions),net_salary=VALUES(net_salary),payment_status='PROCESSED';
 END LOOP;
 CLOSE c; COMMIT;
END$$
DELIMITER ;

CREATE ROLE IF NOT EXISTS 'hr_admin_role','employee_read_role';
GRANT SELECT,INSERT,UPDATE,DELETE,EXECUTE ON payroll_attendance.* TO 'hr_admin_role';
GRANT SELECT ON payroll_attendance.department TO 'employee_read_role';
GRANT SELECT ON payroll_attendance.employee TO 'employee_read_role';
GRANT SELECT ON payroll_attendance.attendance TO 'employee_read_role';
GRANT SELECT ON payroll_attendance.leave_request TO 'employee_read_role';
GRANT SELECT ON payroll_attendance.salary TO 'employee_read_role';
GRANT SELECT ON payroll_attendance.payroll TO 'employee_read_role';
