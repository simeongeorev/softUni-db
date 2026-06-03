-- 1. River Info
CREATE VIEW "view_river_info" AS
SELECT
	CONCAT_WS(
		' ',
		'The river',
		river_name, 
		'flows into the', 
		outflow, 
		'and is',
		"length",
		'kilometers long.'
	) AS "River Information"
FROM
	rivers
ORDER BY
	river_name;


-- 2. Concatenate Geography Data
CREATE VIEW "view_continents_countries_currencies_details" AS 
SELECT 
	CONCAT_WS(': ', TRIM("continents".continent_name), "continents".continent_code) AS "continent_details",
	CONCAT_WS(' - ', "countries".country_name, "countries".capital, "countries".area_in_sq_km, 'km2') AS "country_information",
	"currencies".description || ' ' || '(' || "currencies".currency_code || ')' AS "currencies"
FROM
	"continents"
JOIN 
	"countries" ON "continents".continent_code = "countries".continent_code
JOIN
	"currencies" ON "countries".currency_code = "currencies".currency_code
ORDER BY "country_information", "currencies"
;


-- 3. Capital Code
ALTER TABLE countries
ADD COLUMN "capital_code" CHAR(2);

UPDATE countries
SET "capital_code" = SUBSTRING(capital, 1, 2);


-- 4. (Descr)iption
SELECT SUBSTRING(description, 5)
FROM currencies;


-- 05. Substring River Length
-- SELECT (REGEXP_MATCHES("River Information", '([0-9]{1,4})'))[1] as "river_length"
SELECT SUBSTRING("River Information", '([0-9]{1,4})')
FROM "view_river_info";


-- 06. Replace A
SELECT 
	REPLACE("mountain_range", 'a', '@') as "replace_a",
	REPLACE("mountain_range", 'A', '$') as "replace_A"
FROM "mountains";


-- 7. Translate
SELECT 
	capital,
	TRANSLATE(capital, 'áãåçéíñóú', 'aaaceinou') AS "translated_name"
FROM countries;


-- 8. LEADING
SELECT
	continent_name,
	TRIM(LEADING FROM continent_name) AS "trim"
FROM continents;

-- 9. TRAILING
SELECT
	continent_name,
	TRIM(TRAILING FROM continent_name ) AS "trim"
FROM continents;


-- 10. LTRIM & RTRIM
SELECT
	LTRIM("peak_name", 'M') as "left_trim",
	RTRIM("peak_name", 'm') as "right_trim"
FROM "peaks";


-- 11. Character Length and Bits
WITH concatenated_data AS (
SELECT 
	CONCAT_WS(' ', mountains.mountain_range, peaks.peak_name) AS "mountain_information"
FROM mountains
JOIN peaks ON mountains.id = peaks.mountain_id
)
SELECT
	"mountain_information",
	LENGTH("mountain_information") AS "characters_length",
	BIT_LENGTH("mountain_information") AS "bits_of_a_tring"
FROM concatenated_data;


-- 12. Length of a Number
SELECT 
	population,
	LENGTH(population::varchar) as length
FROM
	countries;


-- 13. Positive and Negative LEFT
SELECT 
	peak_name,
	LEFT(peak_name, 4) AS positive_left,
	LEFT(peak_name, -4) AS positive_right
FROM
	peaks;


-- 14. Positive and Negative RIGHT
SELECT 
	peak_name,
	RIGHT(peak_name, 4) AS positive_right,
	RIGHT(peak_name, -4) AS negative_right
FROM
	peaks;


-- 15. Update iso_code
SELECT id, iso_code FROM countries ORDER BY id;

UPDATE countries
SET iso_code = UPPER(LEFT(country_name, 3))
WHERE iso_code IS NULL;


-- 16. REVERSE country_code
SELECT "id", "country_code" 
FROM countries ORDER BY id;

UPDATE countries
SET 
	"country_code" = LOWER(REVERSE("country_code"));


-- 17. Elevation --->> Peak Name
SELECT
	"elevation" || ' ' || 
	REPEAT('-', 3) || REPEAT('>', 2) || ' ' ||
	"peak_name" 
		AS "Elevation --->> Peak Name"
FROM peaks
WHERE "elevation" >= 4884;











