-- Sapphire IQ | Global Population & Geographic Insights Using SQL
-- MySQL 8.0+ | 24 tasks in the supplied assignment.
-- Import world.sql ONCE before running this script. The source dump drops world.
-- Task 6.3 commits a single demonstration population change to Mumbai.
-- Re-running this script preserves audit history; the demo update is conditional.
-- All figures come from the supplied historical sample, not current population data.
SET NAMES utf8mb4;
USE world;


-- ============================================================
-- OBJECTIVE 1: Explore Country and City Information
-- ============================================================

-- Task 1.1: List all countries
SELECT Code, Name AS Country
FROM country
ORDER BY Name, Code;

-- Task 1.2: First 10 countries by country name
-- "First" is defined as alphabetical country name, not highest population.
SELECT Name AS Country, Population
FROM country
ORDER BY Name, Code
LIMIT 10;

-- Task 1.3: Countries in Asia, Europe and Africa
SELECT Name AS Country, Continent
FROM country
WHERE Continent IN ('Asia', 'Europe', 'Africa')
ORDER BY CAST(Continent AS CHAR), Name, Code;

-- Task 1.4: Cities with population greater than 5 million
SELECT ID AS CityID, Name AS City, CountryCode, Population
FROM city
WHERE Population > 5000000
ORDER BY Population DESC, ID;

-- ============================================================
-- OBJECTIVE 2: Connect Information from Multiple Tables
-- ============================================================

-- Task 2.1: Each city and its country
SELECT ci.ID AS CityID, ci.Name AS City, co.Name AS Country
FROM city AS ci
JOIN country AS co ON ci.CountryCode = co.Code
ORDER BY co.Name, ci.Name, ci.ID;

-- Task 2.2: Each country and its capital city
SELECT co.Name AS Country, ci.Name AS CapitalCity
FROM country AS co
LEFT JOIN city AS ci ON co.Capital = ci.ID
ORDER BY co.Name, co.Code;

-- Task 2.3: Country, city and recorded country-level language
-- Languages are recorded for countries, not individual cities.
-- This join creates country-city-language combinations, not city-specific evidence.
SELECT co.Name AS Country, ci.Name AS City, cl.Language
FROM country AS co
JOIN city AS ci ON co.Code = ci.CountryCode
JOIN countrylanguage AS cl ON co.Code = cl.CountryCode
ORDER BY co.Name, ci.Name, ci.ID, cl.Language;

-- Task 2.4: Countries with no city information
SELECT co.Code, co.Name AS Country
FROM country AS co
WHERE NOT EXISTS (
    SELECT 1 FROM city AS ci WHERE ci.CountryCode = co.Code
)
ORDER BY co.Name, co.Code;

-- ============================================================
-- OBJECTIVE 3: Analyse Population and Prepare Reports
-- ============================================================

-- Task 3.1: Number of countries in each continent
SELECT Continent, COUNT(*) AS TotalCountries
FROM country
GROUP BY Continent
ORDER BY CAST(Continent AS CHAR);

-- Task 3.2: Total population of each continent
SELECT Continent, SUM(Population) AS TotalPopulation
FROM country
GROUP BY Continent
ORDER BY TotalPopulation DESC, CAST(Continent AS CHAR);

-- Task 3.3: Average country population for each continent
SELECT Continent, ROUND(AVG(Population), 2) AS AveragePopulation
FROM country
GROUP BY Continent
ORDER BY AveragePopulation DESC, CAST(Continent AS CHAR);

-- Task 3.4: Continents with population greater than 500 million
SELECT Continent, SUM(Population) AS TotalPopulation
FROM country
GROUP BY Continent
HAVING SUM(Population) > 500000000
ORDER BY TotalPopulation DESC;

-- ============================================================
-- OBJECTIVE 4: Perform Advanced Data Analysis
-- ============================================================

-- Task 4.1: Countries with population greater than 100 million
SELECT Name AS Country, Continent, Population
FROM country
WHERE Population > 100000000
ORDER BY Population DESC, Code;

-- Task 4.2: Top 5 most populated countries within each continent
WITH ranked_countries AS (
    SELECT Code, Name AS Country, Continent, Population,
           ROW_NUMBER() OVER (
               PARTITION BY Continent
               ORDER BY Population DESC, Code
           ) AS PopulationRank
    FROM country
)
SELECT Continent, Country, Population, PopulationRank
FROM ranked_countries
WHERE PopulationRank <= 5
ORDER BY CAST(Continent AS CHAR), PopulationRank;

-- Task 4.3: Country population contribution to continent
-- Antarctica has zero total population; its percentage is undefined (NULL).
SELECT Name AS Country, Continent, Population,
       ROUND(100.0 * Population / NULLIF(
           SUM(Population) OVER (PARTITION BY Continent), 0
       ), 2) AS PopulationSharePct
FROM country
ORDER BY CAST(Continent AS CHAR), Population DESC, Code;

