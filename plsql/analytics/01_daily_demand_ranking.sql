/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 01_daily_demand_ranking.sql
  Purpose: Rank days according to total rental demand.
*/

SELECT
    DTEDAY,
    SUM(CASUAL + REGISTERED) AS TOTAL_RENTALS,
    RANK() OVER (
        ORDER BY SUM(CASUAL + REGISTERED) DESC
    ) AS DEMAND_RANK
FROM HOURLY_RENTAL
GROUP BY DTEDAY
ORDER BY DEMAND_RANK, DTEDAY;
