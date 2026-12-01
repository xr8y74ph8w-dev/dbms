# Payroll & Attendance DBMS Capstone — Submission Report

**Submitted by:** Prabhat Tewatia  
**Roll Number:** 2501730207

# Final Report — Payroll & Attendance DBMS

## Phase 2: Procedures and validation
DDL, PK/FK, UNIQUE/CHECK constraints, indexes, triggers and stored routines are in `database/schema.sql`. `fn_tax_amount` calculates demo tax; `fn_net_salary` calculates take-home pay; `sp_generate_payroll` selects the latest effective salary and creates monthly payroll inside a transaction. Triggers reject overlapping approved leave and invalid salary/leave data. Sample dataset contains 12 employees, with attendance entries over January, February and March 2026.

Gross = basic + HRA + allowances. Demo tax = 5% up to ₹50,000; above that = ₹2,500 + 10% of excess. Net = max(0, gross − tax − deductions). This is illustrative, not statutory tax guidance.

## Phase 3: Reports and indexes
The Flask HR reports screen generates monthly attendance summary, salary slips and late-mark report. Indexes support date/employee attendance reports, employee attendance history, leave overlap checks and monthly payroll lookup.
```sql
EXPLAIN SELECT employee_id,COUNT(*),SUM(late_minutes)
FROM attendance
WHERE attendance_date >= '2026-03-01' AND attendance_date < '2026-04-01'
GROUP BY employee_id;
```
For before/after comparison, drop `idx_attendance_date_employee`, run EXPLAIN, recreate the index and run EXPLAIN again. A small sample may still cause MySQL to choose a table scan; load more attendance rows and record actual EXPLAIN output. Do not claim an unmeasured speedup.

## Phase 4: RBAC, transactions and tests
`hr_admin_role` has CRUD and EXECUTE privileges; `employee_read_role` has SELECT-only privileges. Application routes require HR role for employee directory, reports and payroll generation. Employee queries filter on the logged-in employee ID. Payroll generation commits on success and rolls back on exception.

| Test | Expected result | Enforcement |
|---|---|---|
| Valid employee insert | Pass | FK/NOT NULL |
| Duplicate email | Reject | UNIQUE |
| Duplicate attendance same date | Reject | UNIQUE(employee_id, attendance_date) |
| Negative salary | Reject | CHECK + trigger |
| Negative late minutes | Reject | CHECK |
| Leave end before start | Reject | CHECK + trigger |
| Overlapping approved leave | Reject | Trigger |
| Generate payroll | Commit | Stored procedure |
| Payroll failure | Rollback | Flask transaction handler |
| Employee opens own records | Own rows only | employee_id filter |
| Employee opens HR reports | Denied | role decorator |
| Re-run payroll month | No duplicate | UNIQUE + upsert |

Run these negative tests individually in Workbench; an error is the expected successful validation:
```sql
INSERT INTO attendance(employee_id,attendance_date,status) VALUES(1,'2026-01-05','PRESENT');
INSERT INTO salary(employee_id,effective_from,basic_salary,hra,allowances,deductions) VALUES(1,'2026-04-01',-1,0,0,0);
INSERT INTO leave_request(employee_id,start_date,end_date,leave_type,approval_status) VALUES(2,'2026-02-11','2026-02-12','CASUAL','APPROVED');
```

## Phase 5: Integration and scaling
The Flask UI connects to the same MySQL schema and stored procedure. HR can view employees, generate reports and process payroll; employees can view only their own attendance and salary. Capture screenshots of login, HR reports, employee directory, employee attendance, salary slip and payroll generation.

For a larger firm, add monthly partitioning/archive for attendance, pagination, connection pooling, audit logs, scheduled payroll, reporting replicas, backups, HTTPS, CSRF protection, MFA and a proper identity provider.
