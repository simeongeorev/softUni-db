-- 1.	Create a Table

CREATE TABLE minions(
	id SERIAL PRIMARY KEY,
	name VARCHAR(30),
	age SMALLINT
);

-- 2.	Rename the Table

ALTER TABLE minions RENAME TO minions_info;

-- 3.	Alter the Table

ALTER TABLE minions_info 
	ADD "code" CHAR(4),
	ADD "task" TEXT,
	ADD salary DECIMAL(8,3);

-- 4.	Rename Column

ALTER TABLE minions_info
RENAME salary TO banana;

-- 5.	Add New Columns

ALTER TABLE minions_info
ADD email VARCHAR(20),
ADD equipped BOOLEAN NOT NULL;

-- 6.	Create ENUM Type

CREATE TYPE type_mood AS ENUM ('happy', 'relaxed', 'stressed', 'sad');

ALTER TABLE minions_info
ADD mood type_mood;

-- 7.	Set Default

ALTER TABLE minions_info
ALTER COLUMN "age" SET DEFAULT 0,
ALTER COLUMN "name" SET DEFAULT '',
ALTER COLUMN "code" SET DEFAULT '';

-- 8.	Add Constraints

ALTER TABLE minions_info
ADD CONSTRAINT unique_containt UNIQUE ("id", "email");

ALTER TABLE minions_info
ADD CONSTRAINT banana_check CHECK ("banana" > 0);

-- 9.	Change Column's Data Type

ALTER TABLE minions_info
ALTER COLUMN task TYPE VARCHAR(150);

-- 10.	Drop Constraint

ALTER TABLE minions_info
ALTER COLUMN equipped
DROP NOT NULL;

-- 11.	Remove Column

ALTER TABLE minions_info
DROP COLUMN age;

-- 12.	Table Birthdays

CREATE TABLE minions_birthdays(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(50),
	date_of_birth DATE,
	age INT,
	present VARCHAR(100),
	party TIMESTAMPTZ
);

-- 13.	* Insert Into

INSERT INTO 
	minions_info(name, code, task, banana, email, equipped, mood)
VALUES
	

-- 14.	* Select
-- 15.	Truncate the Table
-- 16.	Drop the Table
-- 17.	Drop the Database
