-- 1 
/*
•	brands - contains information about the brands.
•	classifications - contains information about the item types (classification).
•	customers - contains information about the customers.
•	items - contains information about the items.
	o	Each item has a brand and a classification.
•	orders - contains information about the orders.
	o	Each order has a customer.
•	reviews - contains information about the reviews.
	o	Each review is related to an item and a customer.
•	orders_items - a many-to-many mapping table between the orders and the items.
*/
CREATE TABLE brands (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(50) UNIQUE NOT NULL 
);

CREATE TABLE classifications (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(30) UNIQUE NOT NULL 
);

CREATE TABLE customers (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	first_name VARCHAR(30) NOT NULL,
	last_name VARCHAR(30) NOT NULL,
	address VARCHAR(150) NOT NULL,
	phone VARCHAR(30) UNIQUE NOT NULL,
	loyalty_card BOOLEAN DEFAULT FALSE NOT NULL
);

CREATE TABLE items (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(50) NOT NULL,
	quantity INT NOT NULL CHECK (quantity >= 0),
	price DECIMAL(12, 2) NOT NULL CHECK (price > 0.00),
	description TEXT,
	brand_id INT REFERENCES brands(id) 
		ON DELETE CASCADE
		ON UPDATE CASCADE
		NOT NULL,
	classification_id INT REFERENCES classifications(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
		NOT NULL
);

CREATE TABLE orders (
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	created_at TIMESTAMP DEFAULT NOW() NOT NULL,
	customer_id INT REFERENCES customers(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
		NOT NULL
);

CREATE TABLE reviews (
	customer_id INT REFERENCES customers(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
		NOT NULL,
		
	item_id INT REFERENCES items(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
		NOT NULL,
		
	PRIMARY KEY (customer_id, item_id),
	
	created_at TIMESTAMP DEFAULT NOW() NOT NULL,
	
	rating DECIMAL(3,1) 
		DEFAULT 0.0 
		CHECK (rating <= 10.0) 
		NOT NULL 
);

CREATE TABLE orders_items (
	order_id INT REFERENCES orders(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
		NOT NULL,
		
	item_id INT REFERENCES items(id)
		ON DELETE CASCADE
		ON UPDATE CASCADE
		NOT NULL,
	
	PRIMARY KEY (order_id, item_id),
	
	quantity INT CHECK (quantity >= 0) NOT NULL
);


-- 02.	Insert
INSERT INTO items (name, quantity, price, description, brand_id, classification_id)
SELECT 
	CONCAT('Item', created_at),
	customer_id,
	rating * 5,
	NULL,
	item_id,
	MIN(item_id) OVER ()
FROM reviews 
ORDER BY item_id ASC
LIMIT 10;
	

-- 03.	Update
UPDATE reviews
SET rating = 
	CASE
		WHEN item_id = customer_id THEN 10.0
		WHEN customer_id > item_id THEN 5.5
		ELSE rating
	END
;


-- 04.	Delete
DELETE FROM customers
WHERE 
	customers.id IN  
		(SELECT 
			customers.id
		FROM customers
		LEFT JOIN orders
		ON customers.id = orders.customer_id
		WHERE orders.id IS NULL)
;


-- 05.	Customers
SELECT 
	id,
	last_name,
	loyalty_card
FROM customers
WHERE 
	loyalty_card IS TRUE
		AND
	last_name ILIKE '%m%'
ORDER BY
	last_name DESC,
	id ASC
;


-- 06.	Orders by Date
SELECT 
	id,
	TO_CHAR(created_at, 'DD-MM-YYYY'),
	customer_id
FROM orders 
WHERE
	created_at > '01-01-2025'
		AND
	customer_id BETWEEN 15 AND 30
ORDER BY
	TO_CHAR(created_at, 'DD-MM-YYYY') ASC,
	customer_id DESC,
	id ASC
LIMIT 5;


-- 07.	Items on Sale
SELECT
	i.name,
	CONCAT(UPPER(b.name), '/', LOWER(c.name)) AS promotion,
	CONCAT('On sale: ', i.description) AS description,
	i.quantity
FROM items AS i
JOIN brands AS b
	ON i.brand_id = b.id
JOIN classifications AS c
	ON i.classification_id = c.id
LEFT JOIN orders_items AS oi
	ON i.id = oi.item_id
WHERE oi.order_id IS NULL
ORDER BY i.quantity DESC, i.name ASC;


-- 08.	Customers without Reviews
SELECT
	c.id AS customer_id,
	
	CONCAT_WS(' ', c.first_name, c.last_name) AS full_name,
	
	COUNT(o.id) AS total_orders,
	
	CASE 
		WHEN c.loyalty_card IS TRUE THEN 'Loyal Customer'
		ELSE 'Regular Customer'
	END AS loyalty_status
FROM customers AS c
JOIN orders AS o
	ON c.id = o.customer_id
LEFT JOIN reviews AS r
	ON c.id = r.customer_id
WHERE r.rating IS NULL
GROUP BY c.id
ORDER BY COUNT(o.id) DESC, c.id ASC;
	

-- 09.	Top-rated Items
SELECT 
	i.name AS item_name,
	ROUND(AVG(r.rating), 2) AS average_rating,
	COUNT(r.rating) AS total_reviews,
	b.name AS brand_name,
	cl.name AS classification_name
FROM items AS i
JOIN reviews AS r
	ON i.id = r.item_id
JOIN brands AS b
	ON i.brand_id = b.id
JOIN classifications AS cl
	ON i.classification_id = cl.id
GROUP BY i.name, b.name, cl.name
HAVING COUNT(r.rating) >= 3
ORDER BY ROUND(AVG(r.rating), 2) DESC, i.name ASC
LIMIT 3;


-- 10.	Items by Classification
CREATE OR REPLACE FUNCTION udf_classification_items_count(classification_name VARCHAR(30))
RETURNS VARCHAR(30)
AS
$$	
BEGIN
	RETURN 
		(SELECT 
			CASE 
				WHEN COUNT(i.id) > 0 THEN CONCAT('Found ', COUNT(i.id), ' items.')
				ELSE 'No items found.'
			END
		FROM classifications AS c
		LEFT JOIN items AS i
			ON c.id = i.classification_id
		WHERE 
			c.name = classification_name);		
END;
$$
LANGUAGE plpgsql
;

SELECT udf_classification_items_count('Nonexistent') AS message_text;
SELECT udf_classification_items_count('Laptops') AS message_text;


-- 11.	Update Loyalty Status
CREATE OR REPLACE PROCEDURE udp_update_loyalty_status(min_orders INT)
AS 
$$
BEGIN
	UPDATE customers
	SET loyalty_card = TRUE
	WHERE 
		(SELECT 
			COUNT(o.id)
		FROM customers AS c
		JOIN orders AS o
			ON c.id = o.customer_id
		GROUP BY c.id
		)
END
$$
LANGUAGE plpgsql
;
--------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE udp_update_loyalty_status(min_orders INT)
AS 
$$
BEGIN
    UPDATE customers
    SET loyalty_card = TRUE
    WHERE id IN (
        SELECT customer_id
        FROM orders
        GROUP BY customer_id
        HAVING COUNT(id) >= min_orders
    );
END;
$$
LANGUAGE plpgsql;

CALL udp_update_loyalty_status(4);
