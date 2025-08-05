# World Life Expectancy Project (Data Cleaning) 

SELECT *
FROM world_life_expectancy;

# Check for duplicates 
-- 1. First I concatenated the column country and column year 
SELECT Country, Year, CONCAT(country, Year)
FROM world_life_expectancy;

-- 2. Check if the count of concatenating names are one or more, when is more it means that there are duplicates 
SELECT Country, Year, CONCAT(country, Year),  COUNT(CONCAT(country, Year)) AS count_name
FROM world_life_expectancy 
GROUP BY Country, Year, CONCAT(country, Year)
HAVING count_name > 1
;
-- There are three countries that have duplicates Ireland, Senegal, Zumbabwe 

-- 3. We need to identify these three countries with someting unique to eliminate from the table - With the Row_ID

SELECT Row_ID, Year, CONCAT(country, Year),
ROW_NUMBER() OVER(PARTITION BY CONCAT(country, Year) ORDER BY CONCAT(country, Year)) AS rownumber
FROM world_life_expectancy 
;
-- Now that i have row number I need to filtern but I can not doing in the same query I need to use it as a table 

SELECT *
FROM (
	SELECT Row_ID, Year, CONCAT(country, Year),
	ROW_NUMBER() OVER(PARTITION BY CONCAT(country, Year) ORDER BY CONCAT(country, Year)) AS rownumber
	FROM world_life_expectancy 
    ) AS row_table
WHERE rownumber > 1
;

-- Now I need to remove those values from the table, before that I need to create a backup table and check if the information is the same 
SELECT *, CONCAT(country, Year)
FROM world_life_expectancy
WHERE CONCAT(country, Year) IN ('Ireland2022', 'Senegal2009', 'Zimbabwe2019');
-- They have the same information, therefore I can remove the duplicates rows
-- 4. Deleting the row 
-- 		I just need the ROW_ID so.
SELECT Row_ID
FROM (
	SELECT Row_ID, Year, CONCAT(country, Year),
	ROW_NUMBER() OVER(PARTITION BY CONCAT(country, Year) ORDER BY CONCAT(country, Year)) AS rownumber
	FROM world_life_expectancy 
    ) AS row_table
WHERE rownumber > 1
;
-- DELETING 

DELETE FROM  world_life_expectancy 
WHERE Row_ID IN (SELECT Row_ID
FROM (
	SELECT Row_ID, Year, CONCAT(country, Year),
	ROW_NUMBER() OVER(PARTITION BY CONCAT(country, Year) ORDER BY CONCAT(country, Year)) AS rownumber
	FROM world_life_expectancy 
    ) AS row_table
WHERE rownumber > 1)
;

-- 5. Checking if I really deleated the rows
SELECT *, CONCAT(country, Year)
FROM world_life_expectancy
WHERE CONCAT(country, Year) IN ('Ireland2022', 'Senegal2009', 'Zimbabwe2019');
-- Yes the rows were removed 


-- MISSING DATA

-- 1. How many blanks do we have in the column Status 
SELECT COUNT(*)
FROM world_life_expectancy
WHERE Status = ''
;
-- 2. Asking the questions- Can we populate these data with some data that we already have- Let's check the differentes Status that we have 
SELECT DISTINCT(Status)
FROM world_life_expectancy
;
# 'Developing' and 'Developed'
-- So we have two, that means that we can use the data from the same countries. 
SELECT DISTINCT(Country)
FROM world_life_expectancy
WHERE Status = 'Developed'
;

-- It does not work becase we can not put that Where statement in the table FROM 
UPDATE world_life_expectancy
SET Status = 'Developed'
WHERE Status = '' AND Country IN (SELECT DISTINCT(Country)
									FROM world_life_expectancy
									WHERE Status = 'Developed');

-- This is new
-- We are going to join the tables-- I was checking the results

SELECT t1.Country AS c1, t1.Status, t2.Country AS c2, t2.Status 
FROM world_life_expectancy t1
JOIN world_life_expectancy t2
	ON t1.Country = t2.Country;

