import os
from functools import wraps
from flask import Flask, request, redirect, url_for, session, render_template_string, flash
import mysql.connector

app=Flask(__name__)
app.secret_key=os.getenv('FLASK_SECRET','change-this-demo-secret')

def db():
    return mysql.connector.connect(host=os.getenv('DB_HOST','localhost'),
        user=os.getenv('DB_USER','root'),password=os.getenv('DB_PASSWORD',''),
        database=os.getenv('DB_NAME','payroll_attendance'))

def fetch(sql,params=()):
    con=db()
    try:
        cur=con.cursor(dictionary=True); cur.execute(sql,params); return cur.fetchall()
    finally: con.close()

def protected(hr=False):
    def deco(fn):
        @wraps(fn)
        def inner(*a,**kw):
            if not session.get('employee_id'): return redirect('/login')
            if hr and session.get('role')!='HR':
                flash('Access denied: HR/Admin only'); return redirect('/')
            return fn(*a,**kw)
        return inner
    return deco

PAGE='''<!doctype html><html><head><title>Payroll & Attendance</title><style>
body{font-family:Arial;background:#f3f5fa;color:#20283b;margin:0}header{background:#172554;color:white;padding:18px 5%}
main{max-width:1000px;margin:25px auto;background:white;padding:24px;border-radius:12px}
a,button{background:#2563eb;color:white;padding:9px 13px;border:0;border-radius:5px;text-decoration:none;cursor:pointer;margin:3px}
input{padding:9px;margin:6px;border:1px solid #ccd2df;border-radius:5px}table{border-collapse:collapse;width:100%;margin-top:12px}
td,th{padding:9px;border-bottom:1px solid #ddd;text-align:left}th{background:#eef2ff}.msg{color:#b42318}
</style></head><body><header><h2>Payroll & Attendance Management</h2>TechFirm • DBMS Capstone</header><main>
{% if session.get('employee_id') %}<nav><a href="/">Home</a><a href="/attendance">My Attendance</a><a href="/salary">My Salary</a>
{% if session.get('role')=='HR' %}<a href="/employees">Employees</a><a href="/reports">Reports</a><a href="/generate">Generate Payroll</a>{% endif %}
<a href="/logout">Logout</a></nav>{% endif %}
{% for m in get_flashed_messages() %}<p class="msg">{{m}}</p>{% endfor %}{{body|safe}}</main></body></html>'''
def page(body,**kw): return render_template_string(PAGE,body=render_template_string(body,**kw))

@app.route('/login',methods=['GET','POST'])
def login():
    if request.method=='POST':
        email=request.form['email'].strip().lower()
        rows=fetch("SELECT employee_id,full_name,email FROM employee WHERE email=%s AND employment_status='ACTIVE'",(email,))
        if rows:
            e=rows[0]; session['employee_id']=e['employee_id']; session['name']=e['full_name']
            session['role']='HR' if email=='employee1@techfirm.com' else 'EMPLOYEE'
            return redirect('/')
        flash('Email not found.')
    return page('''<h2>Sign in</h2><p>Demo HR: employee1@techfirm.com | Employee: diya@techfirm.com</p>
    <form method="post"><input name="email" type="email" placeholder="Email" required><button>Continue</button></form>
    <small>Classroom demonstration login only; add password authentication before deployment.</small>''')

@app.route('/')
@protected()
def home(): return page('<h2>Welcome, {{n}}</h2><p>Signed in role: <b>{{r}}</b></p><p>Use the navigation to view records. HR has additional management and reporting access.</p>',n=session['name'],r=session['role'])

@app.route('/logout')
def logout(): session.clear(); return redirect('/login')

@app.route('/attendance')
@protected()
def attendance():
    rows=fetch('SELECT attendance_date,check_in,check_out,status,late_minutes FROM attendance WHERE employee_id=%s ORDER BY attendance_date DESC',(session['employee_id'],))
    return page('''<h2>My Attendance</h2><table><tr><th>Date</th><th>In</th><th>Out</th><th>Status</th><th>Late minutes</th></tr>
    {% for x in rows %}<tr><td>{{x.attendance_date}}</td><td>{{x.check_in}}</td><td>{{x.check_out}}</td><td>{{x.status}}</td><td>{{x.late_minutes}}</td></tr>{% endfor %}</table>''',rows=rows)

