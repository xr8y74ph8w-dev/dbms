# Payroll & Attendance Management System — Project Report

**Submitted by:** Prabhat Tewatia  
**Roll Number:** 2501730207

## Introduction
This project is a connected database application for managing employee details, attendance, leave, salary structures and monthly payroll for a mid-sized IT firm.

## Objectives
- Maintain employee and department records.
- Record daily attendance and leave requests.
- Calculate salary, tax and net pay.
- Generate monthly attendance, salary and late-mark reports.
- Apply role-based access and transaction safety.

## Phase 1 — Data Modeling
The design uses Department, Employee, Attendance, Leave_Request, Salary and Payroll entities. Department-to-Employee and Employee-to-Attendance/Leave/Salary/Payroll are one-to-many relationships. The schema is normalized to 3NF by separating department, employee, attendance, leave, salary history and payroll data. PK, FK, UNIQUE and CHECK constraints protect data integrity.

## Phase 2 — Procedural Implementation
MySQL DDL creates the schema. Triggers validate leave periods and overlapping approved leave. Functions calculate tax and net salary. A stored procedure generates monthly payroll using the latest effective salary. Sample data includes 12 employees and attendance records across three months.

## Phase 3 — Reports and Optimization
Reports include monthly attendance summary, employee salary slips and late marks. Indexes support date-based attendance, employee attendance history, leave lookup and monthly payroll. The SQL report includes an EXPLAIN comparison procedure; actual query-plan results must be captured from the local MySQL instance.

## Phase 4 — Security and Testing
Database roles separate HR/Admin privileges from employee read-only privileges. The Flask interface limits employees to their own attendance and salary records and protects HR-only pages. Payroll processing uses COMMIT on success and ROLLBACK on failure. Test cases cover duplicates, negative salary, invalid and overlapping leave, payroll generation and unauthorized access.

## Phase 5 — Integration
A Flask web interface connects to the same MySQL database and stored procedure. HR can view employees, generate reports and process payroll. Employees can view their own records.

## Conclusion
The project integrates DBMS design, SQL, triggers, functions, procedures, reports, indexing, access control and transactions into one payroll and attendance application.
