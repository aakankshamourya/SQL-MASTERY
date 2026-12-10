select distinct first_name
from employees;
select first_name as f
from employees;
select first_name
from employees
limit 3;
select first_name
from employees
offset 10;
select first_name
from employees
fetch first 17 rows only;
SELECT *
FROM employees
ORDER BY salary DESC NULLS LAST;
-- Employee count by department
SELECT department_id, COUNT(*)
FROM employees
GROUP BY department_id;

-- Average salary by department
SELECT department_id, AVG(salary)
FROM employees
GROUP BY department_id;
select * from employees;
-- Highest salary by department
SELECT department_id, MAX(salary)
FROM employees
GROUP BY department_id;
SELECT department_id,job_title, MAX(salary)
FROM employees
GROUP BY department_id,job_title;
SELECT job_title, MAX(salary)
FROM employees
where status='ACTIVE'
GROUP BY job_title ;
SELECT
    job_title,
    MAX(salary) AS max_salary
FROM employees
GROUP BY job_title;
SELECT
    job_title,
    MAX(salary) AS max_salary
FROM employees
GROUP BY job_title
HAVING MAX(salary) > 10000;
SELECT
    department_id,
    COUNT(*) AS total_employees
FROM employees
GROUP BY department_id
HAVING COUNT(*) > 5;
SELECT
    job_title,
    AVG(salary) AS avg_salary
FROM employees
GROUP BY job_title
HAVING AVG(salary) > 20000;
SELECT
    job_title,
    MAX(salary) AS max_salary
FROM employees
WHERE status = 'ACTIVE'
GROUP BY job_title
HAVING MAX(salary) > 30000;
SELECT
    department_id,
    SUM(salary) AS total_salary
FROM employees
GROUP BY department_id
HAVING SUM(salary) > 200000;
SELECT
    department_id,
    COUNT(*) AS total_employees,
    AVG(salary) AS avg_salary
FROM employees
GROUP BY department_id
HAVING COUNT(*) >= 3
   AND AVG(salary) > 40000;