SELECT COUNT(c1)
FROM (SELECT t1.Country AS c1, t1.Status AS s1, t2.Country AS c2, t2.Status AS s2 
FROM world_life_expectancy t1
JOIN world_life_expectancy t2
	ON t1.Country = t2.Country) AS count;

-- So we are going to UPDATE JOIN - WITH Developing 
UPDATE world_life_expectancy t1
JOIN world_life_expectancy t2
	ON t1.Country = t2.Country
SET t1.Status = 'Developing'
WHERE t1.Status =''
AND t2.Status != ''
AND t2.Status = 'Developing';

-- So we are going to UPDATE JOIN - WITH DEVELOP 
UPDATE world_life_expectancy t1
JOIN world_life_expectancy t2
	ON t1.Country = t2.Country
SET t1.Status = 'Developed'
WHERE t1.Status =''
AND t2.Status != ''
AND t2.Status = 'Developed';

-- Checking 
SELECT COUNT(*)
FROM world_life_expectancy
WHERE Status = ''
;

SELECT *
FROM world_life_expectancy;

-- Checking the column Life expectancy
-- Just I two rows 
-- And the Life expectancy are increasing gradually 
SELECT *
FROM world_life_expectancy
WHERE `Life expectancy` = '';

-- We can POPULATE WITH THE AVG 

SELECT Country, year, `Life expectancy` 
FROM world_life_expectancy;

-- Using Self joins  bease we want the two years in a row we can do and avg

SELECT t1.Country, t1.year, t1.`Life expectancy`, t2.Country, t2.year, t2.`Life expectancy`
FROM world_life_expectancy t1
JOIN world_life_expectancy t2
	ON t1.Country = t2.Country
    AND t1.year = t2.year - 1 ; # A year less 

-- Now we are joining the next year 
SELECT t1.Country, t1.year, t1.`Life expectancy`, t2.Country, t2.year, t2.`Life expectancy`, t3.Country, t3.year, t3.`Life expectancy`
FROM world_life_expectancy t1
JOIN world_life_expectancy t2
	ON t1.Country = t2.Country
    AND t1.year = t2.year - 1  # A year less 
JOIN world_life_expectancy t3 # We are joining another table but a year more
	ON t1.Country = t3.Country
    AND t1.year = t3.year + 1;


-- Now we need to have the avg 
SELECT t1.Country, t1.year, t1.`Life expectancy`,
t2.Country, t2.year, t2.`Life expectancy`,
t3.Country, t3.year, t3.`Life expectancy`,
ROUND((t2.`Life expectancy`+ t3.`Life expectancy`)/2,1) # I rounded to 1 
FROM world_life_expectancy t1
JOIN world_life_expectancy t2
	ON t1.Country = t2.Country
    AND t1.year = t2.year - 1  # A year less 
JOIN world_life_expectancy t3 # We are joining another table but a year more
	ON t1.Country = t3.Country
    AND t1.year = t3.year + 1
WHERE t1.`Life expectancy` = '';

-- Now I need to update the table 
-- So I need to put the tables that I joined 
UPDATE world_life_expectancy t1
		JOIN world_life_expectancy t2
			ON t1.Country = t2.Country
			AND t1.year = t2.year - 1  # A year less 
		JOIN world_life_expectancy t3 # We are joining another table but a year more
			ON t1.Country = t3.Country
			AND t1.year = t3.year + 1
SET t1.`Life expectancy` = ROUND((t2.`Life expectancy`+ t3.`Life expectancy`)/2,1) # I rounded to 1 
WHERE t1.`Life expectancy` = '';

-- Now checking the result 
-- There is nothing that is blank nor NULL 
SELECT *
FROM world_life_expectancy
WHERE `Life expectancy` IS NULL ; # = '' 

-- Cheking the whole table 
SELECT *
FROM world_life_expectancy;