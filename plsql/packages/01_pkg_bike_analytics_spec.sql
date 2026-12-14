/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 01_pkg_bike_analytics_spec.sql
  Purpose: Declare public bike-sharing analytics functions.
*/

CREATE OR REPLACE PACKAGE PKG_BIKE_ANALYTICS
AS
    -- Calculate average demand within a date range.
    FUNCTION AVG_DEMAND (
        p_start_date IN DATE,
        p_end_date   IN DATE
    ) RETURN NUMBER;

    -- Find the busiest rental hour on a given date.
    FUNCTION PEAK_HOUR (
        p_rental_date IN DATE
    ) RETURN NUMBER;

    -- Classify demand using a supplied threshold.
    FUNCTION DEMAND_LEVEL (
        p_actual_demand IN NUMBER,
        p_threshold     IN NUMBER
    ) RETURN VARCHAR2;

END PKG_BIKE_ANALYTICS;
/
