-- 1. Database Design

CREATE TABLE addresses (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(100) NOT NULL
);

CREATE TABLE categories (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(10) NOT NULL
);

CREATE TABLE clients (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	full_name VARCHAR(50) NOT NULL,
	phone_number VARCHAR(20) NOT NULL
);

-----------

CREATE TABLE drivers (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	first_name VARCHAR(30) NOT NULL,
	last_name VARCHAR(30) NOT NULL,
	age INT NOT NULL CHECK (age > 0),
	rating NUMERIC(2) DEFAULT 5.5
);

-----------

CREATE TABLE cars (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	make VARCHAR(20) NOT NULL,
	model VARCHAR(20),
	year INT NOT NULL DEFAULT 1 CHECK (year > 0),
	mileage INT DEFAULT 1 CHECK (mileage > 0),
	condition CHAR(1) NOT NULL,
	category_id INT REFERENCES categories(id) 
		ON DELETE CASCADE
		ON UPDATE CASCADE
		NOT NULL
);

CREATE TABLE courses (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	
	from_address_id INT REFERENCES addresses(id)
		ON DELETE CASCADE 
		ON UPDATE CASCADE 
		NOT NULL,
		
	start TIMESTAMP NOT NULL,
	
	bill DECIMAL(10,2) DEFAULT 10 CHECK (bill > 0),
	
	car_id INT REFERENCES cars(id) 
		ON DELETE CASCADE 
		ON UPDATE CASCADE 
		NOT NULL,
		
	client_id INT REFERENCES clients(id) 
		ON DELETE CASCADE 
		ON UPDATE CASCADE 
		NOT NULL
);

CREATE TABLE cars_drivers (
	car_id INT REFERENCES cars(id)
		ON DELETE CASCADE 
		ON UPDATE CASCADE 
		NOT NULL,

	driver_id INT REFERENCES drivers(id)
		ON DELETE CASCADE 
		ON UPDATE CASCADE 
		NOT NULL
);


-- 2. Insert
INSERT INTO clients (full_name, phone_number)
SELECT 
    CONCAT_WS(' ', first_name, last_name),
    CONCAT('(088) 9999', (id * 2))
FROM drivers
WHERE id BETWEEN 10 AND 20;


-- 3.	Update
UPDATE cars
SET condition = 'C'
WHERE 
	(mileage >= 800000 OR mileage IS NULL)
		AND
	year <= 2010
		AND
	make != 'Mercedes-Benz'
;


-- 4.	Delete
DELETE FROM clients
WHERE 
	LENGTH(full_name) > 3
		AND 
	id IN (SELECT cl.id 
		FROM clients AS cl
		LEFT JOIN courses AS co
		ON cl.id = co.client_id
		WHERE co.id IS NULL)
;


-- 5.	Cars
select 
	make,
	model,
	condition
from 
	cars
order by id;


-- 6.	Drivers and Cars
SELECT
	d.first_name,
	d.last_name,
	c.make,
	c.model,
	c.mileage
FROM drivers AS d
JOIN cars_drivers AS cd
ON d.id = cd.driver_id
JOIN cars AS c
ON cd.car_id = c.id
WHERE c.mileage IS NOT NULL
ORDER BY
	c.mileage DESC,
	d.first_name ASC
;


-- 7.	Number of Courses for Each Car
SELECT 
	ca.id AS car_id,
	ca.make,
	ca.mileage,
	COUNT(co.id) AS count_of_courses,
	ROUND(AVG(bill), 2) AS average_bill
FROM cars AS ca
LEFT JOIN courses AS co
ON ca.id = co.car_id
GROUP BY ca.id
HAVING COUNT(co.id) != 2
ORDER BY 
	count_of_courses DESC,
	ca.id ASC
;


-- 8.	Regular Clients
SELECT 
	cl.full_name,
	COUNT(co.car_id) AS count_of_cars,
	SUM(co.bill) AS total_sum
FROM clients AS cl
JOIN courses AS co
ON cl.id = co.client_id
WHERE cl.full_name LIKE ('_a%')
GROUP BY cl.full_name
HAVING COUNT(co.car_id) > 1
ORDER BY cl.full_name
;


-- 9.	Full Information of Courses
SELECT 
	a.name,
	CASE
		WHEN EXTRACT(HOUR FROM co.start) BETWEEN 6 AND 20 THEN 'Day'
		ELSE 'Night'
	END AS day_time,
	co.bill,
	cl.full_name,
	ca.make,
	ca.model,
	cat.name
FROM addresses AS a
JOIN courses AS co 
	ON a.id = co.from_address_id
JOIN clients AS cl
	ON co.client_id = cl.id
JOIN cars AS ca
	ON co.car_id = ca.id
JOIN categories AS cat
	ON ca.category_id = cat.id
ORDER BY co.id
;


-- 10.	Find all Courses by Client’s Phone Number
CREATE OR REPLACE FUNCTION fn_courses_by_client(phone_num VARCHAR(20)) 
RETURNS INT 
AS
$$
	DECLARE
	    num_of_courses INT;
	
	BEGIN
		SELECT 
			COUNT(*)
		INTO num_of_courses -- assigns the result to the variable that we return
		FROM clients
		JOIN courses
			ON clients.id = courses.client_id
		WHERE clients.phone_number = phone_num;
		
	    RETURN num_of_courses;
	END;
$$
LANGUAGE plpgsql
;
-------
SELECT fn_courses_by_client('(803) 6386812')
SELECT fn_courses_by_client('(831) 1391236')
SELECT fn_courses_by_client('(704) 2502909')
-------


-- 11.	Full Info for Address
CREATE TABLE search_results (
    id SERIAL PRIMARY KEY,
    address_name VARCHAR(50),
    full_name VARCHAR(100),
    level_of_bill VARCHAR(20),
    make VARCHAR(30),
    condition CHAR(1),
    category_name VARCHAR(50)
);


CREATE OR REPLACE PROCEDURE sp_courses_by_address(address_name VARCHAR(100))
AS
$$
	BEGIN
		TRUNCATE search_results;

		INSERT INTO search_results (
			address_name,
			full_name,
			level_of_bill,
			make,
			condition,
			category_name
		)
		SELECT
			a.name AS address_name,
			cl.full_name,
			CASE
				WHEN bill <= 20 THEN 'Low'
				WHEN bill <= 30 THEN 'Medium'
				ELSE 'High'
			END AS level_of_bill,
			ca.make,
			ca.condition,
			cat.name AS category_name
		FROM addresses AS a
		JOIN courses AS co 
			ON a.id = co.from_address_id
		JOIN clients AS cl
			ON co.client_id = cl.id
		JOIN cars AS ca
			ON co.car_id = ca.id
		JOIN categories AS cat
			ON ca.category_id = cat.id
		WHERE a.name = address_name
		ORDER BY ca.make, cl.full_name;
	END;
$$
LANGUAGE plpgsql
;
---
CALL sp_courses_by_address('700 Monterey Avenue');

SELECT * FROM search_results;







