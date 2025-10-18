/* ===================================================================
                    DATA ANALYSIS QUESTIONS
=================================================================== */
USE ENERGYDB2;
/* ===================================================================
                    GENERAL & COMPARATIVE ANALYSIS
=================================================================== */

---------------------------------------------------------------------
-- 1️. QUERY: Total Emission per Country (Most Recent Year)
---------------------------------------------------------------------
SELECT 
    Country,
    Year,
    SUM(Emission) AS Total_Emission
FROM Emission
WHERE Year = (
    SELECT MAX(Year) 
    FROM Emission
)
GROUP BY 
    Country, 
    Year
ORDER BY 
    Total_Emission DESC;


---------------------------------------------------------------------
-- 2️. QUERY: Top 5 Countries by GDP (Most Recent Year)
---------------------------------------------------------------------
SELECT 
    Country,
    Year,
    Value AS GDP
FROM GDP
WHERE Year = (
    SELECT MAX(Year) 
    FROM GDP
)
ORDER BY 
    Value DESC
LIMIT 5;


---------------------------------------------------------------------
-- 3️. QUERY: Compare Energy Production and Consumption by Country & Year
---------------------------------------------------------------------
SELECT 
    p.Country,
    p.Year,
    SUM(p.Production) AS Total_Production,
    SUM(c.Consumption) AS Total_Consumption,
    (SUM(p.Production) - SUM(c.Consumption)) AS Energy_Balance
FROM Production AS p
JOIN Consumption AS c 
    ON p.Country = c.Country 
   AND p.Year = c.Year
GROUP BY 
    p.Country, 
    p.Year
ORDER BY 
    p.Year, 
    p.Country;


---------------------------------------------------------------------
-- 4️. QUERY: Energy Types Contributing Most to Global Emissions
---------------------------------------------------------------------
SELECT 
    Energy_Type,
    SUM(Emission) AS Total_Emission,
    ROUND(
        SUM(Emission) * 100.0 / (SELECT SUM(Emission) FROM Emission),
        2
    ) AS Emission_Share_Percent
FROM Emission
GROUP BY 
    Energy_Type
ORDER BY 
    Total_Emission DESC;



/* ===================================================================
                   📈 TREND ANALYSIS OVER TIME
=================================================================== */

---------------------------------------------------------------------
-- 1️. QUERY: How Have Global Emissions Changed Year Over Year?
---------------------------------------------------------------------
SELECT 
    Year,
    SUM(Emission) AS Total_Emission,
    SUM(Emission) - LAG(SUM(Emission)) OVER (ORDER BY Year) AS YoY_Change,
    ROUND(
        100 * (
            SUM(Emission) - LAG(SUM(Emission)) OVER (ORDER BY Year)
        ) / NULLIF(LAG(SUM(Emission)) OVER (ORDER BY Year), 0),
        2
    ) AS YoY_Change_Percent
    
FROM Emission
GROUP BY 
    Year
ORDER BY 
    Year;


---------------------------------------------------------------------
-- 2️. QUERY: Trend in GDP for Each Country Over the Given Years
---------------------------------------------------------------------
SELECT 
    Country,
    Year,
    Value AS GDP,
    Value - LAG(Value) OVER (PARTITION BY Country ORDER BY Year) AS YoY_Change,
    ROUND(
        100 * (
            Value - LAG(Value) OVER (PARTITION BY Country ORDER BY Year)
        ) / NULLIF(LAG(Value) OVER (PARTITION BY Country ORDER BY Year), 0),
        2
    ) AS YoY_Change_Percent
FROM GDP
ORDER BY 
    Country, 
    Year;


---------------------------------------------------------------------
-- 3️. QUERY: How Has Population Growth Affected Total Emissions?
---------------------------------------------------------------------
SELECT 
    p.Countries AS Country,
    p.Year,
    p.Value AS Population,
    SUM(e.Emission) AS Total_Emission,
    ROUND(100*
        SUM(e.Emission) / NULLIF(p.Value, 0),
        6
    ) AS Emission_Per_Capita
FROM Population AS p
JOIN Emission AS e 
    ON p.Countries = e.Country 
   AND p.Year = e.Year
GROUP BY 
    p.Countries, 
    p.Year, 
    p.Value
ORDER BY 
    p.Countries, 
    p.Year;


