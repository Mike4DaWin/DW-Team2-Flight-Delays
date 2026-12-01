-- 04_star_schema_ddl.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Star schema with six dimensions, one fact table, a reject log, and two views for Power BI.
-- Tables only, no rows are loaded.
-- Grain: one row per scheduled flight departing ATL on a given date.
-- Fact date and time keys are the scheduled departure (ATL local time). Weather is observed at ATL.
-- Key 0 in every dimension is the Unknown row, so no fact foreign key is NULL.
-- Run after 03_crosswalk.sql, or on its own on an empty MySQL 8 server.

CREATE DATABASE IF NOT EXISTS flight_weather_dw;

USE flight_weather_dw;

-- Drop the fact table first, since it holds the foreign keys
DROP TABLE IF EXISTS fact_flight_performance;
DROP TABLE IF EXISTS etl_reject;
DROP TABLE IF EXISTS ref_reject_reason;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_time;
DROP TABLE IF EXISTS dim_airline;
DROP TABLE IF EXISTS dim_dest_airport;
DROP TABLE IF EXISTS dim_weather;
DROP TABLE IF EXISTS dim_cancel_reason;

-- Date: Day -> Month -> Quarter -> Year, one row per calendar day
CREATE TABLE dim_date (
  date_key INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  calendar_date DATE NULL UNIQUE, -- natural key
  calendar_year SMALLINT NULL,
  calendar_quarter TINYINT NULL,
  calendar_month TINYINT NULL,
  month_name VARCHAR(9) NOT NULL,
  day_of_month TINYINT NULL,
  day_of_week TINYINT NULL,
  day_name VARCHAR(9) NOT NULL
);

-- Time: Minute -> Hour -> Part of Day, one row per minute
CREATE TABLE dim_time (
  time_key SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  hhmm SMALLINT UNSIGNED NULL UNIQUE, -- natural key, BTS hhmm 0000..2359
  hour_of_day TINYINT UNSIGNED NULL,
  minute_of_hour TINYINT UNSIGNED NULL,
  part_of_day VARCHAR(9) NOT NULL, -- Night 00-05, Morning 06-11, Afternoon 12-17, Evening 18-23
  INDEX idx_time_hour (hour_of_day),
  CONSTRAINT chk_time_hour CHECK (hour_of_day BETWEEN 0 AND 23),
  CONSTRAINT chk_time_minute CHECK (minute_of_hour BETWEEN 0 AND 59),
  CONSTRAINT chk_time_part CHECK (part_of_day IN ('Night', 'Morning', 'Afternoon', 'Evening', 'Unknown'))
);

-- Airline: Carrier, SCD Type 2 on airline_name (names entered by hand, BTS has codes only)
CREATE TABLE dim_airline (
  airline_key SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  reporting_airline VARCHAR(10) NULL, -- natural key
  dot_airline_id INT NULL,
  airline_name VARCHAR(100) NOT NULL,
  effective_date DATE NOT NULL,
  end_date DATE NOT NULL, -- 9999-12-31 while current
  is_current TINYINT(1) NOT NULL,
  UNIQUE KEY uq_airline_version (reporting_airline, effective_date),
  CONSTRAINT chk_airline_current CHECK (is_current IN (0,1)),
  CONSTRAINT chk_airline_dates CHECK (end_date >= effective_date)
);

-- Destination airport: Airport -> City -> State -> Region (city_name includes its state)
CREATE TABLE dim_dest_airport (
  dest_airport_key SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  airport_code CHAR(3) NULL UNIQUE, -- natural key
  dot_airport_id INT NULL,
  city_market_id INT NULL, -- BTS CityMarketID, not a hierarchy level
  city_name VARCHAR(100) NOT NULL, -- BTS "City, ST" label
  state_code CHAR(2) NULL,
  state_name VARCHAR(50) NOT NULL,
  region VARCHAR(20) NOT NULL, -- U.S. Census region
  distance_km DECIMAL(7,1) NULL -- from ATL, the same on every flight to this airport
);

