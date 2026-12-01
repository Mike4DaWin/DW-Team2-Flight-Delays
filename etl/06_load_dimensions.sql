-- 06_load_dimensions.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Loads the six dimensions from the calendar, the clean tables from 05, and two
-- hand-entered lookups (airline name history, state to Census region).
-- Every dimension gets its Unknown row as key 0, so no fact foreign key is NULL.
-- Run after 05_clean_transform.sql. Safe to rerun (empties the fact table; 07 reloads it).

USE flight_weather_dw;


-- Session settings: NO_AUTO_VALUE_ON_ZERO so the Unknown rows keep key 0; calendar range for dim_date
SET @saved_sql_mode = @@SESSION.sql_mode;
SET SESSION sql_mode = CONCAT_WS(',', NULLIF(@@SESSION.sql_mode, ''), 'NO_AUTO_VALUE_ON_ZERO');

SET @calendar_start = DATE('2026-01-01');
SET @calendar_end   = DATE('2026-12-31');


-- Empty the star and reset the keys, fact table first

DELETE FROM fact_flight_performance;
DELETE FROM dim_date;
DELETE FROM dim_time;
DELETE FROM dim_airline;
DELETE FROM dim_dest_airport;
DELETE FROM dim_weather;
DELETE FROM dim_cancel_reason;

ALTER TABLE fact_flight_performance AUTO_INCREMENT = 1;
ALTER TABLE dim_date AUTO_INCREMENT = 1;
ALTER TABLE dim_time AUTO_INCREMENT = 1;
ALTER TABLE dim_airline AUTO_INCREMENT = 1;
ALTER TABLE dim_dest_airport AUTO_INCREMENT = 1;
ALTER TABLE dim_weather AUTO_INCREMENT = 1;
ALTER TABLE dim_cancel_reason AUTO_INCREMENT = 1;


-- Date: one row per day of 2026, in date order (day_of_week 1 = Sunday)

INSERT INTO dim_date (date_key, calendar_date, calendar_year, calendar_quarter, calendar_month,
    month_name, day_of_month, day_of_week, day_name)
VALUES (0, NULL, NULL, NULL, NULL, 'Unknown', NULL, NULL, 'Unknown');

INSERT INTO dim_date (calendar_date, calendar_year, calendar_quarter, calendar_month,
    month_name, day_of_month, day_of_week, day_name)
WITH RECURSIVE calendar AS (
    SELECT @calendar_start AS d
    UNION ALL
    SELECT d + INTERVAL 1 DAY
    FROM calendar
    WHERE d < @calendar_end
)
SELECT d,
       YEAR(d),
       QUARTER(d),
       MONTH(d),
       MONTHNAME(d),
       DAY(d),
       DAYOFWEEK(d),
       DAYNAME(d)
FROM calendar
ORDER BY d;


-- Time: one row per minute, 24 hours x 60 minutes (two CTEs stay under the recursion limit)

INSERT INTO dim_time (time_key, hhmm, hour_of_day, minute_of_hour, part_of_day)
VALUES (0, NULL, NULL, NULL, 'Unknown');

INSERT INTO dim_time (hhmm, hour_of_day, minute_of_hour, part_of_day)
WITH RECURSIVE hours AS (
    SELECT 0 AS h
    UNION ALL
    SELECT h + 1
    FROM hours
    WHERE h < 23
),
minutes AS (
    SELECT 0 AS m
    UNION ALL
    SELECT m + 1
    FROM minutes
    WHERE m < 59
)
SELECT h * 100 + m,
       h,
       m,
       CASE WHEN h < 6  THEN 'Night'
            WHEN h < 12 THEN 'Morning'
            WHEN h < 18 THEN 'Afternoon'
            ELSE 'Evening'
       END
FROM hours
CROSS JOIN minutes
ORDER BY h, m;


-- Cancellation reason: the four BTS codes plus NONE; UNK is the Unknown row

INSERT INTO dim_cancel_reason (cancel_reason_key, cancel_code, cancel_description)
VALUES (0, 'UNK', 'Unknown');

INSERT INTO dim_cancel_reason (cancel_code, cancel_description)
VALUES
    ('A',    'Carrier'),
    ('B',    'Weather'),
    ('C',    'National Air System'),
    ('D',    'Security'),
    ('NONE', 'Not cancelled');


-- Airline: SCD Type 2 on airline_name, one ref row per name a code has carried
-- 1900-01-01 = in use before any warehouse data; end_date is the day before the next version
-- Later rename: close the current row (end_date, is_current = 0), insert the new name as current