---------------------------------------------------------------------
-- 4️. QUERY: Has Energy Consumption Increased or Decreased for Major Economies?
---------------------------------------------------------------------
WITH Top_Economies AS (
    SELECT 
        Country
    FROM GDP
    WHERE Year = (
        SELECT MAX(Year) FROM GDP
    )
    ORDER BY 
        Value DESC
    LIMIT 10
)
SELECT 
    c.Country,
    c.Year,
    SUM(c.Consumption) AS Total_Consumption
FROM Consumption AS c
JOIN Top_Economies AS t 
    ON c.Country = t.Country
GROUP BY 
    c.Country, 
    c.Year
ORDER BY 
    c.Country, 
    c.Year;


---------------------------------------------------------------------
-- 5️. QUERY: Average Yearly Change in Emissions Per Capita
---------------------------------------------------------------------
SELECT 
    e1.Country,
    e1.Year,
    ROUND(
        (SUM(e1.Emission) / NULLIF(p1.Value, 0)) -
        (SUM(e2.Emission) / NULLIF(p2.Value, 0)),
        6
    ) AS Yearly_Change
FROM Emission AS e1
JOIN Emission AS e2 
    ON e1.Country = e2.Country 
   AND e1.Year = e2.Year + 1
JOIN Population AS p1 
    ON e1.Country = p1.Countries 
   AND e1.Year = p1.Year
JOIN Population AS p2 
    ON e2.Country = p2.Countries 
   AND e2.Year = p2.Year
GROUP BY 
    e1.Country, 
    e1.Year, 
    p1.Value, 
    p2.Value
ORDER BY 
    e1.Country, 
    e1.Year;

    

/* ===================================================================
                 📏 RATIO & PER CAPITA ANALYSIS
=================================================================== */

/* -------------------------------------------------------------------
1️. Emission-to-GDP Ratio for Each Country by Year
   Purpose: Measure emission intensity per unit of GDP (lower is better)
------------------------------------------------------------------- */
SELECT 
    e.Country,
    e.Year,
    SUM(e.Emission) AS Total_Emission,
    SUM(g.Value)   AS Total_GDP,
    ROUND(SUM(e.Emission) / NULLIF(SUM(g.Value), 0), 6) AS Emission_GDP_Ratio
FROM Emission AS e
JOIN GDP      AS g
      ON e.Country = g.Country
     AND e.Year    = g.Year
GROUP BY e.Country, e.Year
ORDER BY e.Year, Emission_GDP_Ratio DESC;


/* -------------------------------------------------------------------
2️. Energy Consumption Per Capita (Most Recent Year)
   Purpose: Compare average energy use per person across countries
------------------------------------------------------------------- */
WITH Latest AS (SELECT MAX(Year) AS y FROM Consumption)
SELECT 
    c.Country,
    c.Year,
    SUM(c.Consumption) AS Total_Consumption,
    p.Value            AS Population,
    ROUND(SUM(c.Consumption) / NULLIF(p.Value, 0), 6) AS Consumption_Per_Capita
FROM Consumption AS c
JOIN Population  AS p
      ON c.Country = p.Countries
     AND c.Year    = p.Year
JOIN Latest AS L  ON c.Year = L.y
GROUP BY c.Country, c.Year, p.Value
ORDER BY c.Country;


/* -------------------------------------------------------------------
3️. Energy Production Per Capita Across Countries (All Years Aggregated)
   Purpose: Rank countries by production efficiency relative to population
------------------------------------------------------------------- */
SELECT 
    pr.Country,
    SUM(pr.Production)        AS Total_Production,
    AVG(p.Value)              AS Avg_Population,
    ROUND(SUM(pr.Production) / NULLIF(AVG(p.Value), 0), 6) AS Prod_Per_Capita
FROM Production AS pr
JOIN Population AS p
      ON pr.Country = p.Countries
     AND pr.Year    = p.Year
GROUP BY pr.Country
ORDER BY Prod_Per_Capita DESC;


/* -------------------------------------------------------------------
4️. Countries with Highest Energy Consumption Relative to GDP
   Purpose: Identify less energy-efficient economies (higher = worse)
------------------------------------------------------------------- */
SELECT 
    c.Country,
    SUM(c.Consumption) AS Total_Consumption,
    SUM(g.Value)       AS Total_GDP,
    ROUND(SUM(c.Consumption) / NULLIF(SUM(g.Value), 0), 6) AS Consumption_GDP_Ratio
