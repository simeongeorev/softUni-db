-- 2.	First 10 Apartments Booked At
SELECT
	a."name",
	a.country,
	TO_CHAR(b.booked_at, 'YYYY-MM-DD') AS booked_at
FROM apartments AS a
LEFT JOIN bookings AS b
USING (apartment_id)
LIMIT 10;


-- 4.	Booking Information 
SELECT
	b.booking_id,
	a.name AS apartment_owner,
	a.apartment_id,
	CONCAT_WS(' ', c.first_name, c.last_name) AS customer_name
FROM bookings AS b
FULL JOIN apartments AS a
USING (apartment_id)
FULL JOIN customers AS c
USING (customer_id)
ORDER BY 
	b.booking_id,
	a."name",
	CONCAT_WS(' ', c.first_name, c.last_name)
;


-- 6. Unassigned Apartments
SELECT 
	b.booking_id,
	b.apartment_id,
	c.companion_full_name
FROM bookings AS b
JOIN customers AS c
USING (customer_id)
WHERE b.apartment_id IS NULL;


-- 10. Popular Vacation Destination
SELECT 
    a.country,
    COUNT(b.booking_id) AS booking_count
FROM apartments AS a
JOIN bookings AS b
    USING (apartment_id)
WHERE 
    b.booked_at > '2021-05-18 07:52:09.904+03'
    	AND 
	b.booked_at < '2021-09-17 19:48:02.147+03'
GROUP BY a.country
ORDER BY 
    booking_count DESC,
    a.country ASC;

---------------------------------------------
CREATE DATABASE subqueries_joins_geography_db;
---------------------------------------------

--14. Minimum Average Area Across Continents
SELECT 
	MIN(avg_area) as min_average_area
FROM
	(SELECT AVG(area_in_sq_km) as avg_area
	FROM countries
	GROUP BY continent_code) AS avg_area_per_cont
;

--15. Countries Without Any Mountains
-- Create an SQL query to retrieve the number of countries
-- that do not have any mountains. 
SELECT COUNT(c.id)
FROM countries AS c
LEFT JOIN mountains_countries AS m
USING(country_code)
WHERE m.mountain_id IS NULL;







	