DROP TABLE IF EXISTS ref_airline_name;

CREATE TABLE ref_airline_name (
    reporting_airline  VARCHAR(10)   NOT NULL,
    dot_airline_id     INT           NOT NULL,
    airline_name       VARCHAR(100)  NOT NULL,
    effective_date     DATE          NOT NULL,
    PRIMARY KEY (reporting_airline, effective_date)
);

INSERT INTO ref_airline_name (reporting_airline, dot_airline_id, airline_name, effective_date)
VALUES
    ('AA', 19805, 'American Airlines Inc.',       '1900-01-01'),
    ('AS', 19930, 'Alaska Airlines Inc.',         '1900-01-01'),
    ('B6', 20409, 'JetBlue Airways',              '1900-01-01'),
    ('DL', 19790, 'Delta Air Lines Inc.',         '1900-01-01'),
    ('F9', 20436, 'Frontier Airlines Inc.',       '1900-01-01'),
    ('MQ', 20398, 'American Eagle Airlines Inc.', '1900-01-01'),
    ('MQ', 20398, 'Envoy Air',                    '2014-04-15'),
    ('NK', 20416, 'Spirit Air Lines',             '1900-01-01'),
    ('OH', 20397, 'PSA Airlines Inc.',            '1900-01-01'),
    ('OO', 20304, 'SkyWest Airlines Inc.',        '1900-01-01'),
    ('UA', 19977, 'United Air Lines Inc.',        '1900-01-01'),
    ('WN', 19393, 'Southwest Airlines Co.',       '1900-01-01'),
    ('YX', 20452, 'Republic Airline',             '1900-01-01');

INSERT INTO dim_airline (airline_key, reporting_airline, dot_airline_id, airline_name,
    effective_date, end_date, is_current)
VALUES (0, NULL, NULL, 'Unknown', '1900-01-01', '9999-12-31', 1);

INSERT INTO dim_airline (reporting_airline, dot_airline_id, airline_name,
    effective_date, end_date, is_current)
SELECT r.reporting_airline,
       r.dot_airline_id,
       r.airline_name,
       r.effective_date,
       COALESCE(DATE_SUB(LEAD(r.effective_date) OVER w, INTERVAL 1 DAY), DATE('9999-12-31')),
       CASE WHEN LEAD(r.effective_date) OVER w IS NULL THEN 1 ELSE 0 END
FROM ref_airline_name r
WINDOW w AS (PARTITION BY r.reporting_airline ORDER BY r.effective_date)
ORDER BY r.reporting_airline, r.effective_date;


-- Destination airport: one row per destination, region from ref_state_region
-- PR and VI are not in a Census region, so they are 'Territory'

DROP TABLE IF EXISTS ref_state_region;

CREATE TABLE ref_state_region (
    state_code  CHAR(2)      NOT NULL,
    region      VARCHAR(20)  NOT NULL,
    PRIMARY KEY (state_code)
);

INSERT INTO ref_state_region (state_code, region)
VALUES
    ('CT', 'Northeast'), ('ME', 'Northeast'), ('MA', 'Northeast'), ('NH', 'Northeast'),
    ('RI', 'Northeast'), ('VT', 'Northeast'), ('NJ', 'Northeast'), ('NY', 'Northeast'),
    ('PA', 'Northeast'),
    ('IL', 'Midwest'), ('IN', 'Midwest'), ('MI', 'Midwest'), ('OH', 'Midwest'),
    ('WI', 'Midwest'), ('IA', 'Midwest'), ('KS', 'Midwest'), ('MN', 'Midwest'),
    ('MO', 'Midwest'), ('NE', 'Midwest'), ('ND', 'Midwest'), ('SD', 'Midwest'),
    ('DE', 'South'), ('DC', 'South'), ('FL', 'South'), ('GA', 'South'),
    ('MD', 'South'), ('NC', 'South'), ('SC', 'South'), ('VA', 'South'),
    ('WV', 'South'), ('AL', 'South'), ('KY', 'South'), ('MS', 'South'),
    ('TN', 'South'), ('AR', 'South'), ('LA', 'South'), ('OK', 'South'),
    ('TX', 'South'),
    ('AZ', 'West'), ('CO', 'West'), ('ID', 'West'), ('MT', 'West'),
    ('NV', 'West'), ('NM', 'West'), ('UT', 'West'), ('WY', 'West'),
    ('AK', 'West'), ('CA', 'West'), ('HI', 'West'), ('OR', 'West'),
    ('WA', 'West'),
    ('PR', 'Territory'), ('VI', 'Territory');

