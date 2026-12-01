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