@app.route('/salary')
@protected()
def salary():
    rows=fetch('SELECT salary_month,gross_salary,tax_amount,other_deductions,net_salary,payment_status FROM payroll WHERE employee_id=%s ORDER BY salary_month DESC',(session['employee_id'],))
    return page('''<h2>My Salary Slips</h2><table><tr><th>Month</th><th>Gross</th><th>Tax</th><th>Deductions</th><th>Net</th><th>Status</th></tr>
    {% for x in rows %}<tr><td>{{x.salary_month}}</td><td>{{x.gross_salary}}</td><td>{{x.tax_amount}}</td><td>{{x.other_deductions}}</td><td>{{x.net_salary}}</td><td>{{x.payment_status}}</td></tr>{% endfor %}</table>''',rows=rows)

@app.route('/employees')
@protected(hr=True)
def employees():
    rows=fetch('SELECT e.employee_id,e.full_name,e.email,e.job_title,d.department_name FROM employee e JOIN department d USING(department_id) ORDER BY e.employee_id')
    return page('''<h2>Employee Directory</h2><table><tr><th>ID</th><th>Name</th><th>Email</th><th>Job title</th><th>Department</th></tr>
    {% for x in rows %}<tr><td>{{x.employee_id}}</td><td>{{x.full_name}}</td><td>{{x.email}}</td><td>{{x.job_title}}</td><td>{{x.department_name}}</td></tr>{% endfor %}</table>''',rows=rows)

@app.route('/reports')
@protected(hr=True)
def reports():
    month=request.args.get('month','2026-03'); start=month+'-01'
    summary=fetch('''SELECT employee_id,COUNT(*) present_days,SUM(late_minutes>0) late_days,SUM(late_minutes) late_minutes
      FROM attendance WHERE attendance_date>=%s AND attendance_date<DATE_ADD(%s,INTERVAL 1 MONTH) GROUP BY employee_id''',(start,start))
    slips=fetch('''SELECT p.employee_id,e.full_name,p.salary_month,p.gross_salary,p.tax_amount,p.net_salary
      FROM payroll p JOIN employee e USING(employee_id) WHERE p.salary_month=%s ORDER BY e.full_name''',(start,))
    late=fetch('''SELECT e.full_name,a.attendance_date,a.check_in,a.late_minutes FROM attendance a JOIN employee e USING(employee_id)
      WHERE a.late_minutes>0 AND a.attendance_date>=%s AND a.attendance_date<DATE_ADD(%s,INTERVAL 1 MONTH) ORDER BY a.attendance_date''',(start,start))
    return page('''<h2>HR Reports</h2><form><input type="month" name="month" value="{{m}}"><button>Run reports</button></form>
    <h3>Monthly attendance summary</h3><table><tr><th>Employee</th><th>Present records</th><th>Late days</th><th>Late minutes</th></tr>
    {% for x in s %}<tr><td>{{x.employee_id}}</td><td>{{x.present_days}}</td><td>{{x.late_days}}</td><td>{{x.late_minutes}}</td></tr>{% endfor %}</table>
    <h3>Salary slips</h3><table><tr><th>ID</th><th>Name</th><th>Month</th><th>Gross</th><th>Tax</th><th>Net</th></tr>
    {% for x in p %}<tr><td>{{x.employee_id}}</td><td>{{x.full_name}}</td><td>{{x.salary_month}}</td><td>{{x.gross_salary}}</td><td>{{x.tax_amount}}</td><td>{{x.net_salary}}</td></tr>{% endfor %}</table>
    <h3>Late marks</h3><table><tr><th>Name</th><th>Date</th><th>Check in</th><th>Minutes</th></tr>
    {% for x in l %}<tr><td>{{x.full_name}}</td><td>{{x.attendance_date}}</td><td>{{x.check_in}}</td><td>{{x.late_minutes}}</td></tr>{% endfor %}</table>''',m=month,s=summary,p=slips,l=late)

@app.route('/generate',methods=['GET','POST'])
@protected(hr=True)
def generate():
    if request.method=='POST':
        con=db()
        try:
            con.start_transaction(); cur=con.cursor()
            cur.callproc('sp_generate_payroll',(request.form['month']+'-01',))
            con.commit(); flash('Payroll generated successfully (COMMIT).')
        except Exception as e:
            con.rollback(); flash('Payroll failed; transaction rolled back: '+str(e))
        finally: con.close()
        return redirect('/generate')
    return page('''<h2>Generate Payroll</h2><form method="post"><input name="month" type="month" required><button>Generate</button></form>''')

if __name__=='__main__': app.run(debug=True)
