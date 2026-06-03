--1.	Select Cities
SELECT *
FROM cities
ORDER BY id;

-- 2. Concatenate
SELECT
	CONCAT_WS(' ', name, state) AS "cities_information",
	area AS area_km2
FROM
	cities;

-- 3.	Remove Duplicate Rows
SELECT
	DISTINCT name,
	area AS area_km2
FROM
	cities
ORDER BY name DESC;

-- 4.	Limit Records
SELECT 
	id,
	CONCAT_WS(' ', first_name, last_name) AS full_name,
	job_title
FROM 
	employees
ORDER BY first_name
LIMIT 50;

-- 5.	Skip Rows
SELECT 
	id AS id,
	first_name || ' ' || middle_name || ' ' || last_name AS full_name,
	hire_date
FROM 
	employees
ORDER BY hire_date
OFFSET 9;

-- 6.	Find the Addresses
SELECT
	id,
	CONCAT_WS(' ', number, street) AS address,
	city_id
FROM 
	addresses
WHERE 
	id >= 20;

-- 7.	Positive Even Number
SELECT
	CONCAT_WS(' ', number, street) AS address,
	city_id
FROM
	addresses
WHERE 
	city_id % 2 = 0
		AND
	city_id >= 0
ORDER BY
	city_id ASC;

-- 8.	Projects within a Date Range
SELECT 
	name,
	start_date,
	end_date
FROM
	projects
WHERE 
	start_date >= '2016-06-01 07:00:00'
		AND
	end_date < '2023-06-04 00:00:00'
ORDER BY 
	start_date ASC;

  
-- 9.	Multiple Conditions
SELECT 
	number,
	street
FROM
	addresses
WHERE 
	id BETWEEN 50 AND 100
		OR
	number < 1000;


-- 10.	Set of Values
SELECT
	"employee_id",
	"project_id"
FROM
	employees_projects  
WHERE
	employee_id IN (200, 250)
		AND
	project_id NOT IN (50, 100);


-- 11.	Compare Character Values
SELECT 
	name,
	start_date
FROM
	projects
WHERE 
	name IN ('Mountain', 'Road', 'Touring')
LIMIT(20);


-- 12.	Salary
SELECT 
	CONCAT_WS(' ', first_name, last_name),
	job_title,
	salary
FROM
	employees
WHERE 
	salary IN (12500, 14000, 23600, 25000)
ORDER BY
	salary DESC;


-- 13.	Missing Value
SELECT 
	id,
	first_name,
	last_name
FROM 
	employees
WHERE
	middle_name IS NULL
LIMIT(3);


-- 14.	INSERT Departments
INSERT INTO departments(department, manager_id)
VALUES
	('Finance', 3),
	('Information Services', 42),
	('Document Control', 90),
	('Quality Assurance', 274),
	('Facilities and Maintenance', 218),
	('Shipping and Receiving', 85),
	('Executive', 109);


-- 15.	New Table
SELECT
	CONCAT_WS(' ', first_name, last_name) AS full_name,
	job_title,
	department_id,
	manager_id
INTO
	company_chart
FROM
	employees;


-- 16.	Update the Project End Date
UPDATE projects
SET end_date = start_date + INTERVAL '5 months'
WHERE end_date IS NULL;


-- 17.	Award Employees with Experience
UPDATE employees
SET 
	salary = salary + 1500,
	job_title = 'Senior' || ' ' || job_title
WHERE 
	hire_date >= 'January 1, 1998' 
		AND 
	hire_date <='January 5, 2000'	


-- 18.	Delete Addresses
DELETE FROM addresses
WHERE city_id in (5, 17, 20, 30);


-- 19.	Create a View
CREATE VIEW
	"view_company_chart" AS
SELECT 
	full_name,
	job_title
FROM 
	company_chart
WHERE 
	manager_id = 184;


-- 20.	Create a View with Multiple Tables
CREATE VIEW
	"view_addresses" AS
SELECT 
	CONCAT_WS(' ', emp.first_name, emp.last_name) AS full_name,
	emp.department_id,
	CONCAT_WS(' ', add.number, add.street) AS address
FROM employees AS "emp"
JOIN addresses AS "add"
ON emp.address_id = add.id
ORDER BY emp.address_id;


-- 21.	ALTER VIEW
ALTER VIEW "view_addresses" RENAME TO "view_employee_addresses_info";


-- 22.	DROP VIEW
DROP VIEW "view_company_chart";
















