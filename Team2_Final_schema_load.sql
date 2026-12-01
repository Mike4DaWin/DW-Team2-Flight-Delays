-- Team2_Final_schema_load.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Builds and loads the whole warehouse: etl/01 to etl/08 in run order, each with its own checks.
-- Run from Terminal in the repository root, with data/ unzipped:
--   mysql --local-infile=1 -u root -p --table < Team2_Final_schema_load.sql
-- Safe to rerun. Needs MySQL 8.0.14+.

SET GLOBAL local_infile = 1;


-- ============================================================
-- etl/01_staging_ddl.sql
-- ============================================================

-- 01_staging_ddl.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Creates the database and two all-VARCHAR staging tables for the raw CSVs.
-- Column names are the CSV headers in snake_case, in the same order.

CREATE DATABASE IF NOT EXISTS flight_weather_dw;

USE flight_weather_dw;


-- BTS staging table: 109 CSV columns + trailing_blank

DROP TABLE IF EXISTS stg_bts_flights;

CREATE TABLE stg_bts_flights (
    year                                VARCHAR(100),
    quarter                             VARCHAR(100),
    month                               VARCHAR(100),
    day_of_month                        VARCHAR(100),
    day_of_week                         VARCHAR(100),
    flight_date                         VARCHAR(100),
    reporting_airline                   VARCHAR(100),
    dot_id_reporting_airline            VARCHAR(100),
    iata_code_reporting_airline         VARCHAR(100),
    tail_number                         VARCHAR(100),
    flight_number_reporting_airline     VARCHAR(100),
    origin_airport_id                   VARCHAR(100),
    origin_airport_seq_id               VARCHAR(100),
    origin_city_market_id               VARCHAR(100),
    origin                              VARCHAR(100),
    origin_city_name                    VARCHAR(100),
    origin_state                        VARCHAR(100),
    origin_state_fips                   VARCHAR(100),
    origin_state_name                   VARCHAR(100),
    origin_wac                          VARCHAR(100),
    dest_airport_id                     VARCHAR(100),
    dest_airport_seq_id                 VARCHAR(100),
    dest_city_market_id                 VARCHAR(100),
    dest                                VARCHAR(100),
    dest_city_name                      VARCHAR(100),
    dest_state                          VARCHAR(100),
    dest_state_fips                     VARCHAR(100),
    dest_state_name                     VARCHAR(100),
    dest_wac                            VARCHAR(100),
    crs_dep_time                        VARCHAR(100),
    dep_time                            VARCHAR(100),
    dep_delay                           VARCHAR(100),
    dep_delay_minutes                   VARCHAR(100),
    dep_del15                           VARCHAR(100),
    departure_delay_groups              VARCHAR(100),
    dep_time_blk                        VARCHAR(100),
    taxi_out                            VARCHAR(100),
    wheels_off                          VARCHAR(100),
    wheels_on                           VARCHAR(100),
    taxi_in                             VARCHAR(100),
    crs_arr_time                        VARCHAR(100),
    arr_time                            VARCHAR(100),
    arr_delay                           VARCHAR(100),
    arr_delay_minutes                   VARCHAR(100),
    arr_del15                           VARCHAR(100),
    arrival_delay_groups                VARCHAR(100),
    arr_time_blk                        VARCHAR(100),
    cancelled                           VARCHAR(100),
    cancellation_code                   VARCHAR(100),
    diverted                            VARCHAR(100),
    crs_elapsed_time                    VARCHAR(100),
    actual_elapsed_time                 VARCHAR(100),
    air_time                            VARCHAR(100),
    flights                             VARCHAR(100),
    distance                            VARCHAR(100),
    distance_group                      VARCHAR(100),
    carrier_delay                       VARCHAR(100),
    weather_delay                       VARCHAR(100),
    nas_delay                           VARCHAR(100),
    security_delay                      VARCHAR(100),
    late_aircraft_delay                 VARCHAR(100),
    first_dep_time                      VARCHAR(100),
    total_add_g_time                    VARCHAR(100),
    longest_add_g_time                  VARCHAR(100),
    div_airport_landings                VARCHAR(100),
    div_reached_dest                    VARCHAR(100),
    div_actual_elapsed_time             VARCHAR(100),
    div_arr_delay                       VARCHAR(100),
    div_distance                        VARCHAR(100),
    div1_airport                        VARCHAR(100),
    div1_airport_id                     VARCHAR(100),
    div1_airport_seq_id                 VARCHAR(100),
    div1_wheels_on                      VARCHAR(100),
    div1_total_g_time                   VARCHAR(100),
    div1_longest_g_time                 VARCHAR(100),
    div1_wheels_off                     VARCHAR(100),
    div1_tail_num                       VARCHAR(100),
    div2_airport                        VARCHAR(100),
    div2_airport_id                     VARCHAR(100),
    div2_airport_seq_id                 VARCHAR(100),
    div2_wheels_on                      VARCHAR(100),
    div2_total_g_time                   VARCHAR(100),
    div2_longest_g_time                 VARCHAR(100),
    div2_wheels_off                     VARCHAR(100),
    div2_tail_num                       VARCHAR(100),
    div3_airport                        VARCHAR(100),
    div3_airport_id                     VARCHAR(100),
    div3_airport_seq_id                 VARCHAR(100),
    div3_wheels_on                      VARCHAR(100),
    div3_total_g_time                   VARCHAR(100),
    div3_longest_g_time                 VARCHAR(100),
    div3_wheels_off                     VARCHAR(100),
    div3_tail_num                       VARCHAR(100),
    div4_airport                        VARCHAR(100),
    div4_airport_id                     VARCHAR(100),
    div4_airport_seq_id                 VARCHAR(100),
    div4_wheels_on                      VARCHAR(100),
    div4_total_g_time                   VARCHAR(100),
    div4_longest_g_time                 VARCHAR(100),
    div4_wheels_off                     VARCHAR(100),
    div4_tail_num                       VARCHAR(100),
    div5_airport                        VARCHAR(100),
    div5_airport_id                     VARCHAR(100),
    div5_airport_seq_id                 VARCHAR(100),
    div5_wheels_on                      VARCHAR(100),
    div5_total_g_time                   VARCHAR(100),
    div5_longest_g_time                 VARCHAR(100),
    div5_wheels_off                     VARCHAR(100),
    div5_tail_num                       VARCHAR(100),
    trailing_blank                      VARCHAR(10)  -- absorbs the trailing comma
);


-- NOAA staging table: 125 CSV columns

DROP TABLE IF EXISTS stg_noaa_weather;

