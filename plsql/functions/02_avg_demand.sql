/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 02_avg_demand.sql
  Purpose: Calculate average hourly rental demand within a date range.
*/

CREATE OR REPLACE FUNCTION FN_AVG_DEMAND (
    p_start_date IN DATE,
    p_end_date   IN DATE
)
RETURN NUMBER
IS
    v_average_demand NUMBER;
BEGIN
    -- Validate the date inputs.
    IF p_start_date IS NULL OR p_end_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20041,
            'Both start date and end date are required.'
        );
    END IF;

    IF TRUNC(p_start_date) > TRUNC(p_end_date) THEN
        RAISE_APPLICATION_ERROR(
            -20042,
            'Start date cannot be later than end date.'
        );
    END IF;

    -- Calculate average hourly demand.
    SELECT AVG(CASUAL + REGISTERED)
    INTO v_average_demand
    FROM HOURLY_RENTAL
    WHERE DTEDAY >= TRUNC(p_start_date)
      AND DTEDAY < TRUNC(p_end_date) + 1;

    -- Handle a date range with no rental records.
    IF v_average_demand IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20043,
            'No rental records exist within the supplied date range.'
        );
    END IF;

    RETURN ROUND(v_average_demand, 2);

EXCEPTION
    WHEN OTHERS THEN
        -- Preserve application errors raised by this function.
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20044,
                'Could not calculate average demand: ' || SQLERRM
            );
        END IF;
END;
/
