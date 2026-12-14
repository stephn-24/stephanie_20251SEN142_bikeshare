```sql
/*
Project: Bike-Sharing Demand Analysis and Operational Decision Support System
Student: Uwakowe Stephanie
Student ID: 20251SEN142
Group: I
Script: 11_analysis_queries.sql

Purpose:
Demonstrate SQL JOINs, GROUP BY, subqueries, and views
using the normalized bike-sharing database.
*/

-- 1. JOIN: Hourly rentals with date, hour, season, and weather details
SELECT
    r.INSTANT,
    r.DTEDAY,
    h.HR,
    s.SEASON_NAME,
    w.DESCRIPTION AS WEATHER_DESCRIPTION,
    r.CASUAL,
    r.REGISTERED,
    (r.CASUAL + r.REGISTERED) AS TOTAL_RENTALS
FROM HOURLY_RENTAL r
JOIN DATE_DIM d
    ON r.DTEDAY = d.DTEDAY
JOIN SEASON s
    ON d.SEASON_ID = s.SEASON_ID
JOIN HOUR_DIM h
    ON r.HR = h.HR
JOIN WEATHER_SITUATION w
    ON r.WEATHER_ID = w.WEATHER_ID
ORDER BY r.DTEDAY, h.HR;


-- 2. GROUP BY: Total rentals by season
SELECT
    s.SEASON_NAME,
    SUM(r.CASUAL + r.REGISTERED) AS TOTAL_RENTALS
FROM HOURLY_RENTAL r
JOIN DATE_DIM d
    ON r.DTEDAY = d.DTEDAY
JOIN SEASON s
    ON d.SEASON_ID = s.SEASON_ID
GROUP BY s.SEASON_NAME
ORDER BY TOTAL_RENTALS DESC;


-- 3. GROUP BY: Average rentals by hour
SELECT
    HR,
    ROUND(AVG(CASUAL + REGISTERED), 2) AS AVERAGE_RENTALS
FROM HOURLY_RENTAL
GROUP BY HR
ORDER BY HR;


-- 4. SUBQUERY: Find hours whose average rentals
-- are higher than the overall average hourly rentals
SELECT
    HR,
    ROUND(AVG(CASUAL + REGISTERED), 2) AS AVERAGE_RENTALS
FROM HOURLY_RENTAL
GROUP BY HR
HAVING AVG(CASUAL + REGISTERED) >
       (SELECT AVG(CASUAL + REGISTERED)
        FROM HOURLY_RENTAL)
ORDER BY AVERAGE_RENTALS DESC;


-- 5. SUBQUERY: Find dates with daily rentals
-- higher than the average daily rentals
SELECT
    DTEDAY,
    DAILY_RENTALS
FROM VW_DAILY_DEMAND
WHERE DAILY_RENTALS >
      (SELECT AVG(DAILY_RENTALS)
       FROM VW_DAILY_DEMAND)
ORDER BY DAILY_RENTALS DESC;


-- 6. VIEW: Display hourly demand report
SELECT *
FROM VW_HOURLY_DEMAND
WHERE ROWNUM <= 20;


-- 7. VIEW: Display daily demand summary
SELECT *
FROM VW_DAILY_DEMAND
ORDER BY DTEDAY;


-- 8. VIEW: Display seasonal demand summary
SELECT *
FROM VW_SEASONAL_DEMAND
ORDER BY TOTAL_RENTALS DESC;


-- 9. VIEW: Confirm protected read-only view
SELECT *
FROM VW_RENTAL_READ_ONLY
WHERE ROWNUM <= 10;
```
