# Phase 1 — ER model and 3NF
```mermaid
erDiagram
 DEPARTMENT ||--o{ EMPLOYEE : contains
 EMPLOYEE ||--o{ ATTENDANCE : records
 EMPLOYEE ||--o{ LEAVE_REQUEST : requests
 EMPLOYEE ||--o{ SALARY : has_history
 EMPLOYEE ||--o{ PAYROLL : receives
 EMPLOYEE o|--o{ LEAVE_REQUEST : approves
```
**Cardinality:** one department has many employees; one employee has many attendance rows, leave requests, salary versions and payroll months. An employee may approve many leave requests. Attendance is unique per employee/date; payroll is unique per employee/month.

**Normalization:** 1NF is satisfied because all fields are atomic and repeating daily attendance is represented as separate rows. 2NF is satisfied because every table uses a single-column primary key and each non-key attribute describes that key. 3NF is satisfied by separating Department from Employee and separating attendance, leave, salary history and payroll snapshots. No non-key attribute depends transitively on another non-key attribute.

**Relational schema:** Department(department_id PK, department_name UNIQUE); Employee(employee_id PK, department_id FK, full_name, email UNIQUE, phone, job_title, hire_date, employment_status); Attendance(attendance_id PK, employee_id FK, attendance_date, check_in, check_out, status, late_minutes, remarks, UNIQUE(employee_id,attendance_date)); Leave_Request(leave_id PK, employee_id FK, start_date, end_date, leave_type, reason, approval_status, approved_by FK, created_at); Salary(salary_id PK, employee_id FK, effective_from, basic_salary, hra, allowances, deductions, UNIQUE(employee_id,effective_from)); Payroll(payroll_id PK, employee_id FK, salary_month, gross_salary, tax_amount, other_deductions, net_salary, payment_status, generated_at, UNIQUE(employee_id,salary_month)). Exact DDL is in `database/schema.sql`.