CREATE TABLE stg_noaa_weather (
    station                                             VARCHAR(100),
    date                                                VARCHAR(100),
    latitude                                            VARCHAR(100),
    longitude                                           VARCHAR(100),
    elevation                                           VARCHAR(100),
    name                                                VARCHAR(255),
    report_type                                         VARCHAR(100),
    source                                              VARCHAR(100),
    hourly_altimeter_setting                            VARCHAR(100),
    hourly_dew_point_temperature                        VARCHAR(100),
    hourly_dry_bulb_temperature                         VARCHAR(100),
    hourly_precipitation                                VARCHAR(100),
    hourly_present_weather_type                         VARCHAR(255),
    hourly_pressure_change                              VARCHAR(100),
    hourly_pressure_tendency                            VARCHAR(100),
    hourly_relative_humidity                            VARCHAR(100),
    hourly_sky_conditions                               VARCHAR(100),
    hourly_sea_level_pressure                           VARCHAR(100),
    hourly_station_pressure                             VARCHAR(100),
    hourly_visibility                                   VARCHAR(100),
    hourly_wet_bulb_temperature                         VARCHAR(100),
    hourly_wind_direction                               VARCHAR(100),
    hourly_wind_gust_speed                              VARCHAR(100),
    hourly_wind_speed                                   VARCHAR(100),
    sunrise                                             VARCHAR(100),
    sunset                                              VARCHAR(100),
    daily_average_dew_point_temperature                 VARCHAR(100),
    daily_average_dry_bulb_temperature                  VARCHAR(100),
    daily_average_relative_humidity                     VARCHAR(100),
    daily_average_sea_level_pressure                    VARCHAR(100),
    daily_average_station_pressure                      VARCHAR(100),
    daily_average_wet_bulb_temperature                  VARCHAR(100),
    daily_average_wind_speed                            VARCHAR(100),
    daily_cooling_degree_days                           VARCHAR(100),
    daily_departure_from_normal_average_temperature     VARCHAR(100),
    daily_heating_degree_days                           VARCHAR(100),
    daily_maximum_dry_bulb_temperature                  VARCHAR(100),
    daily_minimum_dry_bulb_temperature                  VARCHAR(100),
    daily_peak_wind_direction                           VARCHAR(100),
    daily_peak_wind_speed                               VARCHAR(100),
    daily_precipitation                                 VARCHAR(100),
    daily_snow_depth                                    VARCHAR(100),
    daily_snowfall                                      VARCHAR(100),
    daily_sustained_wind_direction                      VARCHAR(100),
    daily_sustained_wind_speed                          VARCHAR(100),
    daily_weather                                       VARCHAR(255),
    monthly_average_rh                                  VARCHAR(100),
    monthly_days_with_gt001_precip                      VARCHAR(100),
    monthly_days_with_gt010_precip                      VARCHAR(100),
    monthly_days_with_gt32_temp                         VARCHAR(100),
    monthly_days_with_gt90_temp                         VARCHAR(100),
    monthly_days_with_lt0_temp                          VARCHAR(100),
    monthly_days_with_lt32_temp                         VARCHAR(100),
    monthly_departure_from_normal_average_temperature   VARCHAR(100),
    monthly_departure_from_normal_cooling_degree_days   VARCHAR(100),
    monthly_departure_from_normal_heating_degree_days   VARCHAR(100),
    monthly_departure_from_normal_maximum_temperature   VARCHAR(100),
    monthly_departure_from_normal_minimum_temperature   VARCHAR(100),
    monthly_departure_from_normal_precipitation         VARCHAR(100),
    monthly_dewpoint_temperature                        VARCHAR(100),
    monthly_greatest_precip                             VARCHAR(100),
    monthly_greatest_precip_date                        VARCHAR(100),
    monthly_greatest_snow_depth                         VARCHAR(100),
    monthly_greatest_snow_depth_date                    VARCHAR(100),
    monthly_greatest_snowfall                           VARCHAR(100),
    monthly_greatest_snowfall_date                      VARCHAR(100),
    monthly_max_sea_level_pressure_value                VARCHAR(100),
    monthly_max_sea_level_pressure_value_date           VARCHAR(100),
    monthly_max_sea_level_pressure_value_time           VARCHAR(100),
    monthly_maximum_temperature                         VARCHAR(100),
    monthly_mean_temperature                            VARCHAR(100),
    monthly_min_sea_level_pressure_value                VARCHAR(100),
    monthly_min_sea_level_pressure_value_date           VARCHAR(100),
    monthly_min_sea_level_pressure_value_time           VARCHAR(100),
    monthly_minimum_temperature                         VARCHAR(100),
    monthly_sea_level_pressure                          VARCHAR(100),
    monthly_station_pressure                            VARCHAR(100),
    monthly_total_liquid_precipitation                  VARCHAR(100),
    monthly_total_snowfall                              VARCHAR(100),
    monthly_wet_bulb                                    VARCHAR(100),
    monthly_average_wind_speed                          VARCHAR(100),
    cooling_degree_days_season_to_date                  VARCHAR(100),
    monthly_cooling_degree_days                         VARCHAR(100),
    monthly_number_days_with_snowfall                   VARCHAR(100),
    heating_degree_days_season_to_date                  VARCHAR(100),
    monthly_heating_degree_days                         VARCHAR(100),
    monthly_number_days_with_thunderstorms              VARCHAR(100),
    monthly_number_days_with_heavy_fog                  VARCHAR(100),
    normals_cooling_degree_day                          VARCHAR(100),
    normals_heating_degree_day                          VARCHAR(100),
    short_duration_end_date005                          VARCHAR(100),
    short_duration_end_date010                          VARCHAR(100),
    short_duration_end_date015                          VARCHAR(100),
    short_duration_end_date020                          VARCHAR(100),
    short_duration_end_date030                          VARCHAR(100),
    short_duration_end_date045                          VARCHAR(100),
    short_duration_end_date060                          VARCHAR(100),
    short_duration_end_date080                          VARCHAR(100),
    short_duration_end_date100                          VARCHAR(100),
    short_duration_end_date120                          VARCHAR(100),
    short_duration_end_date150                          VARCHAR(100),
    short_duration_end_date180                          VARCHAR(100),
    short_duration_precipitation_value005               VARCHAR(100),
    short_duration_precipitation_value010               VARCHAR(100),
    short_duration_precipitation_value015               VARCHAR(100),
    short_duration_precipitation_value020               VARCHAR(100),
    short_duration_precipitation_value030               VARCHAR(100),
    short_duration_precipitation_value045               VARCHAR(100),
    short_duration_precipitation_value060               VARCHAR(100),
    short_duration_precipitation_value080               VARCHAR(100),
    short_duration_precipitation_value100               VARCHAR(100),
    short_duration_precipitation_value120               VARCHAR(100),
    short_duration_precipitation_value150               VARCHAR(100),
    short_duration_precipitation_value180               VARCHAR(100),
    rem                                                 TEXT,           -- full METAR text
    backup_direction                                    VARCHAR(100),
    backup_distance                                     VARCHAR(100),
    backup_distance_unit                                VARCHAR(100),
    backup_elements                                     VARCHAR(100),
    backup_elevation                                    VARCHAR(100),
    backup_equipment                                    VARCHAR(100),
    backup_latitude                                     VARCHAR(100),
    backup_longitude                                    VARCHAR(100),
    backup_name                                         VARCHAR(100),
    wind_equipment_change_date                          VARCHAR(100)
);


-- ============================================================
-- etl/02_load_staging.sql
-- ============================================================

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


-- ============================================================
-- etl/03_crosswalk.sql
-- ============================================================

-- 03_crosswalk.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Builds and verifies the ATL airport-to-station crosswalk.
-- Run after 02_load_staging.sql.

USE flight_weather_dw;


-- Profile BTS: one origin_airport_id for ATL
SELECT origin,
       origin_airport_id,
       origin_city_name,
       COUNT(*) AS flights
FROM stg_bts_flights
WHERE origin = 'ATL'
GROUP BY origin, origin_airport_id, origin_city_name;

-- Airport ID 10397 maps only to ATL
SELECT DISTINCT origin
FROM stg_bts_flights
WHERE origin_airport_id = '10397';

-- Profile NOAA: station name and location
SELECT station,
       name,
       latitude,
       longitude,
       COUNT(*) AS readings
FROM stg_noaa_weather
GROUP BY station, name, latitude, longitude;

-- FM-15 METARs start with KATL (the station is at the airport)
SELECT LEFT(rem, 50) AS metar_sample
FROM stg_noaa_weather
WHERE report_type = 'FM-15'
LIMIT 3;

-- Crosswalk table

DROP TABLE IF EXISTS ref_airport_station;

CREATE TABLE ref_airport_station (
    iata_code        CHAR(3)       NOT NULL,  -- BTS code: 'ATL'
    icao_code        CHAR(4)       NOT NULL,  -- METAR code: 'KATL'
    dot_airport_id   INT           NOT NULL,  -- BTS airport number: 10397
    noaa_station_id  VARCHAR(11)   NOT NULL,  -- NOAA station: 'USW00013874'
    wban             CHAR(5)       NOT NULL,  -- older NOAA number: '13874'
    evidence_note    VARCHAR(500)  NOT NULL,  -- the "why"
    verified_by      VARCHAR(50)   NOT NULL,
    verified_on      DATE          NOT NULL,
    PRIMARY KEY (iata_code)                   -- one row per airport
);


