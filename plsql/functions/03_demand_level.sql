/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 03_demand_level.sql
  Purpose: Classify rental demand based on a supplied threshold.
*/

CREATE OR REPLACE FUNCTION FN_DEMAND_LEVEL (
    p_actual_demand IN NUMBER,
    p_threshold     IN NUMBER
)
RETURN VARCHAR2
IS
BEGIN
    -- Validate inputs.
    IF p_actual_demand IS NULL OR p_actual_demand < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20051,
            'Actual demand must be zero or greater.'
        );
    END IF;

    IF p_threshold IS NULL OR p_threshold <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20052,
            'Demand threshold must be greater than zero.'
        );
    END IF;

    -- Classify demand.
    IF p_actual_demand >= p_threshold * 2 THEN
        RETURN 'VERY HIGH';
    ELSIF p_actual_demand >= p_threshold THEN
        RETURN 'HIGH';
    ELSE
        RETURN 'NORMAL';
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20053,
                'Could not classify demand: ' || SQLERRM
            );
        END IF;
END;
/
