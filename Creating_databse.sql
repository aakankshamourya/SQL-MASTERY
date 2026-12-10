Create schema if not exists  sql_practice;
set search_path to sql_practice;
-- 1. Departments
CREATE TABLE IF NOT EXISTS departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE,
    location VARCHAR(80),
    annual_budget NUMERIC(14,2) CHECK (annual_budget >= 0)
);
-- 2. Employees (manager_id references another employee)
CREATE TABLE IF NOT EXISTS employees (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    gender VARCHAR(20),
    hire_date DATE NOT NULL,
    job_title VARCHAR(80) NOT NULL,
    department_id INT REFERENCES departments(department_id),
    manager_id INT REFERENCES employees(employee_id),
    employment_status VARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (employment_status IN ('Active', 'On Leave', 'Resigned')),
    city VARCHAR(60),
    CHECK (gender IN ('Female', 'Male', 'Non-binary', 'Prefer not to say') OR gender IS NULL)
);
-- 3. Payroll: one employee can have multiple monthly payroll records
CREATE TABLE IF NOT EXISTS payroll (
    payroll_id INT PRIMARY KEY,
    employee_id INT NOT NULL REFERENCES employees(employee_id),
    salary_month DATE NOT NULL,
    base_salary NUMERIC(12,2) NOT NULL CHECK (base_salary >= 0),
    bonus NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (bonus >= 0),
    deductions NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (deductions >= 0),
    payment_date DATE,
    UNIQUE (employee_id, salary_month)
);
-- 4. Attendance
CREATE TABLE IF NOT EXISTS attendance (
    attendance_id INT PRIMARY KEY,
    employee_id INT NOT NULL REFERENCES employees(employee_id),
    attendance_date DATE NOT NULL,
    check_in TIME,
    check_out TIME,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Present', 'Absent', 'Work From Home', 'Half Day', 'Holiday')),
    UNIQUE (employee_id, attendance_date),
    CHECK (check_out IS NULL OR check_in IS NULL OR check_out >= check_in)
);
-- 5. Leaves
CREATE TABLE IF NOT EXISTS leaves (
    leave_id INT PRIMARY KEY,
    employee_id INT NOT NULL REFERENCES employees(employee_id),
    leave_type VARCHAR(30) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Pending', 'Approved', 'Rejected')),
    reason TEXT,
    CHECK (end_date >= start_date)
);
-- 6. Projects
CREATE TABLE IF NOT EXISTS projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    client_name VARCHAR(100),
    start_date DATE,
    end_date DATE,
    project_budget NUMERIC(14,2) CHECK (project_budget >= 0),
    project_status VARCHAR(20) CHECK (project_status IN ('Planned', 'Active', 'Completed', 'On Hold'))
);
-- 7. Many-to-many mapping between employees and projects
CREATE TABLE IF NOT EXISTS employee_projects (
    employee_id INT REFERENCES employees(employee_id),
    project_id INT REFERENCES projects(project_id),
    assigned_date DATE NOT NULL,
    hours_allocated NUMERIC(6,2) CHECK (hours_allocated >= 0),
    project_role VARCHAR(60),
    PRIMARY KEY (employee_id, project_id)
);

-- 8. Customers
CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE,
    city VARCHAR(60),
    signup_date DATE NOT NULL,
    customer_type VARCHAR(20) CHECK (customer_type IN ('Retail', 'Business', 'Enterprise'))
);
-- 9. Products
CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(60),
    unit_price NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    discontinued BOOLEAN NOT NULL DEFAULT FALSE
);

-- 10. Orders
CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE NOT NULL,
    shipped_date DATE,
    order_status VARCHAR(20) NOT NULL CHECK (order_status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),
    sales_rep_id INT REFERENCES employees(employee_id),
    shipping_city VARCHAR(60),
    CHECK (shipped_date IS NULL OR shipped_date >= order_date)
);
-- 11. Order line items
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(order_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    discount_percent NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (discount_percent BETWEEN 0 AND 100)
);