INSERT INTO dim_dest_airport (dest_airport_key, airport_code, dot_airport_id, city_market_id,
    city_name, state_code, state_name, region, distance_km)
VALUES (0, NULL, NULL, NULL, 'Unknown', NULL, 'Unknown', 'Unknown', NULL);

INSERT INTO dim_dest_airport (airport_code, dot_airport_id, city_market_id,
    city_name, state_code, state_name, region, distance_km)
SELECT s.dest,
       s.dest_airport_id,
       s.dest_city_market_id,
       s.dest_city_name,
       s.dest_state,
       s.dest_state_name,
       COALESCE(g.region, 'Unknown'),
       s.distance_km
FROM (SELECT DISTINCT dest, dest_airport_id, dest_city_market_id, dest_city_name,
             dest_state, dest_state_name, distance_km
      FROM stg_bts_atl) s
LEFT JOIN ref_state_region g
    ON g.state_code = s.dest_state
ORDER BY s.dest;


-- Weather: one row per clean FM-15 report; the Unknown row's NULL inclement_flag is neither group

INSERT INTO dim_weather (weather_key, station_id, observation_at, temperature_c,
    precipitation_mm, precip_is_trace, visibility_km, wind_speed_kmh, wind_gust_kmh,
    weather_condition, inclement_flag, inclement_reason)
