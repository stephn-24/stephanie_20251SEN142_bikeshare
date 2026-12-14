
/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 01_total_rentals.sql
  Purpose: Calculate total rentals for a specific rental record.
*/

CREATE OR REPLACE FUNCTION FN_TOTAL_RENTALS (
    p_instant IN HOURLY_RENTAL.INSTANT%TYPE
)
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    -- Validate the input.
    IF p_instant IS NULL OR p_instant <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20031,
            'A valid rental record ID is required.'
        );
    END IF;

    -- Calculate total rentals.
    SELECT CASUAL + REGISTERED
    INTO v_total
    FROM HOURLY_RENTAL
    WHERE INSTANT = p_instant;

    RETURN v_total;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(
            -20032,
            'No rental record exists with the supplied ID.'
        );

    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(
            -20033,
            'More than one rental record was found.'
        );

    WHEN OTHERS THEN
        -- Preserve application errors raised by this function.
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20034,
                'Could not calculate total rentals: ' || SQLERRM
            );
        END IF;
END;
/
