SELECT
    CASE
        WHEN salary < 30000 THEN 'Low'
        WHEN salary BETWEEN 30000 AND 50000 THEN 'Medium'
        ELSE 'High'
    END AS salary_category,
    COUNT(*) AS total_employees
FROM employees
GROUP BY
    CASE
        WHEN salary < 30000 THEN 'Low'
        WHEN salary BETWEEN 30000 AND 50000 THEN 'Medium'
        ELSE 'High'
    END;
SELECT
    salary * 12 AS annual_salary,
    COUNT(*) AS total_employees
FROM employees
GROUP BY salary * 12;
SELECT
    base_salary + COALESCE(bonus, 0) - COALESCE(deductions, 0)
        AS actual_savings,
    COUNT(*) AS employee_count
FROM payroll
GROUP BY
    base_salary + COALESCE(bonus, 0) - COALESCE(deductions, 0);
SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;
SELECT
    LEFT(first_name, 1) AS first_letter,
    COUNT(*) AS total_employees
FROM employees
GROUP BY LEFT(first_name, 1)
ORDER BY first_letter;
SELECT
    department_id,
    CASE
        WHEN salary < 30000 THEN 'Low'
        WHEN salary < 60000 THEN 'Medium'
        ELSE 'High'
    END AS salary_category,
    COUNT(*) AS total_employees
FROM employees
GROUP BY
    department_id,
    CASE
        WHEN salary < 30000 THEN 'Low'
        WHEN salary < 60000 THEN 'Medium'
        ELSE 'High'
    END;
SELECT salary * 12 AS annual_salary
FROM employees
GROUP BY salary * 12;
SELECT salary * 12 AS annual_salary, COUNT(*)
FROM employees
GROUP BY 1;