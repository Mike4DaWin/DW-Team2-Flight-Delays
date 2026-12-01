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
