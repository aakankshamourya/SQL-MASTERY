select * from products;
select * from attendance;
select * from payroll;
select base_salary-deductions as "Actual saving" from payroll;
select name,location from products;
select * from payroll where base_salary>10000 order by net_salary;
select * from leaves
order by approved_by desc;
select * from leaves where start_date>='2025-09-15' and leave_type='Sick Leave';
select * from leaves where start_date>'2025-09-19' and start_date<'2025-09-27';
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'leaves';
select * from leaves 
where leave_type like 'Si%';
SELECT leave_type
FROM leaves
LIMIT 10;
select * from payroll;
select salary_month,base_salary,
        case when base_salary>40000 then 'greater then 40k'
		     when base_salary>40500 then 'greater then 40500'
		    else 'More'
		end as "Amount category"
from payroll;
select * from employees;
select * from attendance;
select a.attendance_id,a.employee_id
from attendance a
join attendance on a.attendance_id=a.employee_id;
select s.check_in,s.date
from attendance s;
select a.attendance_id,e.employee_id
from attendance a
inner join employees e on a.employee_id=e.employee_id;
select a.attendance_id,e.employee_id
from attendance a
left join employees e on a.employee_id=e.employee_id;
select a.attendance_id,e.employee_id
from attendance a
right join employees e on a.employee_id=e.employee_id;
select a.attendance_id,e.employee_id
from attendance a
Full outer join employees e on a.employee_id=e.employee_id;
select * from payroll;
select sum(approved_by) from leaves group by status;