-- Task 4.4: Countries above their continent average
WITH continent_averages AS (
    SELECT Continent, AVG(Population) AS AveragePopulation
    FROM country
    GROUP BY Continent
)
SELECT co.Name AS Country, co.Continent, co.Population,
       ROUND(ca.AveragePopulation, 2) AS ContinentAverage
FROM country AS co
JOIN continent_averages AS ca ON co.Continent = ca.Continent
WHERE co.Population > ca.AveragePopulation
ORDER BY CAST(co.Continent AS CHAR), co.Population DESC, co.Code;

-- ============================================================
-- OBJECTIVE 5: Automate Regular Business Reports
-- ============================================================
DELIMITER $$

-- Task 5.1: Countries for a selected continent
DROP PROCEDURE IF EXISTS GetCountriesByContinent$$
CREATE PROCEDURE GetCountriesByContinent(IN p_continent VARCHAR(30))
BEGIN
    SELECT Code, Name AS Country, Population
    FROM country
    WHERE Continent = p_continent
    ORDER BY Name, Code;
END$$

-- Task 5.2: Top 5 cities for a selected country
DROP PROCEDURE IF EXISTS GetTop5CitiesByCountry$$
CREATE PROCEDURE GetTop5CitiesByCountry(IN p_country VARCHAR(52))
BEGIN
    SELECT ci.ID AS CityID, ci.Name AS City, co.Name AS Country, ci.Population
    FROM city AS ci
    JOIN country AS co ON ci.CountryCode = co.Code
    WHERE co.Name = p_country
    ORDER BY ci.Population DESC, ci.ID
    LIMIT 5;
END$$

-- Task 5.3: Official language count for each country
DROP PROCEDURE IF EXISTS GetOfficialLanguageCounts$$
CREATE PROCEDURE GetOfficialLanguageCounts()
BEGIN
    SELECT co.Name AS Country, COUNT(cl.Language) AS OfficialLanguageCount
    FROM country AS co
    LEFT JOIN countrylanguage AS cl
        ON co.Code = cl.CountryCode AND cl.IsOfficial = 'T'
    GROUP BY co.Code, co.Name
    ORDER BY OfficialLanguageCount DESC, co.Name, co.Code;
END$$

-- Task 5.4: Population summary for a selected continent
DROP PROCEDURE IF EXISTS GetContinentPopulationSummary$$
CREATE PROCEDURE GetContinentPopulationSummary(IN p_continent VARCHAR(30))
BEGIN
    SELECT Continent, COUNT(*) AS TotalCountries,
           SUM(Population) AS TotalPopulation,
           ROUND(AVG(Population), 2) AS AveragePopulation,
           MAX(Population) AS HighestPopulation,
           MIN(Population) AS LowestPopulation
    FROM country
    WHERE Continent = p_continent
    GROUP BY Continent;
END$$

DELIMITER ;

-- Example procedure calls (change the arguments as needed).
CALL GetCountriesByContinent('Asia');
CALL GetTop5CitiesByCountry('India');
CALL GetOfficialLanguageCounts();
CALL GetContinentPopulationSummary('Asia');

-- ============================================================
-- OBJECTIVE 6: Maintain and Track Changes in Data
-- ============================================================

-- Task 6.1: Create the population audit table
CREATE TABLE IF NOT EXISTS city_population_audit (
    AuditID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    CityID INT NOT NULL,
    CityName VARCHAR(35) NOT NULL,
    CountryCode CHAR(3) NOT NULL,
    OldPopulation INT NOT NULL,
    NewPopulation INT NOT NULL,
    ChangedAt TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (AuditID),
    INDEX idx_city_history (CityID, ChangedAt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Task 6.2: Automatically record actual population changes
DROP TRIGGER IF EXISTS trg_city_population_update;
DELIMITER $$
CREATE TRIGGER trg_city_population_update
AFTER UPDATE ON city
FOR EACH ROW
BEGIN
    IF OLD.Population <> NEW.Population THEN
        INSERT INTO city_population_audit
            (CityID, CityName, CountryCode, OldPopulation, NewPopulation)
        VALUES
            (OLD.ID, NEW.Name, NEW.CountryCode, OLD.Population, NEW.Population);
    END IF;
END$$
DELIMITER ;

-- Task 6.3: Demonstrate and verify the trigger.
-- Mumbai (Bombay), city ID 1024, starts at 10,500,000 in the supplied dump.
-- This is a synthetic +1,000 demonstration, not a real population estimate.
-- The original-value predicate prevents a repeated demo on subsequent runs.
START TRANSACTION;
UPDATE city
SET Population = 10501000
WHERE ID = 1024 AND Population = 10500000;
COMMIT;

SELECT AuditID, CityID, CityName, CountryCode,
       OldPopulation, NewPopulation, ChangedAt
FROM city_population_audit
WHERE CityID = 1024
ORDER BY AuditID DESC;

-- Task 6.4: Complete audit history (including change amount)
SELECT AuditID, CityID, CityName, CountryCode,
       OldPopulation, NewPopulation,
       NewPopulation - OldPopulation AS PopulationChange,
       ChangedAt
FROM city_population_audit
ORDER BY ChangedAt DESC, AuditID DESC;