-- Weather at ATL: Hourly Observation -> ALL, one row per FM-15 report (no Day level, dates use dim_date)
CREATE TABLE dim_weather (
  weather_key INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  station_id VARCHAR(11) NULL, -- natural key with observation_at; USW00013874 = ATL
  observation_at DATETIME NULL, -- LST, equals ATL local time in January
  temperature_c DECIMAL(5,1) NULL,
  precipitation_mm DECIMAL(6,2) NULL,
  precip_is_trace TINYINT(1) NULL,
  visibility_km DECIMAL(6,3) NULL,
  wind_speed_kmh DECIMAL(5,1) NULL,
  wind_gust_kmh DECIMAL(5,1) NULL,
  weather_condition VARCHAR(100) NULL,
  inclement_flag TINYINT(1) NULL, -- NULL only on the Unknown row
  inclement_reason VARCHAR(100) NULL,
  UNIQUE KEY uq_station_observation (station_id, observation_at),
  CONSTRAINT chk_weather_trace CHECK (precip_is_trace IN (0,1)),
  CONSTRAINT chk_weather_inclement CHECK (inclement_flag IN (0,1))
);

-- Cancellation reason: A, B, C, D, NONE (Not cancelled); the Unknown row (UNK) also covers a cancellation with no code
CREATE TABLE dim_cancel_reason (
  cancel_reason_key TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  cancel_code VARCHAR(4) NOT NULL, -- natural key
  cancel_description VARCHAR(50) NOT NULL,
  UNIQUE KEY uq_cancel_code (cancel_code)
);

-- Reject log: source rows = loaded rows + rejected rows
CREATE TABLE ref_reject_reason (
  reason_code VARCHAR(20) NOT NULL PRIMARY KEY,
  description VARCHAR(255) NOT NULL
);

CREATE TABLE etl_reject (
  reject_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  source_table VARCHAR(64) NOT NULL,
  source_row_id VARCHAR(150) NOT NULL, -- source_flight_id, or station|observation time
  reason_code VARCHAR(20) NOT NULL,
  detail VARCHAR(255) NULL,
  INDEX idx_reject_table (source_table),
  CONSTRAINT fk_reject_reason FOREIGN KEY (reason_code) REFERENCES ref_reject_reason(reason_code)
);

-- Fact: one row per scheduled ATL departure
CREATE TABLE fact_flight_performance (
  flight_key BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  sched_dep_date_key INT NOT NULL, -- scheduled departure date
  sched_dep_time_key SMALLINT UNSIGNED NOT NULL, -- scheduled departure time (CRSDepTime)
  airline_key SMALLINT UNSIGNED NOT NULL,
  dest_airport_key SMALLINT UNSIGNED NOT NULL,
  origin_weather_key INT NOT NULL, -- ATL report at or before scheduled departure; 0 = none within 120 minutes
  cancel_reason_key TINYINT UNSIGNED NOT NULL,
  source_flight_id VARCHAR(64) NOT NULL, -- degenerate: date|carrier|flight|origin|dest|scheduled time
  flight_number VARCHAR(10) NOT NULL, -- degenerate
  tail_number VARCHAR(10) NULL, -- degenerate
  departure_delay_minutes DECIMAL(7,2) NULL, -- early departures = 0
  arrival_delay_minutes DECIMAL(7,2) NULL,
  carrier_delay_minutes DECIMAL(7,2) NULL, -- delay causes: NULL = not attributed, not 0
  weather_delay_minutes DECIMAL(7,2) NULL,
  nas_delay_minutes DECIMAL(7,2) NULL,
  security_delay_minutes DECIMAL(7,2) NULL,
  late_aircraft_delay_minutes DECIMAL(7,2) NULL,
  taxi_out_minutes DECIMAL(7,2) NULL,
  cancelled TINYINT(1) NOT NULL DEFAULT 0, -- additive 0/1 counter; cancel_reason_key says why
  diverted TINYINT(1) NOT NULL DEFAULT 0,
  flight_count TINYINT UNSIGNED NOT NULL DEFAULT 1,
  UNIQUE KEY uq_fact_grain (sched_dep_date_key, sched_dep_time_key, airline_key, flight_number, dest_airport_key), -- also indexes the date key
  UNIQUE KEY uq_source_flight (source_flight_id),
  INDEX idx_fact_sched_dep_time (sched_dep_time_key), -- one index per dimension key: star joins and orphan checks
  INDEX idx_fact_airline (airline_key),
  INDEX idx_fact_dest_airport (dest_airport_key),
  INDEX idx_fact_origin_weather (origin_weather_key),
  INDEX idx_fact_cancel_reason (cancel_reason_key),
  CONSTRAINT fk_fact_sched_dep_date FOREIGN KEY (sched_dep_date_key) REFERENCES dim_date(date_key),
  CONSTRAINT fk_fact_sched_dep_time FOREIGN KEY (sched_dep_time_key) REFERENCES dim_time(time_key),
  CONSTRAINT fk_fact_airline FOREIGN KEY (airline_key) REFERENCES dim_airline(airline_key),
  CONSTRAINT fk_fact_dest_airport FOREIGN KEY (dest_airport_key) REFERENCES dim_dest_airport(dest_airport_key),
  CONSTRAINT fk_fact_origin_weather FOREIGN KEY (origin_weather_key) REFERENCES dim_weather(weather_key),
  CONSTRAINT fk_fact_cancel_reason FOREIGN KEY (cancel_reason_key) REFERENCES dim_cancel_reason(cancel_reason_key),
  CONSTRAINT chk_cancelled CHECK (cancelled IN (0,1)),
  CONSTRAINT chk_diverted CHECK (diverted IN (0,1))
);

