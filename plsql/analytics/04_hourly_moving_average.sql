
/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 04_hourly_moving_average.sql
  Purpose: Calculate a three-row moving average of hourly demand.
*/

SELECT
    DTEDAY,
    HR,
    CASUAL + REGISTERED AS TOTAL_RENTALS,
    ROUND(
        AVG(CASUAL + REGISTERED) OVER (
            PARTITION BY DTEDAY
            ORDER BY HR
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS MOVING_AVERAGE
FROM HOURLY_RENTAL
WHERE DTEDAY = DATE '2012-09-15'
ORDER BY HR;
