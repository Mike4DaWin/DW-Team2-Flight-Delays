-- Team2_Final_olap_queries.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Four queries for the warehouse. One OLAP query per business question, labeled with its C-steps
-- !!!! Run these after Team2_Final_schema_load.sql !!!!

USE flight_weather_dw;

-- Q1: Which hours of the day have the worst departure delays at ATL?
-- OLAP operations: SLICE on Cancellation Reason, then DRILL-DOWN on Time, Part of Day -> Hour.
-- C1 = Roll-up Time (minute -> hour -> part of day); Date, Airline, Destination and Weather to ALL
-- C2 = Slice C1 for Cancellation Reason = 'NONE' (flights that operated)
-- C3 = Drill-down C2 on Time: Part of Day -> Hour
SELECT t.part_of_day, -- C1
       t.hour_of_day, -- C3
       COUNT(*) AS flights,
       ROUND(AVG(f.departure_delay_minutes), 1) AS avg_dep_delay_min,
       ROUND(SUM(SUM(f.departure_delay_minutes)) OVER w
             / SUM(COUNT(f.departure_delay_minutes)) OVER w, 1) AS part_of_day_avg_min,
       RANK() OVER (ORDER BY AVG(f.departure_delay_minutes) DESC) AS worst_rank
FROM fact_flight_performance f
JOIN dim_time t
    ON t.time_key = f.sched_dep_time_key
JOIN dim_cancel_reason c
    ON c.cancel_reason_key = f.cancel_reason_key
WHERE c.cancel_code = 'NONE' -- C2
GROUP BY t.part_of_day, t.hour_of_day -- C3
WINDOW w AS (PARTITION BY t.part_of_day) -- C1 part-of-day average
ORDER BY t.hour_of_day;


-- Q2: How much more often are flights cancelled during hours with inclement weather,
-- such as thunderstorms, freezing rain, or fog?
-- OLAP operation: ROLL-UP on the Weather dimension, inclement reason -> Inclement/Clear -> All flights.
-- C1 = Roll-up Date, Time, Airline, Destination and Cancellation Reason to ALL; Weather by inclement_reason
-- C2 = Roll-up C1 on Weather: inclement_reason -> inclement_flag (Clear / Inclement)
-- C3 = Roll-up C2 on Weather: inclement_flag -> ALL
SELECT CASE WHEN GROUPING(w.inclement_flag) = 1 THEN 'All flights'
            WHEN w.inclement_flag = 1 THEN 'Inclement'
            WHEN w.inclement_flag = 0 THEN 'Clear'
            ELSE 'Unknown'
       END AS weather,
       CASE WHEN GROUPING(w.inclement_reason) = 1 THEN '(subtotal)'
            ELSE w.inclement_reason
       END AS inclement_reason,
       COUNT(*) AS flights,
       SUM(f.cancelled) AS cancelled,
       ROUND(100 * SUM(f.cancelled) / COUNT(*), 1) AS cancel_pct,
       ROUND((SUM(f.cancelled) / COUNT(*)) / MAX(clr.clear_rate), 1) AS times_clear_rate
FROM fact_flight_performance f
JOIN dim_weather w
    ON w.weather_key = f.origin_weather_key
CROSS JOIN (SELECT SUM(f2.cancelled) / COUNT(*) AS clear_rate
            FROM fact_flight_performance f2
            JOIN dim_weather w2
                ON w2.weather_key = f2.origin_weather_key
            WHERE w2.inclement_flag = 0) clr
GROUP BY w.inclement_flag, w.inclement_reason WITH ROLLUP; -- C1 reason rows, C2 and C3 subtotal rows


-- Q3: Of ATL departures with reported delay causes, what share of the delay minutes
-- is attributed to the carrier, the National Airspace System (NAS), weather, late aircraft, and security?
-- OLAP operations: SLICE on Cancellation Reason = 'NONE', then ROLL-UP to ALL.
-- C1 = Slice the base cuboid for Cancellation Reason = 'NONE'
-- C2 = Roll-up C1 on Date, Time, Airline, Destination and Weather to ALL (one total per cause)
-- BTS reports cause minutes only for flights that arrive 15+ minutes late; the denominator
-- is the sum of the five cause columns.
WITH sliced AS (
    SELECT SUM(f.carrier_delay_minutes) AS carrier,
           SUM(f.nas_delay_minutes) AS nas,
           SUM(f.weather_delay_minutes) AS weather,
           SUM(f.late_aircraft_delay_minutes) AS late_aircraft,
           SUM(f.security_delay_minutes) AS security
    FROM fact_flight_performance f
    JOIN dim_cancel_reason c
        ON c.cancel_reason_key = f.cancel_reason_key
    WHERE c.cancel_code = 'NONE' -- C1; no GROUP BY, so C2 rolls up to ALL
),
causes AS (
    SELECT 'Carrier' AS cause, carrier AS delay_minutes FROM sliced
    UNION ALL SELECT 'NAS', nas FROM sliced
    UNION ALL SELECT 'Weather', weather FROM sliced
    UNION ALL SELECT 'Late aircraft', late_aircraft FROM sliced
    UNION ALL SELECT 'Security', security FROM sliced
)
SELECT cause,
       delay_minutes,
       ROUND(100 * delay_minutes / SUM(delay_minutes) OVER (), 1) AS pct_of_cause_minutes
FROM causes
ORDER BY delay_minutes DESC;


-- Q4: Which carriers account for the most late-aircraft delay minutes on flights departing ATL
-- in clear weather, and at what time of day do those minutes build up?
-- OLAP operations: DICE on Weather and Cancellation Reason, then PIVOT Part of Day to columns.
-- C1 = Roll-up Time (minute -> hour -> part of day) and Airline to carrier; Date and Destination to ALL
-- C2 = Dice C1 for Weather inclement_flag = 0 (Clear) and Cancellation Reason = 'NONE' (Not cancelled)
-- C3 = Pivot C2: move Part of Day from rows to columns
SELECT a.reporting_airline,
       a.airline_name,
       -- C3: one column per part of day
       SUM(CASE WHEN t.part_of_day = 'Night' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS night,
       SUM(CASE WHEN t.part_of_day = 'Morning' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS morning,
       SUM(CASE WHEN t.part_of_day = 'Afternoon' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS afternoon,
       SUM(CASE WHEN t.part_of_day = 'Evening' THEN f.late_aircraft_delay_minutes ELSE 0 END) AS evening,
       SUM(f.late_aircraft_delay_minutes) AS late_aircraft_minutes,
       ROUND(100 * SUM(f.late_aircraft_delay_minutes)
             / SUM(SUM(f.late_aircraft_delay_minutes)) OVER (), 1) AS pct_of_late_aircraft
FROM fact_flight_performance f
JOIN dim_time t
    ON t.time_key = f.sched_dep_time_key
JOIN dim_airline a
    ON a.airline_key = f.airline_key
JOIN dim_weather w
    ON w.weather_key = f.origin_weather_key
JOIN dim_cancel_reason c
    ON c.cancel_reason_key = f.cancel_reason_key
WHERE w.inclement_flag = 0 -- C2
    AND c.cancel_code = 'NONE' -- C2
GROUP BY a.reporting_airline, a.airline_name -- C1
ORDER BY late_aircraft_minutes DESC;