-- Power BI: one row per flight
CREATE OR REPLACE VIEW vw_pbi_flight_performance AS
SELECT f.flight_key, f.source_flight_id, d.calendar_date,
       d.calendar_year, d.calendar_quarter, d.calendar_month,
       d.month_name, d.day_name,
       TIMESTAMP(d.calendar_date, MAKETIME(t.hour_of_day, t.minute_of_hour, 0)) AS scheduled_departure_at,
       t.hour_of_day AS scheduled_departure_hour, t.part_of_day,
       a.reporting_airline, a.airline_name,
       ap.airport_code AS destination, ap.city_name AS destination_city,
       ap.state_code AS destination_state, ap.region AS destination_region,
       ap.distance_km, f.flight_number,
       f.departure_delay_minutes, f.arrival_delay_minutes,
       f.carrier_delay_minutes, f.weather_delay_minutes,
       f.nas_delay_minutes, f.security_delay_minutes,
       f.late_aircraft_delay_minutes,
       f.cancelled, c.cancel_code, c.cancel_description,
       f.diverted, f.flight_count,
       w.observation_at AS atl_weather_observation_at,
       w.temperature_c, w.precipitation_mm, w.visibility_km,
       w.wind_speed_kmh, w.weather_condition, w.inclement_flag
FROM fact_flight_performance f
JOIN dim_date d ON d.date_key = f.sched_dep_date_key
JOIN dim_time t ON t.time_key = f.sched_dep_time_key
JOIN dim_airline a ON a.airline_key = f.airline_key
JOIN dim_dest_airport ap ON ap.dest_airport_key = f.dest_airport_key
JOIN dim_cancel_reason c ON c.cancel_reason_key = f.cancel_reason_key
JOIN dim_weather w ON w.weather_key = f.origin_weather_key;

-- Power BI: one row per day and carrier
CREATE OR REPLACE VIEW vw_pbi_daily_delays AS
SELECT d.calendar_date, a.reporting_airline,
       COUNT(*) AS scheduled_flights,
       SUM(CASE WHEN f.departure_delay_minutes >= 15 THEN 1 ELSE 0 END) AS delayed_15_plus,
       SUM(f.cancelled) AS cancelled_flights,
       AVG(CASE WHEN f.cancelled = 0 THEN f.departure_delay_minutes END) AS avg_departure_delay_minutes
FROM fact_flight_performance f
JOIN dim_date d ON d.date_key = f.sched_dep_date_key
JOIN dim_airline a ON a.airline_key = f.airline_key
GROUP BY d.calendar_date, a.reporting_airline;

-- Check 1: six dimensions and one fact table
SELECT COUNT(*) AS star_tables,
       CASE WHEN COUNT(*) = 7 THEN 'PASS' ELSE 'FAIL' END AS result
FROM information_schema.tables
WHERE table_schema = 'flight_weather_dw'
  AND table_type = 'BASE TABLE'
  AND (table_name LIKE 'dim\_%' OR table_name LIKE 'fact\_%');

-- Check 2: six foreign keys on the fact table
SELECT COUNT(*) AS fact_foreign_keys,
       CASE WHEN COUNT(*) = 6 THEN 'PASS' ELSE 'FAIL' END AS result
FROM information_schema.referential_constraints
WHERE constraint_schema = 'flight_weather_dw'
  AND table_name = 'fact_flight_performance';
