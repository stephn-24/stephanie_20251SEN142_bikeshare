
/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 03_running_daily_demand.sql
  Purpose: Calculate cumulative hourly demand throughout a day.
*/

SELECT
    DTEDAY,
    HR,
    CASUAL + REGISTERED AS TOTAL_RENTALS,
    SUM(CASUAL + REGISTERED) OVER (
        PARTITION BY DTEDAY
        ORDER BY HR
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS CUMULATIVE_RENTALS
FROM HOURLY_RENTAL
WHERE DTEDAY = DATE '2012-09-15'
ORDER BY HR;