-- Seed data: departments
INSERT INTO departments VALUES
(10, 'Engineering', 'Hyderabad', 2500000),
(20, 'Human Resources', 'Bengaluru', 800000),
(30, 'Finance', 'Mumbai', 1200000),
(40, 'Sales', 'Hyderabad', 1800000),
(50, 'Marketing', 'Pune', 1000000),
(60, 'Customer Support', 'Chennai', 900000)
ON CONFLICT DO NOTHING;
-- Seed data: employees
INSERT INTO employees
(employee_id, first_name, last_name, email, gender, hire_date, job_title, department_id, manager_id, employment_status, city)
VALUES
(101, 'Aarav', 'Sharma', 'aarav.sharma@example.com', 'Male', '2021-02-15', 'Engineering Manager', 10, NULL, 'Active', 'Hyderabad'),
(102, 'Diya', 'Verma', 'diya.verma@example.com', 'Female', '2022-06-10', 'Senior Python Developer', 10, 101, 'Active', 'Hyderabad'),
(103, 'Kabir', 'Singh', 'kabir.singh@example.com', 'Male', '2023-01-05', 'Data Engineer', 10, 101, 'Active', 'Bengaluru'),
(104, 'Meera', 'Iyer', 'meera.iyer@example.com', 'Female', '2024-03-18', 'Junior Developer', 10, 102, 'Active', 'Hyderabad'),
(105, 'Ishaan', 'Gupta', 'ishaan.gupta@example.com', 'Male', '2020-11-23', 'HR Manager', 20, NULL, 'Active', 'Bengaluru'),
(106, 'Ananya', 'Rao', 'ananya.rao@example.com', 'Female', '2022-08-01', 'HR Executive', 20, 105, 'Active', 'Bengaluru'),
(107, 'Rohan', 'Mehta', 'rohan.mehta@example.com', 'Male', '2021-07-12', 'Finance Manager', 30, NULL, 'Active', 'Mumbai'),
(108, 'Sara', 'Khan', 'sara.khan@example.com', 'Female', '2023-09-25', 'Accountant', 30, 107, 'On Leave', 'Mumbai'),
(109, 'Vikram', 'Patel', 'vikram.patel@example.com', 'Male', '2019-04-08', 'Sales Manager', 40, NULL, 'Active', 'Hyderabad'),
(110, 'Nisha', 'Reddy', 'nisha.reddy@example.com', 'Female', '2022-12-14', 'Sales Executive', 40, 109, 'Active', 'Hyderabad'),
(111, 'Arjun', 'Das', 'arjun.das@example.com', 'Male', '2024-01-22', 'Sales Executive', 40, 109, 'Resigned', 'Pune'),
(112, 'Tara', 'Joshi', 'tara.joshi@example.com', 'Female', '2021-05-17', 'Marketing Manager', 50, NULL, 'Active', 'Pune'),
(113, 'Dev', 'Malhotra', 'dev.malhotra@example.com', 'Male', '2023-11-06', 'Content Specialist', 50, 112, 'Active', 'Pune'),
(114, 'Ira', 'Nair', 'ira.nair@example.com', 'Female', '2022-02-28', 'Support Lead', 60, NULL, 'Active', 'Chennai'),
(115, 'Neil', 'Thomas', 'neil.thomas@example.com', 'Male', '2024-07-01', 'Support Associate', 60, 114, 'Active', 'Chennai'),
(116, 'Zoya', 'Ali', 'zoya.ali@example.com', 'Female', '2025-01-13', 'Data Analyst', 10, 103, 'Active', 'Hyderabad'),
(117, 'Kunal', 'Bose', 'kunal.bose@example.com', 'Male', '2025-04-21', 'Intern', 10, 104, 'Active', 'Kolkata'),
(118, 'Pia', 'Fernandes', 'pia.fernandes@example.com', 'Female', '2023-06-19', 'Recruiter', 20, 105, 'Active', 'Goa')
ON CONFLICT DO NOTHING;
-- Payroll records across several months
INSERT INTO payroll VALUES
(1,101,'2026-01-01',90000,10000,8000,'2026-01-31'),
(2,102,'2026-01-01',65000,5000,4500,'2026-01-31'),
(3,103,'2026-01-01',58000,3000,4000,'2026-01-31'),
(4,104,'2026-01-01',38000,1500,2500,'2026-01-31'),
(5,105,'2026-01-01',80000,8000,7000,'2026-01-31'),
(6,106,'2026-01-01',42000,2000,3000,'2026-01-31'),
(7,107,'2026-01-01',85000,7000,7500,'2026-01-31'),
(8,108,'2026-01-01',48000,2500,3500,'2026-01-31'),
(9,109,'2026-01-01',88000,9000,8000,'2026-01-31'),
(10,110,'2026-01-01',45000,4000,3200,'2026-01-31'),
(11,112,'2026-01-01',72000,6000,6000,'2026-01-31'),
(12,114,'2026-01-01',52000,2500,4000,'2026-01-31'),
(13,101,'2026-02-01',90000,12000,8000,'2026-02-28'),
(14,102,'2026-02-01',65000,0,4500,'2026-02-28'),
(15,103,'2026-02-01',58000,4000,4000,'2026-02-28'),
(16,104,'2026-02-01',38000,0,2500,'2026-02-28'),
(17,105,'2026-02-01',80000,5000,7000,'2026-02-28'),
(18,106,'2026-02-01',42000,3500,3000,'2026-02-28'),
(19,107,'2026-02-01',85000,9000,7500,'2026-02-28'),
(20,109,'2026-02-01',88000,7000,8000,'2026-02-28'),
(21,110,'2026-02-01',45000,2500,3200,'2026-02-28'),
(22,113,'2026-02-01',46000,1500,3000,'2026-02-28'),
(23,115,'2026-02-01',32000,1000,2000,'2026-02-28'),
(24,116,'2026-02-01',55000,3000,4000,'2026-02-28')
ON CONFLICT DO NOTHING;
-- Attendance records
INSERT INTO attendance VALUES
(1,101,'2026-02-02','09:00','18:00','Present'),
(2,102,'2026-02-02','09:15','18:10','Present'),
(3,103,'2026-02-02','09:30','18:00','Work From Home'),
(4,104,'2026-02-02',NULL,NULL,'Absent'),
(5,105,'2026-02-02','08:55','17:45','Present'),
(6,106,'2026-02-02','09:10','18:05','Present'),
(7,107,'2026-02-02','09:00','18:00','Present'),
(8,108,'2026-02-02',NULL,NULL,'Absent'),
(9,109,'2026-02-02','09:05','18:20','Present'),
(10,110,'2026-02-02','09:20','18:00','Half Day'),
(11,112,'2026-02-02','09:00','18:00','Present'),
(12,114,'2026-02-02','09:00','18:00','Work From Home'),
(13,101,'2026-02-03','09:02','18:00','Present'),
(14,102,'2026-02-03',NULL,NULL,'Holiday'),
(15,103,'2026-02-03','09:25','18:15','Present'),
(16,104,'2026-02-03','09:40','18:00','Present'),
(17,106,'2026-02-03',NULL,NULL,'Absent'),
(18,110,'2026-02-03','09:10','18:10','Present'),
(19,113,'2026-02-03','09:00','18:00','Present'),
(20,115,'2026-02-03','09:30','17:30','Present')
ON CONFLICT DO NOTHING;
-- Leave records
INSERT INTO leaves VALUES
(1,102,'Sick Leave','2026-01-12','2026-01-13','Approved','Fever'),
(2,104,'Casual Leave','2026-02-10','2026-02-10','Pending','Personal work'),
(3,108,'Medical Leave','2026-02-01','2026-02-07','Approved','Medical recovery'),
(4,110,'Casual Leave','2026-01-20','2026-01-21','Rejected','Insufficient balance'),
(5,103,'Earned Leave','2026-03-02','2026-03-04','Pending','Family event'),
(6,115,'Sick Leave','2026-02-15','2026-02-16','Approved','Flu'),
(7,106,'Casual Leave','2026-03-10','2026-03-10','Approved','Appointment'),
(8,111,'Earned Leave','2026-01-05','2026-01-09','Approved','Travel')
ON CONFLICT DO NOTHING;