-- ATL row

INSERT INTO ref_airport_station (iata_code, icao_code, dot_airport_id, noaa_station_id, wban, evidence_note, verified_by, verified_on)
VALUES
    ('ATL', 'KATL', 10397, 'USW00013874', '13874', 'Names match; station ID contains WBAN 13874; every FM-15 METAR in the NOAA file begins with KATL.', 'Michael Ford', '2026-10-21');


-- Verify against staging

-- Check 1: every ATL flight has the crosswalk's DOT airport ID
SELECT COUNT(*) AS atl_flights,
       SUM(CASE WHEN CAST(b.origin_airport_id AS UNSIGNED) = x.dot_airport_id THEN 1 ELSE 0 END) AS id_matches,
       CASE WHEN COUNT(*) = SUM(CASE WHEN CAST(b.origin_airport_id AS UNSIGNED) = x.dot_airport_id THEN 1 ELSE 0 END)
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_flights b
JOIN ref_airport_station x
    ON x.iata_code = b.origin;

-- Check 2: every weather row is from the crosswalk's station
SELECT COUNT(*) AS noaa_rows,
       SUM(CASE WHEN w.station = x.noaa_station_id THEN 1 ELSE 0 END) AS station_matches,
       CASE WHEN COUNT(*) = SUM(CASE WHEN w.station = x.noaa_station_id THEN 1 ELSE 0 END)
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_noaa_weather w
JOIN ref_airport_station x
    ON x.iata_code = 'ATL';

-- Check 3: every hourly report has the crosswalk's ICAO code
SELECT COUNT(*) AS hourly_reports,
       SUM(CASE WHEN w.rem LIKE CONCAT('%', x.icao_code, '%') THEN 1 ELSE 0 END) AS mention_katl,
       CASE WHEN COUNT(*) = SUM(CASE WHEN w.rem LIKE CONCAT('%', x.icao_code, '%') THEN 1 ELSE 0 END)
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_noaa_weather w
JOIN ref_airport_station x
    ON x.iata_code = 'ATL'
WHERE w.report_type = 'FM-15';


-- ============================================================
-- etl/04_star_schema_ddl.sql
-- ============================================================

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


-- ============================================================
-- etl/05_clean_transform.sql
-- ============================================================

-- 05_clean_transform.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Cleans the staging rows into two typed tables for the star schema load:
-- stg_bts_atl (one row per ATL departure) and stg_noaa_fm15 (one row per January FM-15 report).
-- A row that fails a rule goes to etl_reject, so staged rows = cleaned rows + rejected rows.
-- Run after 04_star_schema_ddl.sql. Safe to rerun.

USE flight_weather_dw;


-- ETL parameters: UTC offsets, as-of window, inclement thresholds

DROP TABLE IF EXISTS cfg_etl_parameter;

CREATE TABLE cfg_etl_parameter (
    param_name   VARCHAR(50)    NOT NULL,
    param_value  DECIMAL(10,3)  NOT NULL,
    description  VARCHAR(255)   NOT NULL,
    PRIMARY KEY (param_name)
);

INSERT INTO cfg_etl_parameter (param_name, param_value, description)
VALUES
    ('bts_utc_offset_hours',    -5,    'BTS local time to UTC. ATL is EST (UTC-5) in January.'),
    ('noaa_utc_offset_hours',   -5,    'NOAA Local Standard Time to UTC. Always UTC-5 at ATL.'),
    ('asof_window_minutes',     120,   'Oldest FM-15 report the as-of join may match to a flight.'),
    ('inclement_precip_mm',     2.5,   'Hourly precipitation at or above this is inclement (moderate rain).'),
    ('inclement_visibility_km', 4.828, 'Visibility below this is inclement (3 statute miles).');

-- Reject reasons (upsert, since etl_reject rows may reference them)
INSERT INTO ref_reject_reason (reason_code, description)
VALUES
    ('BAD_DATE',        'flight_date is not YYYY-MM-DD'),
    ('BAD_TIME',        'crs_dep_time is not a valid hhmm between 0000 and 2400'),
    ('BAD_FLAG',        'cancelled or diverted is not 0.00 or 1.00'),
    ('CANCEL_CONFLICT', 'Flight is not cancelled but has a cancellation code'),
    ('DUP_FLIGHT',      'Two or more rows share one source_flight_id; every copy is rejected'),
    ('BAD_OBS_TIME',    'NOAA date is not YYYY-MM-DDTHH:MM:SS'),
    ('BAD_MEASURE',     'A NOAA measure is not a number (precipitation may also be T)'),
    ('DUP_OBS',         'Two or more FM-15 reports share one station and time; every copy is rejected')
AS new
ON DUPLICATE KEY UPDATE description = new.description;


-- Profile BTS: scheduled times are 4-digit hhmm, none blank
SELECT SUM(CASE WHEN b.crs_dep_time = '' THEN 1 ELSE 0 END) AS blank_times,
       SUM(CASE WHEN b.crs_dep_time = '2400' THEN 1 ELSE 0 END) AS midnight_2400,
       SUM(CASE WHEN LENGTH(b.crs_dep_time) <> 4 THEN 1 ELSE 0 END) AS not_4_digits
FROM stg_bts_flights b
JOIN ref_airport_station x
    ON x.iata_code = b.origin;

-- Profile BTS: blank delay causes (BTS fills them only when arrival delay is 15+ minutes)
SELECT COUNT(*) AS atl_flights,
       SUM(CASE WHEN b.carrier_delay = '' THEN 1 ELSE 0 END) AS blank_delay_causes
FROM stg_bts_flights b
JOIN ref_airport_station x
    ON x.iata_code = b.origin;

-- Profile BTS: cancellations by code
SELECT b.cancelled,
       b.cancellation_code,
       COUNT(*) AS flights
FROM stg_bts_flights b
JOIN ref_airport_station x
    ON x.iata_code = b.origin
GROUP BY b.cancelled, b.cancellation_code
ORDER BY b.cancelled, b.cancellation_code;


-- Clean BTS table

DROP TABLE IF EXISTS stg_bts_atl;

CREATE TABLE stg_bts_atl (
    source_flight_id             VARCHAR(64)       NOT NULL,  -- date|carrier|flight|origin|dest|crs time
    flight_date                  DATE              NOT NULL,  -- natural key for dim_date
    scheduled_hhmm               SMALLINT UNSIGNED NOT NULL,  -- natural key for dim_time
    reporting_airline            VARCHAR(10)       NOT NULL,  -- natural key for dim_airline
    dot_airline_id               INT               NOT NULL,
    flight_number                VARCHAR(10)       NOT NULL,
    tail_number                  VARCHAR(10)       NULL,
    origin                       CHAR(3)           NOT NULL,
    dest                         CHAR(3)           NOT NULL,  -- natural key for dim_dest_airport
    dest_airport_id              INT               NOT NULL,
    dest_city_market_id          INT               NOT NULL,
    dest_city_name               VARCHAR(100)      NOT NULL,
    dest_state                   CHAR(2)           NOT NULL,
    dest_state_name              VARCHAR(50)       NOT NULL,
    distance_km                  DECIMAL(7,1)      NULL,
    scheduled_dep_local          DATETIME          NOT NULL,
    scheduled_dep_utc            DATETIME          NOT NULL,  -- the as-of join matches on this
    actual_dep_local             DATETIME          NULL,      -- NULL if the flight never left
    departure_delay_minutes      DECIMAL(7,2)      NULL,
    arrival_delay_minutes        DECIMAL(7,2)      NULL,
    carrier_delay_minutes        DECIMAL(7,2)      NULL,
    weather_delay_minutes        DECIMAL(7,2)      NULL,
    nas_delay_minutes            DECIMAL(7,2)      NULL,
    security_delay_minutes       DECIMAL(7,2)      NULL,
    late_aircraft_delay_minutes  DECIMAL(7,2)      NULL,
    taxi_out_minutes             DECIMAL(7,2)      NULL,
    cancelled                    TINYINT(1)        NOT NULL,
    cancel_code                  VARCHAR(4)        NOT NULL,  -- natural key for dim_cancel_reason
    diverted                     TINYINT(1)        NOT NULL,
    flight_count                 TINYINT UNSIGNED  NOT NULL,
    PRIMARY KEY (source_flight_id),
    INDEX idx_bts_atl_sched_utc (scheduled_dep_utc),
    CONSTRAINT chk_bts_atl_cancelled CHECK (cancelled IN (0, 1)),
    CONSTRAINT chk_bts_atl_diverted  CHECK (diverted IN (0, 1))
);


