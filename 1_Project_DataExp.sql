# World Life Expectancy Project (Exploratory Data Analysis ) 

SELECT *
FROM world_life_expectancy;

-- Check the Life eypectancy how much it has increased 

SELECT Country, MIN(`Life expectancy`), MAX(`Life expectancy`)
FROM world_life_expectancy
GROUP BY Country
HAVING  MIN(`Life expectancy`) = 0
AND  MAX(`Life expectancy`) = 0
ORDER BY Country DESC
;

-- We are going to check the diferences between the MAX AND MIN 
SELECT Country, 
MIN(`Life expectancy`), 
MAX(`Life expectancy`),
ROUND(MAX(`Life expectancy`)-MIN(`Life expectancy`),2) AS Life_Increase_15_Y
FROM world_life_expectancy
GROUP BY Country
HAVING  MIN(`Life expectancy`) != 0
AND  MAX(`Life expectancy`) != 0
ORDER BY Life_Increase_15_Y DESC;


SELECT Country, AVG(BMI)
FROM world_life_expectancy
GROUP BY Country;
