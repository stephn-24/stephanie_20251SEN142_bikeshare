/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 02_hourly_demand_comparison.sql
  Purpose: Compare hourly demand with the previous hour.
*/

SELECT
    DTEDAY,
    HR,
    CASUAL + REGISTERED AS TOTAL_RENTALS,
    LAG(CASUAL + REGISTERED) OVER (
        PARTITION BY DTEDAY
        ORDER BY HR
    ) AS PREVIOUS_HOUR_RENTALS,
    (CASUAL + REGISTERED)
      - LAG(CASUAL + REGISTERED) OVER (
            PARTITION BY DTEDAY
            ORDER BY HR
        ) AS DEMAND_CHANGE
FROM HOURLY_RENTAL
WHERE DTEDAY = DATE '2012-09-15'
ORDER BY HR;