-- BTS rejects: first rule failed is the reason code; patterns are checked before any CAST

DELETE FROM etl_reject
WHERE source_table = 'stg_bts_flights';

INSERT INTO etl_reject (source_table, source_row_id, reason_code, detail)
WITH atl AS (
    SELECT b.*,
           CONCAT_WS('|', b.flight_date, b.reporting_airline, b.flight_number_reporting_airline,
                     b.origin, b.dest, b.crs_dep_time) AS source_flight_id
    FROM stg_bts_flights b
    JOIN ref_airport_station x
        ON x.iata_code = b.origin
),
checked AS (
    SELECT a.source_flight_id,
           CASE WHEN a.flight_date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN 'BAD_DATE'
                WHEN a.crs_dep_time NOT REGEXP '^[0-9]{4}$' THEN 'BAD_TIME'
                WHEN CAST(LEFT(a.crs_dep_time, 2) AS UNSIGNED) > 24
                    OR CAST(RIGHT(a.crs_dep_time, 2) AS UNSIGNED) > 59
                    OR (LEFT(a.crs_dep_time, 2) = '24' AND RIGHT(a.crs_dep_time, 2) <> '00') THEN 'BAD_TIME'
                WHEN a.cancelled NOT IN ('0.00', '1.00')
                    OR a.diverted NOT IN ('0.00', '1.00') THEN 'BAD_FLAG'
                WHEN a.cancelled = '0.00'
                    AND a.cancellation_code <> '' THEN 'CANCEL_CONFLICT'
                WHEN COUNT(*) OVER (PARTITION BY a.source_flight_id) > 1 THEN 'DUP_FLIGHT'
           END AS reason_code,
           CONCAT('crs_dep_time=', a.crs_dep_time, ' cancelled=', a.cancelled,
                  ' diverted=', a.diverted, ' code=', a.cancellation_code) AS detail
    FROM atl a
)
SELECT 'stg_bts_flights',
       c.source_flight_id,
       c.reason_code,
       c.detail
FROM checked c
WHERE c.reason_code IS NOT NULL;


-- Clean BTS rows: hhmm to timestamps, UTC, blanks to NULL, NONE/UNK cancel codes, miles to km

INSERT INTO stg_bts_atl (source_flight_id, flight_date, scheduled_hhmm, reporting_airline,
    dot_airline_id, flight_number, tail_number, origin, dest, dest_airport_id,
    dest_city_market_id, dest_city_name, dest_state, dest_state_name, distance_km,
    scheduled_dep_local, scheduled_dep_utc, actual_dep_local,
    departure_delay_minutes, arrival_delay_minutes, carrier_delay_minutes,
    weather_delay_minutes, nas_delay_minutes, security_delay_minutes,
    late_aircraft_delay_minutes, taxi_out_minutes,
    cancelled, cancel_code, diverted, flight_count)
WITH atl AS (
    SELECT b.*,
           CONCAT_WS('|', b.flight_date, b.reporting_airline, b.flight_number_reporting_airline,
                     b.origin, b.dest, b.crs_dep_time) AS source_flight_id,
           STR_TO_DATE(b.flight_date, '%Y-%m-%d') AS flight_dt,
           CAST(LEFT(b.crs_dep_time, 2) AS UNSIGNED) * 60
               + CAST(RIGHT(b.crs_dep_time, 2) AS UNSIGNED) AS sched_minutes,
           CAST(CAST(b.cancelled AS DECIMAL(3,2)) AS UNSIGNED) AS cancelled_flag
    FROM stg_bts_flights b
    JOIN ref_airport_station x
        ON x.iata_code = b.origin
    WHERE NOT EXISTS (SELECT 1
                      FROM etl_reject r
                      WHERE r.source_table = 'stg_bts_flights'
                          AND r.source_row_id = CONCAT_WS('|', b.flight_date, b.reporting_airline,
                                                          b.flight_number_reporting_airline,
                                                          b.origin, b.dest, b.crs_dep_time))
),
timed AS (
    SELECT a.*,
           TIMESTAMPADD(MINUTE, a.sched_minutes, a.flight_dt) AS sched_local  -- 2400 rolls to the next day
    FROM atl a
)
SELECT t.source_flight_id,
       t.flight_dt,
       HOUR(t.sched_local) * 100 + MINUTE(t.sched_local),
       TRIM(t.reporting_airline),
       CAST(t.dot_id_reporting_airline AS UNSIGNED),
       TRIM(t.flight_number_reporting_airline),
       NULLIF(TRIM(t.tail_number), ''),
       t.origin,
       t.dest,
       CAST(t.dest_airport_id AS UNSIGNED),
       CAST(t.dest_city_market_id AS UNSIGNED),
       t.dest_city_name,
       t.dest_state,
       t.dest_state_name,
       ROUND(CAST(NULLIF(t.distance, '') AS DECIMAL(8,2)) * 1.609344, 1),
       t.sched_local,
       TIMESTAMPADD(HOUR, CAST(-p.param_value AS SIGNED), t.sched_local),
       TIMESTAMPADD(MINUTE, CAST(CAST(NULLIF(t.dep_delay, '') AS DECIMAL(7,2)) AS SIGNED), t.sched_local),
       CAST(NULLIF(t.dep_delay_minutes, '') AS DECIMAL(7,2)),
       CAST(NULLIF(t.arr_delay_minutes, '') AS DECIMAL(7,2)),
       CAST(NULLIF(t.carrier_delay, '') AS DECIMAL(7,2)),
       CAST(NULLIF(t.weather_delay, '') AS DECIMAL(7,2)),
       CAST(NULLIF(t.nas_delay, '') AS DECIMAL(7,2)),
       CAST(NULLIF(t.security_delay, '') AS DECIMAL(7,2)),
       CAST(NULLIF(t.late_aircraft_delay, '') AS DECIMAL(7,2)),
       CAST(NULLIF(t.taxi_out, '') AS DECIMAL(7,2)),
       t.cancelled_flag,
       CASE WHEN t.cancelled_flag = 0
            THEN 'NONE'
            ELSE COALESCE(NULLIF(TRIM(t.cancellation_code), ''), 'UNK')
       END,
       CAST(CAST(t.diverted AS DECIMAL(3,2)) AS UNSIGNED),
       CAST(CAST(t.flights AS DECIMAL(3,2)) AS UNSIGNED)
FROM timed t
JOIN cfg_etl_parameter p
    ON p.param_name = 'bts_utc_offset_hours';


-- Verify the clean BTS table

-- Check 1: staged ATL rows = cleaned rows + rejected rows
WITH counts AS (
    SELECT (SELECT COUNT(*)
            FROM stg_bts_flights b
            JOIN ref_airport_station x
                ON x.iata_code = b.origin) AS staged_atl,
           (SELECT COUNT(*)
            FROM stg_bts_atl) AS cleaned,
           (SELECT COUNT(*)
            FROM etl_reject
            WHERE source_table = 'stg_bts_flights') AS rejected
)
SELECT staged_atl,
       cleaned,
       rejected,
       CASE WHEN staged_atl = cleaned + rejected
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM counts;

