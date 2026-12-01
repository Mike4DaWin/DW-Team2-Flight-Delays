-- Team2_Final_performance.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Before/after EXPLAIN ANALYZE for Q4: on the fact table, then on the summary table agg_carrier_hour_weather.
-- !!!! Run this after Team2_Final_schema_load.sql !!!!

USE flight_weather_dw;


-- Before: Q4 on the fact table, joined to four dimensions
EXPLAIN ANALYZE
SELECT a.reporting_airline,
       SUM(CASE WHEN t.part_of_day = 'Night' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS night,
       SUM(CASE WHEN t.part_of_day = 'Morning' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS morning,
       SUM(CASE WHEN t.part_of_day = 'Afternoon' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS afternoon,
       SUM(CASE WHEN t.part_of_day = 'Evening' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS evening,
       SUM(f.late_aircraft_delay_minutes) AS late_aircraft_minutes
FROM fact_flight_performance f
JOIN dim_time t
    ON t.time_key = f.sched_dep_time_key
JOIN dim_airline a
    ON a.airline_key = f.airline_key
JOIN dim_weather w
    ON w.weather_key = f.origin_weather_key
JOIN dim_cancel_reason c
    ON c.cancel_reason_key = f.cancel_reason_key
WHERE w.inclement_flag = 0
    AND c.cancel_code = 'NONE'
GROUP BY a.reporting_airline
ORDER BY late_aircraft_minutes DESC;


-- After: Q4 on the summary table (part_of_day and weather_status are stored)
EXPLAIN ANALYZE
SELECT a.reporting_airline,
       SUM(CASE WHEN g.part_of_day = 'Night' THEN g.late_aircraft_delay_minutes ELSE 0 END) AS night,
       SUM(CASE WHEN g.part_of_day = 'Morning' THEN g.late_aircraft_delay_minutes ELSE 0 END) AS morning,
       SUM(CASE WHEN g.part_of_day = 'Afternoon' THEN g.late_aircraft_delay_minutes ELSE 0 END) AS afternoon,
       SUM(CASE WHEN g.part_of_day = 'Evening' THEN g.late_aircraft_delay_minutes ELSE 0 END) AS evening,
       SUM(g.late_aircraft_delay_minutes) AS late_aircraft_minutes
FROM agg_carrier_hour_weather g
JOIN dim_airline a
    ON a.airline_key = g.airline_key
JOIN dim_cancel_reason c
    ON c.cancel_reason_key = g.cancel_reason_key
WHERE g.weather_status = 'Clear'
    AND c.cancel_code = 'NONE'
GROUP BY a.reporting_airline
ORDER BY late_aircraft_minutes DESC;


-- Check 1: both tables give the same answer, carrier by carrier
WITH fact_q AS (
    SELECT a.reporting_airline,
           SUM(CASE WHEN t.part_of_day = 'Night' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS night,
           SUM(CASE WHEN t.part_of_day = 'Morning' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS morning,
           SUM(CASE WHEN t.part_of_day = 'Afternoon' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS afternoon,
           SUM(CASE WHEN t.part_of_day = 'Evening' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS evening,
           SUM(f.late_aircraft_delay_minutes) AS total
    FROM fact_flight_performance f
    JOIN dim_time t
        ON t.time_key = f.sched_dep_time_key
    JOIN dim_airline a
        ON a.airline_key = f.airline_key
    JOIN dim_weather w
        ON w.weather_key = f.origin_weather_key
    JOIN dim_cancel_reason c
        ON c.cancel_reason_key = f.cancel_reason_key
    WHERE w.inclement_flag = 0
        AND c.cancel_code = 'NONE'
    GROUP BY a.reporting_airline
),
agg_q AS (
    SELECT a.reporting_airline,
           SUM(CASE WHEN g.part_of_day = 'Night' THEN g.late_aircraft_delay_minutes ELSE 0 END) AS night,
           SUM(CASE WHEN g.part_of_day = 'Morning' THEN g.late_aircraft_delay_minutes ELSE 0 END) AS morning,
           SUM(CASE WHEN g.part_of_day = 'Afternoon' THEN g.late_aircraft_delay_minutes ELSE 0 END) AS afternoon,
           SUM(CASE WHEN g.part_of_day = 'Evening' THEN g.late_aircraft_delay_minutes ELSE 0 END) AS evening,
           SUM(g.late_aircraft_delay_minutes) AS total
    FROM agg_carrier_hour_weather g
    JOIN dim_airline a
        ON a.airline_key = g.airline_key
    JOIN dim_cancel_reason c
        ON c.cancel_reason_key = g.cancel_reason_key
    WHERE g.weather_status = 'Clear'
        AND c.cancel_code = 'NONE'
    GROUP BY a.reporting_airline
)
SELECT COUNT(*) AS carriers,
       SUM(CASE WHEN q.night <=> g.night
                     AND q.morning <=> g.morning
                     AND q.afternoon <=> g.afternoon
                     AND q.evening <=> g.evening
                     AND q.total <=> g.total
                THEN 0 ELSE 1 END) AS differences,
       CASE WHEN COUNT(*) = (SELECT COUNT(*) FROM agg_q)
                 AND SUM(CASE WHEN q.night <=> g.night
                                   AND q.morning <=> g.morning
                                   AND q.afternoon <=> g.afternoon
                                   AND q.evening <=> g.evening
                                   AND q.total <=> g.total
                              THEN 0 ELSE 1 END) = 0
            THEN 'PASS'
            ELSE 'FAIL'
       END AS result
FROM fact_q q
LEFT JOIN agg_q g
    ON g.reporting_airline = q.reporting_airline;


-- Check 2: row counts of the two tables
SELECT 'fact_flight_performance' AS source_table, COUNT(*) AS row_count
FROM fact_flight_performance
UNION ALL
SELECT 'agg_carrier_hour_weather', COUNT(*)
FROM agg_carrier_hour_weather;