FROM Consumption AS c
JOIN GDP         AS g
      ON c.Country = g.Country
     AND c.Year    = g.Year
GROUP BY c.Country
ORDER BY Consumption_GDP_Ratio DESC
LIMIT 10;


/* -------------------------------------------------------------------
5️. Correlation Between GDP Growth and Energy Production Growth
   Purpose: Pearson r per country ( +ve ⇒ growth moves together )
------------------------------------------------------------------- */
WITH GDP_Growth AS (
    SELECT 
        Country,
        Year,
        (Value - LAG(Value) OVER (PARTITION BY Country ORDER BY Year)) AS GDP_Change
    FROM GDP
),
Prod_Growth AS (
    SELECT 
        Country,
        Year,
        (SUM(Production) - LAG(SUM(Production)) OVER (PARTITION BY Country ORDER BY Year)) AS Prod_Change
    FROM Production
    GROUP BY Country, Year
)
SELECT 
    g.Country,
    ROUND(
        (
            COUNT(*) * SUM(g.GDP_Change * p.Prod_Change)
            - SUM(g.GDP_Change) * SUM(p.Prod_Change)
        )
        /
        NULLIF(SQRT(
            (COUNT(*) * SUM(POW(g.GDP_Change, 2)) - POW(SUM(g.GDP_Change), 2)) *
            (COUNT(*) * SUM(POW(p.Prod_Change, 2)) - POW(SUM(p.Prod_Change), 2))
        ), 0),
        4
    ) AS Correlation_GDP_Prod
FROM GDP_Growth AS g
JOIN Prod_Growth AS p
      ON g.Country = p.Country
     AND g.Year    = p.Year
GROUP BY g.Country
ORDER BY Correlation_GDP_Prod DESC;



/* ===================================================================
                          GLOBAL COMPARISONS
=================================================================== */

/* -------------------------------------------------------------------
1️. Top 10 Countries by Population (Latest Year) + Their Emissions
   Purpose: Rank countries by population (latest year) and compare
            their total emissions in the same year.
------------------------------------------------------------------- */
WITH LatestPop AS (
    SELECT MAX(Year) - 1 AS y FROM Population
),
Top10 AS (
    SELECT 
        p.Countries AS Country,
        p.Year,
        p.Value AS Population
    FROM Population AS p
    JOIN LatestPop AS L ON p.Year = L.y
    ORDER BY p.Value DESC
    LIMIT 10
),
Emis AS (
    SELECT 
        e.Country,
        e.Year,
        SUM(e.Emission) AS Total_Emission
    FROM Emission AS e
    JOIN LatestPop AS L ON e.Year = L.y
    GROUP BY e.Country, e.Year
)
SELECT 
    t.Country,
    t.Year,
    t.Population,
    COALESCE(e.Total_Emission, 0) AS Total_Emission
FROM Top10 AS t
LEFT JOIN Emis AS e
       ON t.Country = e.Country
ORDER BY t.Population DESC;


/* -------------------------------------------------------------------
2️. Global Share (%) of Emissions by Country
   Purpose: Show each country’s contribution to total global emissions.
------------------------------------------------------------------- */
SELECT 
    Country,
    SUM(Emission) AS Total_Emission,
    ROUND(
        SUM(Emission) * 100.0 / (SELECT SUM(Emission) FROM Emission),
        2
    ) AS Emission_Share_Percent
FROM Emission
GROUP BY Country
ORDER BY Emission_Share_Percent DESC;


/* -------------------------------------------------------------------
3️. Global Average GDP, Emission, and Population by Year
   Purpose: Track year-wise global averages across all countries.
------------------------------------------------------------------- */
SELECT 
    g.Year,
    ROUND(AVG(g.Value), 2) AS Avg_GDP,
    ROUND(AVG(e.Emission), 2) AS Avg_Emission,
    ROUND(AVG(p.Value), 2) AS Avg_Population
FROM GDP        AS g
JOIN Emission  AS e ON g.Country = e.Country AND g.Year = e.Year
JOIN Population AS p ON g.Country = p.Countries AND g.Year = p.Year
GROUP BY g.Year
ORDER BY g.Year;




    
    

    





