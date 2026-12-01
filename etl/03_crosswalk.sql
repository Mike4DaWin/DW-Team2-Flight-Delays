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