VALUES (0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Unknown', NULL, 'Unknown');

INSERT INTO dim_weather (station_id, observation_at, temperature_c, precipitation_mm,
    precip_is_trace, visibility_km, wind_speed_kmh, wind_gust_kmh,
    weather_condition, inclement_flag, inclement_reason)
SELECT n.station_id,
       n.observation_at,
       n.temperature_c,
       n.precipitation_mm,
       n.precip_is_trace,
       n.visibility_km,
       n.wind_speed_kmh,
       n.wind_gust_kmh,
       n.weather_condition,
       n.inclement_flag,
       n.inclement_reason
FROM stg_noaa_fm15 n
ORDER BY n.station_id, n.observation_at;


-- Verify the dimensions

-- Check 1: row counts, with exactly one Unknown row (key 0) in each dimension
SELECT t.dimension,
       t.total_rows,
       t.unknown_rows,
       t.expected_rows,
       CASE WHEN t.total_rows = t.expected_rows AND t.unknown_rows = 1
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM (SELECT 'dim_date' AS dimension, COUNT(*) AS total_rows,
             SUM(CASE WHEN date_key = 0 THEN 1 ELSE 0 END) AS unknown_rows, 366 AS expected_rows
      FROM dim_date
      UNION ALL
      SELECT 'dim_time', COUNT(*), SUM(CASE WHEN time_key = 0 THEN 1 ELSE 0 END), 1441
      FROM dim_time
      UNION ALL
      SELECT 'dim_airline', COUNT(*), SUM(CASE WHEN airline_key = 0 THEN 1 ELSE 0 END), 14
      FROM dim_airline
      UNION ALL
      SELECT 'dim_dest_airport', COUNT(*), SUM(CASE WHEN dest_airport_key = 0 THEN 1 ELSE 0 END), 142
      FROM dim_dest_airport
      UNION ALL
      SELECT 'dim_weather', COUNT(*), SUM(CASE WHEN weather_key = 0 THEN 1 ELSE 0 END), 737
      FROM dim_weather
      UNION ALL
      SELECT 'dim_cancel_reason', COUNT(*), SUM(CASE WHEN cancel_reason_key = 0 THEN 1 ELSE 0 END), 6
      FROM dim_cancel_reason) t;

-- Check 2: every clean flight finds its date, time and cancel code
SELECT SUM(CASE WHEN d.date_key IS NULL THEN 1 ELSE 0 END) AS missing_dates,
       SUM(CASE WHEN t.time_key IS NULL THEN 1 ELSE 0 END) AS missing_times,
       SUM(CASE WHEN c.cancel_reason_key IS NULL THEN 1 ELSE 0 END) AS missing_cancel_codes,
       CASE WHEN SUM(CASE WHEN d.date_key IS NULL OR t.time_key IS NULL OR c.cancel_reason_key IS NULL THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_atl s
LEFT JOIN dim_date d
    ON d.calendar_date = s.flight_date
LEFT JOIN dim_time t
    ON t.hhmm = s.scheduled_hhmm
LEFT JOIN dim_cancel_reason c
    ON c.cancel_code = s.cancel_code;

-- Check 3: SCD Type 2, one current row per carrier and no overlapping versions
SELECT (SELECT COUNT(*)
        FROM (SELECT reporting_airline
              FROM dim_airline
              WHERE airline_key <> 0
              GROUP BY reporting_airline
              HAVING SUM(is_current) <> 1) x) AS carriers_without_one_current,
       (SELECT COUNT(*)
        FROM dim_airline a
        JOIN dim_airline b
            ON b.reporting_airline = a.reporting_airline
            AND b.airline_key <> a.airline_key
            AND b.effective_date <= a.end_date
            AND b.end_date >= a.effective_date) AS overlapping_pairs,
       CASE WHEN (SELECT COUNT(*)
                  FROM (SELECT reporting_airline
                        FROM dim_airline
                        WHERE airline_key <> 0
                        GROUP BY reporting_airline
                        HAVING SUM(is_current) <> 1) x) = 0
                 AND (SELECT COUNT(*)
                      FROM dim_airline a
                      JOIN dim_airline b
                          ON b.reporting_airline = a.reporting_airline
                          AND b.airline_key <> a.airline_key
                          AND b.effective_date <= a.end_date
                          AND b.end_date >= a.effective_date) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result;

-- Check 4: SCD example, MQ American Eagle Airlines -> Envoy Air
SELECT airline_key,
       reporting_airline,
       airline_name,
       effective_date,
       end_date,
       is_current
FROM dim_airline
WHERE reporting_airline = 'MQ'
ORDER BY effective_date;

-- Check 5: each flight matches exactly one airline version, with the same DOT ID
SELECT COUNT(*) AS flights,
       SUM(CASE WHEN v.versions <> 1 THEN 1 ELSE 0 END) AS not_one_version,
       SUM(CASE WHEN v.id_mismatches > 0 THEN 1 ELSE 0 END) AS dot_id_mismatches,
       CASE WHEN SUM(CASE WHEN v.versions <> 1 OR v.id_mismatches > 0 THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM (SELECT s.source_flight_id,
             COUNT(a.airline_key) AS versions,
             SUM(CASE WHEN a.dot_airline_id <> s.dot_airline_id THEN 1 ELSE 0 END) AS id_mismatches
      FROM stg_bts_atl s
      LEFT JOIN dim_airline a
          ON a.reporting_airline = s.reporting_airline
          AND s.flight_date BETWEEN a.effective_date AND a.end_date
      GROUP BY s.source_flight_id) v;

-- Check 6: destinations by Census region (none 'Unknown')
SELECT region,
       COUNT(*) AS airports
FROM dim_dest_airport
WHERE dest_airport_key <> 0
GROUP BY region
ORDER BY airports DESC;

-- Check 7: dim_weather matches stg_noaa_fm15 row for row
SELECT COUNT(*) AS reports,
       SUM(CASE WHEN w.weather_key IS NOT NULL THEN 1 ELSE 0 END) AS loaded,
       SUM(CASE WHEN w.inclement_flag = 1 THEN 1 ELSE 0 END) AS inclement,
       CASE WHEN SUM(CASE WHEN w.weather_key IS NOT NULL THEN 1 ELSE 0 END) = COUNT(*)
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_noaa_fm15 n
LEFT JOIN dim_weather w
    ON w.station_id = n.station_id
    AND w.observation_at = n.observation_at;


-- Check 8: Airport -> City -> State -> Region, each city in one state and each state in one region
SELECT (SELECT COUNT(*)
        FROM (SELECT city_name
              FROM dim_dest_airport
              WHERE dest_airport_key <> 0
              GROUP BY city_name
              HAVING COUNT(DISTINCT state_code) > 1) x) AS cities_in_two_states,
       (SELECT COUNT(*)
        FROM (SELECT state_code
              FROM dim_dest_airport
              WHERE dest_airport_key <> 0
              GROUP BY state_code
              HAVING COUNT(DISTINCT region) > 1) y) AS states_in_two_regions,
       (SELECT COUNT(DISTINCT city_name)
        FROM dim_dest_airport
        WHERE dest_airport_key <> 0) AS cities;

-- Restore the session sql_mode
SET SESSION sql_mode = @saved_sql_mode;
