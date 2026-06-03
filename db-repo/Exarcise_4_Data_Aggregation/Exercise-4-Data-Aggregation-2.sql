-- 13. SUM the Employees
SELECT
	COUNT(CASE WHEN department_id = 1 THEN 1 END) AS "Engineering",
	COUNT(CASE WHEN department_id = 2 THEN 1 END) AS "Tool Design",
	COUNT(CASE WHEN department_id = 3 THEN 1 END) AS "Sales",
	COUNT(CASE WHEN department_id = 4 THEN 1 END) AS "Marketing",
	COUNT(CASE WHEN department_id = 5 THEN 1 END) AS "Purchasing",
	COUNT(CASE WHEN department_id = 6 THEN 1 END) AS "Research and Development",
	COUNT(CASE WHEN department_id = 7 THEN 1 END) AS "Production"
FROM employees;


-- 14. Update Employees’ Data
UPDATE employees
SET 
	salary = CASE
		WHEN hire_date < '2015-01-16' THEN salary + 2500
		WHEN hire_date < '2020-03-04' THEN salary + 1500
		ELSE salary
		END,
	job_title = CASE
		WHEN hire_date < '2015-01-16' THEN 'Senior ' || job_title
		WHEN hire_date < '2020-03-04' THEN 'Mid-' || job_title
		ELSE job_title
		END
RETURNING *;


-- 15. Categorizes Salary
SELECT
	job_title,
	CASE
		WHEN AVG(salary) > 45800 THEN 'Good'
		WHEN AVG(salary) BETWEEN 27500 AND 45800 THEN 'Medium'
		WHEN AVG(salary) < 27500 THEN 'Need Improvement'
	END AS category
FROM
	employees
GROUP BY job_title
ORDER BY category, job_title


-- 16. WHERE Project Status
/*
Create a SQL query that selects the "project_name" with the word '%Mountain%' in their name from the "projects" table.
The project status should be determined based on the following criteria:
•	if a project has NO "start_date" and "end_date", its status is "Ready for development"
•	if a project has a "start_date" but NO "end_date", its status is "In Progress".
•	otherwise, its status is "Done".
*/
SELECT 
	"project_name",
	CASE
		WHEN "start_date" IS NULL AND "end_date" IS NULL THEN 'Ready for development'
		WHEN "end_date" IS NULL THEN 'In Progress'
		ELSE 'Done'
	END AS project_status
FROM
	projects
WHERE project_name LIKE '%Mountain%';


-- 17. HAVING Salary Level
/*
Write a SQL query to retrieve the number of employees and salary level of each department from the "employees" table.
The "salary_level" column should be determined based on the following rules:
•	if the average "salary" of a department is above 50,000, the salary level is "Above average"
•	if the average "salary" of a department is below or equal to 50,000, the salary level is "Below average"
•	only departments with an average "salary" above 30,000 should be included in the result.
The resulting dataset should encompass the subsequent columns: "department_id", "num_employees" and "salary_level".
Arrange the output based on the "department_id".
*/
SELECT 
	department_id,
	COUNT(*) AS num_employees,
	CASE 
		WHEN AVG(salary) > 50000 THEN 'Above average'
		WHEN AVG(salary) <= 50000 THEN 'Below average'
	END AS salary_level
FROM employees
GROUP BY department_id
HAVING AVG(salary) > 30000
ORDER BY department_id;