-- Check 2: cancellation codes
SELECT cancel_code,
       COUNT(*) AS flights
FROM stg_bts_atl
GROUP BY cancel_code
ORDER BY cancel_code;

-- Check 3: blank delay causes stayed NULL, not 0
SELECT SUM(CASE WHEN carrier_delay_minutes IS NULL THEN 1 ELSE 0 END) AS null_delay_causes,
       CASE WHEN SUM(CASE WHEN carrier_delay_minutes IS NULL THEN 1 ELSE 0 END) = 19542
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_atl;

-- Check 4: arrival delay is NULL exactly when the flight was cancelled or diverted
SELECT SUM(CASE WHEN (arrival_delay_minutes IS NULL) <> (cancelled = 1 OR diverted = 1) THEN 1 ELSE 0 END) AS mismatches,
       CASE WHEN SUM(CASE WHEN (arrival_delay_minutes IS NULL) <> (cancelled = 1 OR diverted = 1) THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_atl;

-- Check 5: UTC is 5 hours after local on every row
SELECT SUM(CASE WHEN TIMESTAMPDIFF(HOUR, scheduled_dep_local, scheduled_dep_utc) <> 5 THEN 1 ELSE 0 END) AS wrong_offset,
       CASE WHEN SUM(CASE WHEN TIMESTAMPDIFF(HOUR, scheduled_dep_local, scheduled_dep_utc) <> 5 THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_atl;

-- Check 6: actual departure agrees with BTS dep_time (MOD 2400 turns 2400 into 0000)
SELECT COUNT(*) AS flights_checked,
       SUM(CASE WHEN DATE_FORMAT(c.actual_dep_local, '%H%i') <> LPAD(MOD(CAST(b.dep_time AS UNSIGNED), 2400), 4, '0') THEN 1 ELSE 0 END) AS mismatches,
       SUM(CASE WHEN DATE(c.actual_dep_local) > c.flight_date THEN 1 ELSE 0 END) AS left_next_day,
       CASE WHEN SUM(CASE WHEN DATE_FORMAT(c.actual_dep_local, '%H%i') <> LPAD(MOD(CAST(b.dep_time AS UNSIGNED), 2400), 4, '0') THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_atl c
JOIN stg_bts_flights b
    ON CONCAT_WS('|', b.flight_date, b.reporting_airline, b.flight_number_reporting_airline,
                 b.origin, b.dest, b.crs_dep_time) = c.source_flight_id
WHERE b.dep_time <> '';

-- Check 7: no negative departure delays
SELECT MIN(departure_delay_minutes) AS min_delay,
       MAX(departure_delay_minutes) AS max_delay,
       CASE WHEN MIN(departure_delay_minutes) >= 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_bts_atl;

-- Check 8: one set of attributes per destination and per carrier
SELECT (SELECT COUNT(*)
        FROM (SELECT dest
              FROM stg_bts_atl
              GROUP BY dest
              HAVING COUNT(DISTINCT dest_airport_id, dest_city_market_id, dest_city_name,
                           dest_state, dest_state_name, distance_km) > 1) d) AS conflicting_dests,
       (SELECT COUNT(*)
        FROM (SELECT reporting_airline
              FROM stg_bts_atl
              GROUP BY reporting_airline
              HAVING COUNT(DISTINCT dot_airline_id) > 1) a) AS conflicting_carriers,
       (SELECT COUNT(DISTINCT dest) FROM stg_bts_atl) AS destinations,
       (SELECT COUNT(DISTINCT reporting_airline) FROM stg_bts_atl) AS carriers;


-- Profile NOAA: January report types at the ATL station
SELECT w.report_type,
       COUNT(*) AS reports
FROM stg_noaa_weather w
JOIN ref_airport_station x
    ON x.noaa_station_id = w.station
WHERE w.date LIKE '2026-01%'
GROUP BY w.report_type
ORDER BY reports DESC;

-- Profile NOAA: raw precipitation in the FM-15 rows
SELECT SUM(CASE WHEN w.hourly_precipitation = 'T' THEN 1 ELSE 0 END) AS trace,
       SUM(CASE WHEN w.hourly_precipitation NOT IN ('', 'T') THEN 1 ELSE 0 END) AS measured,
       SUM(CASE WHEN w.hourly_precipitation = '' THEN 1 ELSE 0 END) AS blank
FROM stg_noaa_weather w
JOIN ref_airport_station x
    ON x.noaa_station_id = w.station
WHERE w.report_type = 'FM-15'
    AND w.date LIKE '2026-01%';


-- Clean NOAA table

DROP TABLE IF EXISTS stg_noaa_fm15;

CREATE TABLE stg_noaa_fm15 (
    station_id         VARCHAR(11)   NOT NULL,  -- natural key for dim_weather, with observation_at
    observation_at     DATETIME      NOT NULL,  -- LST, which equals ATL local time in January
    observation_utc    DATETIME      NOT NULL,  -- the as-of join matches on this
    temperature_c      DECIMAL(5,1)  NULL,
    precipitation_mm   DECIMAL(6,2)  NULL,      -- NULL = not reported; trace = 0.00
    precip_is_trace    TINYINT(1)    NOT NULL,
    visibility_km      DECIMAL(6,3)  NULL,
    wind_speed_kmh     DECIMAL(5,1)  NULL,
    wind_gust_kmh      DECIMAL(5,1)  NULL,      -- NULL = no gust reported
    weather_condition  VARCHAR(100)  NOT NULL,  -- present weather codes, or 'None reported'
    inclement_flag     TINYINT(1)    NOT NULL,
    inclement_reason   VARCHAR(100)  NOT NULL,  -- tests that fired, or 'None'
    PRIMARY KEY (station_id, observation_at),
    INDEX idx_noaa_fm15_utc (observation_utc),
    CONSTRAINT chk_noaa_fm15_trace     CHECK (precip_is_trace IN (0, 1)),
    CONSTRAINT chk_noaa_fm15_inclement CHECK (inclement_flag IN (0, 1))
);


-- NOAA rejects: scope is the crosswalk station, FM-15, January; out-of-scope rows are filtered, not rejected

DELETE FROM etl_reject
WHERE source_table = 'stg_noaa_weather';

INSERT INTO etl_reject (source_table, source_row_id, reason_code, detail)
WITH scoped AS (
    SELECT w.*,
           CONCAT_WS('|', w.station, w.date) AS source_row_id
    FROM stg_noaa_weather w
    JOIN ref_airport_station x
        ON x.noaa_station_id = w.station
    WHERE w.report_type = 'FM-15'
        AND w.date LIKE '2026-01%'
),
checked AS (
    SELECT s.source_row_id,
           CASE WHEN s.date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN 'BAD_OBS_TIME'
                WHEN s.hourly_dry_bulb_temperature NOT REGEXP '^(-?[0-9]+([.][0-9]+)?)?$'
                    OR s.hourly_precipitation NOT REGEXP '^([0-9]+([.][0-9]+)?|T)?$'
                    OR s.hourly_visibility NOT REGEXP '^([0-9]+([.][0-9]+)?)?$'
                    OR s.hourly_wind_speed NOT REGEXP '^([0-9]+([.][0-9]+)?)?$'
                    OR s.hourly_wind_gust_speed NOT REGEXP '^([0-9]+([.][0-9]+)?)?$' THEN 'BAD_MEASURE'
                WHEN COUNT(*) OVER (PARTITION BY s.source_row_id) > 1 THEN 'DUP_OBS'
           END AS reason_code,
           CONCAT('temp=', s.hourly_dry_bulb_temperature, ' precip=', s.hourly_precipitation,
                  ' vis=', s.hourly_visibility, ' wind=', s.hourly_wind_speed,
                  ' gust=', s.hourly_wind_gust_speed) AS detail
    FROM scoped s
)
SELECT 'stg_noaa_weather',
       c.source_row_id,
       c.reason_code,
       c.detail
FROM checked c
WHERE c.reason_code IS NOT NULL;


-- Clean NOAA rows: LST kept, UTC added, T to 0.00, m/s to km/h, inclement flag

INSERT INTO stg_noaa_fm15 (station_id, observation_at, observation_utc, temperature_c,
    precipitation_mm, precip_is_trace, visibility_km, wind_speed_kmh, wind_gust_kmh,
    weather_condition, inclement_flag, inclement_reason)
WITH scoped AS (
    SELECT w.*,
           STR_TO_DATE(w.date, '%Y-%m-%dT%H:%i:%s') AS obs_local,
           CASE WHEN UPPER(w.hourly_precipitation) = 'T'
                THEN 0.00
                ELSE CAST(NULLIF(w.hourly_precipitation, '') AS DECIMAL(6,2))
           END AS precip_mm,
           CAST(NULLIF(w.hourly_visibility, '') AS DECIMAL(6,3)) AS vis_km,
           NULLIF(TRIM(REPLACE(w.hourly_present_weather_type, '|', '')), '') AS condition_codes
    FROM stg_noaa_weather w
    JOIN ref_airport_station x
        ON x.noaa_station_id = w.station
    WHERE w.report_type = 'FM-15'
        AND w.date LIKE '2026-01%'
        AND NOT EXISTS (SELECT 1
                        FROM etl_reject r
                        WHERE r.source_table = 'stg_noaa_weather'
                            AND r.source_row_id = CONCAT_WS('|', w.station, w.date))
),
flagged AS (
    -- Hazard codes: TS thunder, FZRA/FZDZ freezing rain/drizzle, FG fog, SN snow, PL ice pellets, GR/GS hail
    SELECT s.*,
           CONCAT_WS(', ',
                     CASE WHEN s.precip_mm >= pp.param_value THEN 'Heavy precipitation' END,
                     CASE WHEN s.vis_km < pv.param_value THEN 'Low visibility' END,
                     CASE WHEN s.condition_codes REGEXP 'TS|FZRA|FZDZ|FG|SN|PL|GR|GS' THEN 'Hazard code' END
           ) AS reasons
    FROM scoped s
    JOIN cfg_etl_parameter pp
        ON pp.param_name = 'inclement_precip_mm'
    JOIN cfg_etl_parameter pv
        ON pv.param_name = 'inclement_visibility_km'
)
SELECT f.station,
       f.obs_local,
       TIMESTAMPADD(HOUR, CAST(-p.param_value AS SIGNED), f.obs_local),
       CAST(NULLIF(f.hourly_dry_bulb_temperature, '') AS DECIMAL(5,1)),
       f.precip_mm,
       CASE WHEN UPPER(f.hourly_precipitation) = 'T' THEN 1 ELSE 0 END,
       f.vis_km,
       ROUND(CAST(NULLIF(f.hourly_wind_speed, '') AS DECIMAL(5,1)) * 3.6, 1),
       ROUND(CAST(NULLIF(f.hourly_wind_gust_speed, '') AS DECIMAL(5,1)) * 3.6, 1),
       COALESCE(f.condition_codes, 'None reported'),
       CASE WHEN f.reasons = '' THEN 0 ELSE 1 END,
       COALESCE(NULLIF(f.reasons, ''), 'None')
FROM flagged f
JOIN cfg_etl_parameter p
    ON p.param_name = 'noaa_utc_offset_hours';


-- Verify the clean NOAA table

-- Check 9: staged FM-15 January rows = cleaned rows + rejected rows
WITH counts AS (
    SELECT (SELECT COUNT(*)
            FROM stg_noaa_weather w
            JOIN ref_airport_station x
                ON x.noaa_station_id = w.station
            WHERE w.report_type = 'FM-15'
                AND w.date LIKE '2026-01%') AS staged_fm15,
           (SELECT COUNT(*)
            FROM stg_noaa_fm15) AS cleaned,
           (SELECT COUNT(*)
            FROM etl_reject
            WHERE source_table = 'stg_noaa_weather') AS rejected
)
SELECT staged_fm15,
       cleaned,
       rejected,
       CASE WHEN staged_fm15 = cleaned + rejected
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM counts;

-- Check 10: one report per station and hour (January has 744 hours)
SELECT COUNT(*) AS reports,
       COUNT(DISTINCT DATE_FORMAT(observation_at, '%Y-%m-%d %H')) AS distinct_hours,
       31 * 24 - COUNT(DISTINCT DATE_FORMAT(observation_at, '%Y-%m-%d %H')) AS missing_hours,
       CASE WHEN COUNT(*) = COUNT(DISTINCT DATE_FORMAT(observation_at, '%Y-%m-%d %H'))
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_noaa_fm15;

-- Check 11: trace precipitation became 0.00, blanks stayed NULL
SELECT COUNT(*) AS total_reports,
       SUM(CASE WHEN precip_is_trace = 1 THEN 1 ELSE 0 END) AS trace,
       SUM(CASE WHEN precipitation_mm IS NOT NULL AND precip_is_trace = 0 THEN 1 ELSE 0 END) AS measured,
       SUM(CASE WHEN precipitation_mm IS NULL THEN 1 ELSE 0 END) AS not_reported,
       CASE WHEN SUM(CASE WHEN precip_is_trace = 1 AND (precipitation_mm IS NULL OR precipitation_mm <> 0) THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_noaa_fm15;

-- Check 12: UTC is 5 hours after LST on every row
SELECT COUNT(*) AS total_reports,
       SUM(CASE WHEN TIMESTAMPDIFF(HOUR, observation_at, observation_utc) = 5 THEN 1 ELSE 0 END) AS correct_offset,
       CASE WHEN SUM(CASE WHEN TIMESTAMPDIFF(HOUR, observation_at, observation_utc) = 5 THEN 1 ELSE 0 END) = COUNT(*)
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM stg_noaa_fm15;

-- Check 13: measure ranges (minimum precipitation is the 0.00 trace rows)
SELECT MIN(temperature_c) AS min_temp_c,
       MAX(temperature_c) AS max_temp_c,
       MIN(precipitation_mm) AS min_precip_mm,
       MAX(precipitation_mm) AS max_precip_mm,
       MIN(visibility_km) AS min_vis_km,
       MAX(visibility_km) AS max_vis_km,
       MIN(wind_speed_kmh) AS min_wind_kmh,
       MAX(wind_speed_kmh) AS max_wind_kmh,
       MIN(wind_gust_kmh) AS min_gust_kmh,
       MAX(wind_gust_kmh) AS max_gust_kmh
FROM stg_noaa_fm15;

-- Check 14: inclement hours and which tests fired (one report can fire more than one)
SELECT SUM(inclement_flag) AS inclement_hours,
       SUM(CASE WHEN inclement_reason LIKE '%Heavy precipitation%' THEN 1 ELSE 0 END) AS heavy_precip,
       SUM(CASE WHEN inclement_reason LIKE '%Low visibility%' THEN 1 ELSE 0 END) AS low_visibility,
       SUM(CASE WHEN inclement_reason LIKE '%Hazard code%' THEN 1 ELSE 0 END) AS hazard_code,
       SUM(CASE WHEN weather_condition <> 'None reported' THEN 1 ELSE 0 END) AS with_condition,
       SUM(CASE WHEN wind_gust_kmh IS NOT NULL THEN 1 ELSE 0 END) AS with_gust
FROM stg_noaa_fm15;


-- ============================================================
-- etl/06_load_dimensions.sql
-- ============================================================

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


-- ============================================================
-- etl/07_load_fact.sql
-- ============================================================

-- 07_load_fact.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Loads fact_flight_performance, one row per stg_bts_atl flight, then runs the
-- reconciliation, grain and orphan checks.
-- A lookup that finds nothing gets key 0, the Unknown row, never NULL.
-- Run after 06_load_dimensions.sql (MySQL 8.0.14+ for LATERAL). Safe to rerun.

USE flight_weather_dw;


-- Empty the fact table and reset the key

DELETE FROM fact_flight_performance;

ALTER TABLE fact_flight_performance AUTO_INCREMENT = 1;


-- Load the fact table: natural-key lookups, airline version in effect on the flight date,
-- date and time = scheduled departure; weather = latest ATL FM-15 report at or before it (UTC), within asof_window_minutes

INSERT INTO fact_flight_performance (sched_dep_date_key, sched_dep_time_key, airline_key, dest_airport_key,
    origin_weather_key, cancel_reason_key, source_flight_id, flight_number, tail_number,
    departure_delay_minutes, arrival_delay_minutes, carrier_delay_minutes,
    weather_delay_minutes, nas_delay_minutes, security_delay_minutes,
    late_aircraft_delay_minutes, taxi_out_minutes, cancelled, diverted, flight_count)
SELECT COALESCE(d.date_key, 0),
       COALESCE(t.time_key, 0),
       COALESCE(a.airline_key, 0),
       COALESCE(ap.dest_airport_key, 0),
       COALESCE(w.weather_key, 0),
       COALESCE(c.cancel_reason_key, 0),
       s.source_flight_id,
       s.flight_number,
       s.tail_number,
       s.departure_delay_minutes,
       s.arrival_delay_minutes,
       s.carrier_delay_minutes,
       s.weather_delay_minutes,
       s.nas_delay_minutes,
       s.security_delay_minutes,
       s.late_aircraft_delay_minutes,
       s.taxi_out_minutes,
       s.cancelled,
       s.diverted,
       s.flight_count
FROM stg_bts_atl s
JOIN cfg_etl_parameter p
    ON p.param_name = 'asof_window_minutes'
LEFT JOIN ref_airport_station x
    ON x.iata_code = s.origin
LEFT JOIN dim_date d
    ON d.calendar_date = s.flight_date
LEFT JOIN dim_time t
    ON t.hhmm = s.scheduled_hhmm
LEFT JOIN dim_airline a
    ON a.reporting_airline = s.reporting_airline
    AND s.flight_date BETWEEN a.effective_date AND a.end_date
LEFT JOIN dim_dest_airport ap
    ON ap.airport_code = s.dest
LEFT JOIN dim_cancel_reason c
    ON c.cancel_code = s.cancel_code
LEFT JOIN LATERAL (
    SELECT n.station_id,
           n.observation_at
    FROM stg_noaa_fm15 n
    WHERE n.station_id = x.noaa_station_id
        AND n.observation_utc <= s.scheduled_dep_utc
        AND n.observation_utc >= TIMESTAMPADD(MINUTE, CAST(-p.param_value AS SIGNED), s.scheduled_dep_utc)
    ORDER BY n.observation_utc DESC
    LIMIT 1
) obs ON TRUE
LEFT JOIN dim_weather w
    ON w.station_id = obs.station_id
    AND w.observation_at = obs.observation_at
ORDER BY s.flight_date, s.scheduled_hhmm, s.source_flight_id;


-- Verify the fact table

-- Check 1: clean flights = fact rows + rejected rows
WITH counts AS (
    SELECT (SELECT COUNT(*)
            FROM stg_bts_atl) AS staged,
           (SELECT COUNT(*)
            FROM fact_flight_performance) AS loaded,
           (SELECT COUNT(*)
            FROM etl_reject
            WHERE source_table = 'stg_bts_atl') AS rejected
)
SELECT staged,
       loaded,
       rejected,
       CASE WHEN staged = loaded + rejected
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM counts;

-- Check 2: grain check, no two rows share the grain key
SELECT COUNT(*) AS duplicate_grain_keys,
       CASE WHEN COUNT(*) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM (SELECT sched_dep_date_key, sched_dep_time_key, airline_key, flight_number, dest_airport_key
      FROM fact_flight_performance
      GROUP BY sched_dep_date_key, sched_dep_time_key, airline_key, flight_number, dest_airport_key
      HAVING COUNT(*) > 1) g;

-- Check 3: orphan check, once per dimension
SELECT 'date' AS dimension, COUNT(*) AS orphans
FROM fact_flight_performance f
LEFT JOIN dim_date d ON d.date_key = f.sched_dep_date_key
WHERE d.date_key IS NULL
UNION ALL
SELECT 'time', COUNT(*)
FROM fact_flight_performance f
LEFT JOIN dim_time t ON t.time_key = f.sched_dep_time_key
WHERE t.time_key IS NULL
UNION ALL
SELECT 'airline', COUNT(*)
FROM fact_flight_performance f
LEFT JOIN dim_airline a ON a.airline_key = f.airline_key
WHERE a.airline_key IS NULL
UNION ALL
SELECT 'dest_airport', COUNT(*)
FROM fact_flight_performance f
LEFT JOIN dim_dest_airport ap ON ap.dest_airport_key = f.dest_airport_key
WHERE ap.dest_airport_key IS NULL
UNION ALL
SELECT 'weather', COUNT(*)
FROM fact_flight_performance f
LEFT JOIN dim_weather w ON w.weather_key = f.origin_weather_key
WHERE w.weather_key IS NULL
UNION ALL
SELECT 'cancel_reason', COUNT(*)
FROM fact_flight_performance f
LEFT JOIN dim_cancel_reason c ON c.cancel_reason_key = f.cancel_reason_key
WHERE c.cancel_reason_key IS NULL;

-- Check 4: fact rows on each Unknown row (weather 0 = Jan 6 gap in the reports)
SELECT SUM(CASE WHEN sched_dep_date_key = 0 THEN 1 ELSE 0 END) AS unknown_date,
       SUM(CASE WHEN sched_dep_time_key = 0 THEN 1 ELSE 0 END) AS unknown_time,
       SUM(CASE WHEN airline_key = 0 THEN 1 ELSE 0 END) AS unknown_airline,
       SUM(CASE WHEN dest_airport_key = 0 THEN 1 ELSE 0 END) AS unknown_dest,
       SUM(CASE WHEN origin_weather_key = 0 THEN 1 ELSE 0 END) AS unknown_weather,
       SUM(CASE WHEN cancel_reason_key = 0 THEN 1 ELSE 0 END) AS unknown_cancel
FROM fact_flight_performance;

-- Check 5: measures add up to the clean table
SELECT SUM(f.departure_delay_minutes) AS fact_dep_delay,
       (SELECT SUM(departure_delay_minutes) FROM stg_bts_atl) AS clean_dep_delay,
       SUM(f.arrival_delay_minutes) AS fact_arr_delay,
       SUM(f.cancelled) AS cancelled,
       SUM(f.diverted) AS diverted,
       SUM(f.flight_count) AS flights,
       CASE WHEN SUM(f.departure_delay_minutes) = (SELECT SUM(departure_delay_minutes) FROM stg_bts_atl)
                 AND SUM(f.arrival_delay_minutes) = (SELECT SUM(arrival_delay_minutes) FROM stg_bts_atl)
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM fact_flight_performance f;

-- Check 6: as-of join, no report after departure and none older than the window
SELECT COUNT(*) AS matched_flights,
       MIN(TIMESTAMPDIFF(MINUTE, n.observation_utc, s.scheduled_dep_utc)) AS min_lag_minutes,
       MAX(TIMESTAMPDIFF(MINUTE, n.observation_utc, s.scheduled_dep_utc)) AS max_lag_minutes,
       CASE WHEN MIN(TIMESTAMPDIFF(MINUTE, n.observation_utc, s.scheduled_dep_utc)) >= 0
                 AND MAX(TIMESTAMPDIFF(MINUTE, n.observation_utc, s.scheduled_dep_utc)) <= 120
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM fact_flight_performance f
JOIN stg_bts_atl s
    ON s.source_flight_id = f.source_flight_id
JOIN dim_weather w
    ON w.weather_key = f.origin_weather_key
JOIN stg_noaa_fm15 n
    ON n.station_id = w.station_id
    AND n.observation_at = w.observation_at
WHERE f.origin_weather_key <> 0;

-- Check 7: SCD lookup, 2026 MQ flights get the current name
SELECT a.reporting_airline,
       a.airline_name,
       a.is_current,
       COUNT(*) AS flights
FROM fact_flight_performance f
JOIN dim_airline a
    ON a.airline_key = f.airline_key
WHERE a.reporting_airline = 'MQ'
GROUP BY a.reporting_airline, a.airline_name, a.is_current;

-- Check 8: the Power BI view returns every flight (its joins are inner joins)
SELECT COUNT(*) AS view_rows,
       CASE WHEN COUNT(*) = 24595
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM vw_pbi_flight_performance;

-- Check 9: cancellations in inclement and clear hours
SELECT CASE w.inclement_flag
            WHEN 1 THEN 'Inclement'
            WHEN 0 THEN 'Clear'
            ELSE 'Unknown'
       END AS weather,
       COUNT(*) AS flights,
       SUM(f.cancelled) AS cancelled,
       ROUND(100 * SUM(f.cancelled) / COUNT(*), 1) AS cancel_pct
FROM fact_flight_performance f
JOIN dim_weather w
    ON w.weather_key = f.origin_weather_key
GROUP BY weather
ORDER BY flights DESC;

-- Check 10: cancelled = 1 exactly when the cancel code is not NONE (Not cancelled)
SELECT SUM(CASE WHEN f.cancelled = 1 AND c.cancel_code = 'NONE' THEN 1 ELSE 0 END) AS cancelled_with_none,
       SUM(CASE WHEN f.cancelled = 0 AND c.cancel_code <> 'NONE' THEN 1 ELSE 0 END) AS operated_with_reason,
       SUM(CASE WHEN c.cancel_code = 'NONE' THEN 1 ELSE 0 END) AS not_cancelled_rows,
       CASE WHEN SUM(CASE WHEN (f.cancelled = 1) = (c.cancel_code = 'NONE') THEN 1 ELSE 0 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM fact_flight_performance f
JOIN dim_cancel_reason c
    ON c.cancel_reason_key = f.cancel_reason_key;


-- ============================================================
-- etl/08_summary_table.sql
-- ============================================================

-- 08_summary_table.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Builds agg_carrier_hour_weather, one stored cuboid: carrier x hour x ATL weather x cancellation reason.
-- Measures are stored as sums and counts, so averages are rebuilt as SUM / COUNT.
-- Run after 07_load_fact.sql. Safe to rerun.

USE flight_weather_dw;


-- Summary table
DROP TABLE IF EXISTS agg_carrier_hour_weather;

CREATE TABLE agg_carrier_hour_weather (
    agg_key                       INT                NOT NULL AUTO_INCREMENT,
    airline_key                   SMALLINT UNSIGNED  NOT NULL,
    hour_of_day                   TINYINT UNSIGNED   NULL,      -- scheduled departure hour; NULL = Unknown time
    part_of_day                   VARCHAR(9)         NOT NULL,
    weather_status                VARCHAR(9)         NOT NULL,  -- ATL weather: Clear, Inclement, Unknown
    inclement_reason              VARCHAR(100)       NOT NULL,
    cancel_reason_key             TINYINT UNSIGNED   NOT NULL,
    flight_count                  INT                NOT NULL,
    cancelled_count               INT                NOT NULL,
    dep_delay_flight_count        INT                NOT NULL,  -- flights with a departure delay value
    departure_delay_minutes       DECIMAL(11,2)      NULL,
    cause_flight_count            INT                NOT NULL,  -- flights with BTS delay causes
    carrier_delay_minutes         DECIMAL(11,2)      NULL,
    weather_delay_minutes         DECIMAL(11,2)      NULL,
    nas_delay_minutes             DECIMAL(11,2)      NULL,
    security_delay_minutes        DECIMAL(11,2)      NULL,
    late_aircraft_delay_minutes   DECIMAL(11,2)      NULL,
    PRIMARY KEY (agg_key),
    UNIQUE KEY uq_agg_grain (airline_key, hour_of_day, weather_status, inclement_reason, cancel_reason_key),
    CONSTRAINT fk_agg_airline FOREIGN KEY (airline_key) REFERENCES dim_airline(airline_key),
    CONSTRAINT fk_agg_cancel_reason FOREIGN KEY (cancel_reason_key) REFERENCES dim_cancel_reason(cancel_reason_key)
);

-- Load: one row per carrier, hour, weather reason and cancel reason
INSERT INTO agg_carrier_hour_weather (airline_key, hour_of_day, part_of_day, weather_status,
    inclement_reason, cancel_reason_key, flight_count, cancelled_count, dep_delay_flight_count,
    departure_delay_minutes, cause_flight_count, carrier_delay_minutes, weather_delay_minutes,
    nas_delay_minutes, security_delay_minutes, late_aircraft_delay_minutes)
SELECT f.airline_key,
       t.hour_of_day,
       t.part_of_day,
       CASE w.inclement_flag
            WHEN 1 THEN 'Inclement'
            WHEN 0 THEN 'Clear'
            ELSE 'Unknown'
       END,
       w.inclement_reason,
       f.cancel_reason_key,
       SUM(f.flight_count),
       SUM(f.cancelled),
       COUNT(f.departure_delay_minutes),
       SUM(f.departure_delay_minutes),
       COUNT(f.late_aircraft_delay_minutes),
       SUM(f.carrier_delay_minutes),
       SUM(f.weather_delay_minutes),
       SUM(f.nas_delay_minutes),
       SUM(f.security_delay_minutes),
       SUM(f.late_aircraft_delay_minutes)
FROM fact_flight_performance f
JOIN dim_time t
    ON t.time_key = f.sched_dep_time_key
JOIN dim_weather w
    ON w.weather_key = f.origin_weather_key
GROUP BY f.airline_key, t.hour_of_day, t.part_of_day, w.inclement_flag, w.inclement_reason,
    f.cancel_reason_key
ORDER BY f.airline_key, t.hour_of_day, w.inclement_flag, w.inclement_reason, f.cancel_reason_key;


-- Verify the summary table

-- Check 1: summary totals equal fact totals
SELECT a.flights,
       a.agg_rows,
       a.cancelled,
       a.dep_delay,
       a.late_aircraft,
       CASE WHEN a.flights = f.flights
                 AND a.cancelled = f.cancelled
                 AND a.dep_delay = f.dep_delay
                 AND a.dep_delay_n = f.dep_delay_n
                 AND a.cause_minutes = f.cause_minutes
                 AND a.cause_n = f.cause_n
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM (SELECT SUM(flight_count) AS flights,
             COUNT(*) AS agg_rows,
             SUM(cancelled_count) AS cancelled,
             SUM(departure_delay_minutes) AS dep_delay,
             SUM(dep_delay_flight_count) AS dep_delay_n,
             SUM(late_aircraft_delay_minutes) AS late_aircraft,
             SUM(carrier_delay_minutes) + SUM(weather_delay_minutes) + SUM(nas_delay_minutes)
                 + SUM(security_delay_minutes) + SUM(late_aircraft_delay_minutes) AS cause_minutes,
             SUM(cause_flight_count) AS cause_n
      FROM agg_carrier_hour_weather) a
CROSS JOIN (SELECT SUM(flight_count) AS flights,
                   SUM(cancelled) AS cancelled,
                   SUM(departure_delay_minutes) AS dep_delay,
                   COUNT(departure_delay_minutes) AS dep_delay_n,
                   SUM(carrier_delay_minutes) + SUM(weather_delay_minutes) + SUM(nas_delay_minutes)
                       + SUM(security_delay_minutes) + SUM(late_aircraft_delay_minutes) AS cause_minutes,
                   COUNT(late_aircraft_delay_minutes) AS cause_n
            FROM fact_flight_performance) f;