-- Customers
INSERT INTO customers VALUES
(301,'BlueSky Hospitals','contact@bluesky.example','Hyderabad','2024-01-10','Enterprise'),
(302,'GreenLeaf Stores','hello@greenleaf.example','Bengaluru','2024-03-15','Business'),
(303,'Aditi Kapoor','aditi@example.com','Mumbai','2024-05-20','Retail'),
(304,'Metro Traders','sales@metro.example','Chennai','2024-07-01','Business'),
(305,'Rahul Jain','rahul.jain@example.com','Pune','2025-01-12','Retail'),
(306,'Sunrise Clinics','admin@sunrise.example','Hyderabad','2025-02-18','Enterprise'),
(307,'Neha Shah','neha.shah@example.com','Delhi','2025-04-22','Retail'),
(308,'Orchid Technologies','procurement@orchid.example','Kolkata','2025-06-30','Business'),
(309,'NoOrder Customer','noorder@example.com','Jaipur','2025-08-11','Retail')
ON CONFLICT DO NOTHING;

-- Products
INSERT INTO products VALUES
(401,'Laptop','Electronics',65000,25,FALSE),
(402,'Wireless Mouse','Electronics',800,150,FALSE),
(403,'Mechanical Keyboard','Electronics',3500,60,FALSE),
(404,'Office Chair','Furniture',8500,35,FALSE),
(405,'Desk','Furniture',12000,20,FALSE),
(406,'Monitor','Electronics',18000,40,FALSE),
(407,'Notebook Pack','Stationery',250,300,FALSE),
(408,'Pen Set','Stationery',150,500,FALSE),
(409,'Old Webcam','Electronics',2200,0,TRUE),
(410,'USB-C Hub','Electronics',2400,75,FALSE)
ON CONFLICT DO NOTHING;

