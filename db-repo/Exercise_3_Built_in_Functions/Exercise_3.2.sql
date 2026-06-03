-- 18. Arithmetical Operators
CREATE TABLE "bookings_calculation" AS
SELECT
	"booked_for"
FROM
	"bookings"
WHERE
	"apartment_id" = 93;

ALTER TABLE "bookings_calculation"
ADD "multiplication" NUMERIC;

ALTER TABLE "bookings_calculation"
ADD "modulo" NUMERIC;

UPDATE bookings_calculation
SET 
	"multiplication" = booked_for*50,
	"modulo" = "booked_for" % 50;

SELECT * FROM "bookings_calculation";


-- 19. ROUND vs TRUNC
SELECT 
	"latitude",
	ROUND(latitude, 2) AS round,
	TRUNC(latitude, 2) AS trunc
FROM
	apartments;


-- 20. Absolute Value
SELECT 
	"longitude",
	ABS("longitude") AS abs
FROM "apartments";


-- 22. EXTRACT Booked At
SELECT
	EXTRACT(YEAR FROM booked_at) AS "YEAR",
	EXTRACT(MONTH FROM booked_at) AS "MONTH",
	EXTRACT(DAY FROM booked_at) AS "DAY",
	EXTRACT(HOUR FROM booked_at) AS "HOUR",
	EXTRACT(MINUTE FROM booked_at) AS "MINUTE",
	CEILING(EXTRACT(SECOND FROM booked_at)) AS "SECOND"
FROM
	bookings;


-- 24. Match or Not
SELECT
	"companion_full_name",
	"email"
FROM
	"users"
WHERE
	"companion_full_name" ILIKE '%aNd%'
		AND
	"email" not like '%@gmail';











