# Payroll & Attendance Management System
### DBMS Capstone Project

**Submitted by:** Prabhat Tewatia  
**Roll Number:** 2501730207  
**Project Theme:** Payroll and Attendance Management System  
**Technology Used:** MySQL 8.0, Python, Flask, HTML/CSS

## 1. About the Project
I created this project to manage employee attendance, leave requests, salary details and monthly payroll in one connected database application. The project brings together the DBMS concepts covered in the four laboratory exercises: database design, SQL and procedural programming, query/report development, and security and transactions.

## 2. Project Objectives
- To store employee and department information in a structured database.
- To record daily attendance and employee leave requests.
- To maintain salary details and generate monthly payroll.
- To calculate gross salary, tax and net salary.
- To generate attendance summaries, salary slips and late-mark reports.
- To restrict employees to viewing their own records while HR can access management reports.

## 3. Technologies Used
- **MySQL 8.0:** Database, constraints, indexes, triggers, functions and stored procedure.
- **Python:** Application logic.
- **Flask:** Web application and role-based pages.
- **HTML/CSS:** Basic user interface.

## 4. Project Structure
```text
Payroll_Attendance_Capstone/
├── app.py
├── requirements.txt
├── database/
│   ├── schema.sql
│   └── sample_data.sql
└── docs/
    ├── ER_DIAGRAM.md
    └── REPORT.md
```

## 5. How to Run the Project
1. Install MySQL Server 8.0 and start the MySQL service.
2. Open MySQL Workbench and execute `database/schema.sql`.
3. Execute `database/sample_data.sql` to insert the sample records.
4. Open a terminal in the project folder.
5. Create and activate a Python virtual environment:
   ```bash
   py -m venv venv
   venv\Scripts\activate
   ```
6. Install the required packages:
   ```bash
   pip install -r requirements.txt
   ```
7. Set the database connection variables. Replace the password with the password configured on your computer:
   ```bat
   set DB_HOST=localhost
   set DB_USER=root
   set DB_PASSWORD=YOUR_MYSQL_PASSWORD
   set DB_NAME=payroll_attendance
   ```
8. Start the application:
   ```bash
   python app.py
   ```
9. Open `http://127.0.0.1:5000` in a browser.

## 6. Demonstration Accounts
- HR demonstration account: `employee1@techfirm.com`
- Employee demonstration account: `diya@techfirm.com`

The current login is a classroom demonstration based on email identity. It is not production-grade authentication and must be replaced with password-based authentication before real deployment.

## 7. Main Features
- Employee and department records.
- Daily attendance records with duplicate-date protection.
- Leave date validation and overlapping approved-leave validation.
- Salary structure and monthly payroll generation.
- Tax and net salary calculation functions.
- Monthly attendance, salary slip and late-mark reports.
- Database roles and application-level HR/employee access checks.
- Transaction handling for payroll generation.

## 8. Conclusion
Through this project, I applied database design, normalization, SQL constraints, stored routines, triggers, indexing, transactions and access control in a single application. The system provides a basic foundation for managing payroll and attendance in an IT company. It can be extended with secure authentication, audit logs, automated payroll scheduling and additional reporting features.

---
**Submitted by:** Prabhat Tewatia  
**Roll Number:** 2501730207