-- Orders: customer 309 intentionally has no orders; several orders have different statuses
INSERT INTO orders VALUES
(501,301,'2026-01-05','2026-01-07','Delivered',110,'Hyderabad'),
(502,302,'2026-01-08','2026-01-10','Delivered',110,'Bengaluru'),
(503,303,'2026-01-15',NULL,'Cancelled',111,'Mumbai'),
(504,304,'2026-01-20','2026-01-23','Shipped',110,'Chennai'),
(505,305,'2026-02-02',NULL,'Pending',109,'Pune'),
(506,306,'2026-02-05','2026-02-08','Delivered',110,'Hyderabad'),
(507,307,'2026-02-12','2026-02-14','Delivered',111,'Delhi'),
(508,308,'2026-02-18',NULL,'Processing',109,'Kolkata'),
(509,301,'2026-03-01','2026-03-03','Delivered',110,'Hyderabad'),
(510,302,'2026-03-04','2026-03-06','Shipped',110,'Bengaluru'),
(511,303,'2026-03-10',NULL,'Pending',111,'Mumbai'),
(512,306,'2026-03-15','2026-03-18','Delivered',109,'Hyderabad'),
(513,304,'2026-03-20',NULL,'Cancelled',110,'Chennai'),
(514,308,'2026-03-25','2026-03-28','Delivered',109,'Kolkata')
ON CONFLICT DO NOTHING;

-- Order items
INSERT INTO order_items VALUES
(1,501,401,2,65000,5),
(2,501,402,5,800,0),
(3,502,403,3,3500,10),
(4,502,404,2,8500,0),
(5,503,406,1,18000,0),
(6,504,407,20,250,0),
(7,504,408,30,150,5),
(8,505,405,1,12000,0),
(9,506,401,1,65000,3),
(10,506,410,4,2400,0),
(11,507,406,2,18000,5),
(12,508,404,4,8500,10),
(13,509,401,1,65000,0),
(14,509,403,2,3500,0),
(15,510,402,10,800,0),
(16,510,410,3,2400,5),
(17,511,405,2,12000,0),
(18,512,406,3,18000,8),
(19,512,407,50,250,0),
(20,513,408,100,150,0),
(21,514,401,1,65000,7),
(22,514,402,8,800,0)
ON CONFLICT DO NOTHING;

-- Helpful indexes for practice and query performance
CREATE INDEX IF NOT EXISTS idx_employees_department ON employees(department_id);
CREATE INDEX IF NOT EXISTS idx_employees_manager ON employees(manager_id);
CREATE INDEX IF NOT EXISTS idx_payroll_employee_month ON payroll(employee_id, salary_month);
CREATE INDEX IF NOT EXISTS idx_attendance_employee_date ON attendance(employee_id, attendance_date);
CREATE INDEX IF NOT EXISTS idx_leaves_employee_dates ON leaves(employee_id, start_date, end_date);
CREATE INDEX IF NOT EXISTS idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX IF NOT EXISTS idx_order_items_order ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product ON order_items(product_id);

-- Verify that the data loaded
SELECT 'departments' AS table_name, COUNT(*) AS row_count FROM departments
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'payroll', COUNT(*) FROM payroll
UNION ALL SELECT 'attendance', COUNT(*) FROM attendance
UNION ALL SELECT 'leaves', COUNT(*) FROM leaves
UNION ALL SELECT 'projects', COUNT(*) FROM projects
UNION ALL SELECT 'employee_projects', COUNT(*) FROM employee_projects
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
ORDER BY table_name;

SELECT e.first_name, e.last_name, d.department_name
from employees e
INNER JOIN departments d ON d.department_id = e.department_id;