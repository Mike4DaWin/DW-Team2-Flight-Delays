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
