-- 02_load_staging.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Loads the BTS and NOAA CSVs into staging, then checks the row counts.
-- Run after 01_staging_ddl.sql, from Terminal in the repository root (reads data/).

USE flight_weather_dw;

TRUNCATE TABLE stg_bts_flights;
TRUNCATE TABLE stg_noaa_weather;


-- Load BTS
-- CHANGE THE PATH IF NEEDED TO WHERE DATA IS
LOAD DATA LOCAL INFILE 'data/On_Time_Reporting_Carrier_On_Time_Performance_(1987_present)_2026_1.csv'
INTO TABLE stg_bts_flights
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;


-- Load NOAA
-- CHANGE THE PATH IF NEEDED TO WHERE DATA IS
LOAD DATA LOCAL INFILE 'data/LCD_USW00013874_2026.csv'
INTO TABLE stg_noaa_weather
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;


-- Post-load checks

-- Check 1: row counts
SELECT 'stg_bts_flights' AS staging_table,
       COUNT(*) AS row_count
FROM stg_bts_flights
UNION ALL
SELECT 'stg_noaa_weather',
       COUNT(*)
FROM stg_noaa_weather;

-- Check 2: trailing_blank is empty on every BTS row
SELECT SUM(CASE WHEN trailing_blank <> '' THEN 1 ELSE 0 END) AS non_empty_trailing,
       CASE WHEN SUM(CASE WHEN trailing_blank <> '' THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_flights;

-- Check 3: ATL departures
SELECT COUNT(*) AS atl_departures,
       CASE WHEN COUNT(*) = 24595
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_flights
WHERE origin = 'ATL';

-- Check 4: one NOAA station
SELECT station,
       COUNT(*) AS rows_loaded
FROM stg_noaa_weather
GROUP BY station;

-- Check 5: January hourly reports
SELECT COUNT(*) AS jan_hourly_reports
FROM stg_noaa_weather
WHERE report_type = 'FM-15'
    AND date LIKE '2026-01%';
