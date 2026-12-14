/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 04_peak_hour.sql
  Purpose: Find the hour with the highest rental demand on a given date.
*/

CREATE OR REPLACE FUNCTION FN_PEAK_HOUR (
    p_rental_date IN DATE
)
RETURN NUMBER
IS
    v_peak_hour HOURLY_RENTAL.HR%TYPE;
BEGIN
    -- Validate input.
    IF p_rental_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20061,
            'A rental date is required.'
        );
    END IF;

    -- Find the hour with the highest total rentals.
    SELECT HR
    INTO v_peak_hour
    FROM (
        SELECT HR,
               SUM(CASUAL + REGISTERED) AS TOTAL_DEMAND
        FROM HOURLY_RENTAL
        WHERE DTEDAY >= TRUNC(p_rental_date)
          AND DTEDAY < TRUNC(p_rental_date) + 1
        GROUP BY HR
        ORDER BY TOTAL_DEMAND DESC, HR ASC
    )
    WHERE ROWNUM = 1;

    RETURN v_peak_hour;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20062,
            'No rental records exist for the supplied date.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20063,
                'Could not find peak rental hour: ' || SQLERRM
            );
        END IF;
END;
/
