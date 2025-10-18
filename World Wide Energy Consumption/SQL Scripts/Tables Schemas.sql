/* -------------------------------------------------------------------
    DATABASE: ENERGYDB2
    Description: This database stores global energy, emission, GDP,
                   production, consumption, and population data
                   categorized by country and year.
------------------------------------------------------------------- */

-- Create Database and Use It
CREATE DATABASE ENERGYDB2;
USE ENERGYDB2;

---------------------------------------------------------------------
-- 1️. COUNTRY TABLE
-- Stores unique country identifiers and names.
---------------------------------------------------------------------
CREATE TABLE Country (
    Country VARCHAR(100) UNIQUE,
    CID VARCHAR(10) PRIMARY KEY
);

-- Preview Data
SELECT * FROM Country;


---------------------------------------------------------------------
-- 2️. EMISSION TABLE
-- Contains emission data by country, energy type, and year.
---------------------------------------------------------------------
CREATE TABLE Emission (
    Country VARCHAR(100),
    Energy_Type VARCHAR(50),
    Year INT,
    Emission INT,
    Per_Capita_Emission DOUBLE,
    FOREIGN KEY (Country) REFERENCES Country(Country)
);

-- Verify Record Count
SELECT COUNT(*) AS Total_Emissions FROM Emission;


---------------------------------------------------------------------
-- 3️. POPULATION TABLE
-- Holds yearly population data for each country.
---------------------------------------------------------------------
CREATE TABLE Population (
    Country VARCHAR(100),
    Year INT,
    Value DOUBLE,
    FOREIGN KEY (Country) REFERENCES Country(Country)
);

-- Verify Record Count
SELECT COUNT(*) AS Total_Population FROM Population;


---------------------------------------------------------------------
-- 4️. PRODUCTION TABLE
-- Stores annual energy production data for each country.
---------------------------------------------------------------------
CREATE TABLE Production (
    Country VARCHAR(100),
    Energy VARCHAR(50),
    Year INT,
    Production INT,
    FOREIGN KEY (Country) REFERENCES Country(Country)
);

-- Preview Data
SELECT * FROM Production;


---------------------------------------------------------------------
-- 5️. GDP TABLE
-- Contains GDP values by country and year.
---------------------------------------------------------------------
CREATE TABLE GDP (
    Country VARCHAR(100),
    Year INT,
    Value DOUBLE,
    FOREIGN KEY (Country) REFERENCES Country(Country)
);

-- Verify Record Count
SELECT COUNT(*) AS Total_GDP_Records FROM GDP;


---------------------------------------------------------------------
-- 6️. CONSUMPTION TABLE
-- Records annual energy consumption by country and energy type.
---------------------------------------------------------------------
CREATE TABLE Consumption (
    Country VARCHAR(100),
    Energy VARCHAR(50),
    Year INT,
    Consumption INT,
    FOREIGN KEY (Country) REFERENCES Country(Country)
);

-- Preview Data
SELECT * FROM Consumption;
