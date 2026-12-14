/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 01_generate_demand_alerts.sql
  Purpose: Generate alerts for hours with high rental demand.
*/

CREATE OR REPLACE PROCEDURE PRC_GENERATE_DEMAND_ALERTS (
    p_start_date    IN DATE,
    p_end_date      IN DATE,
    p_threshold     IN NUMBER,
    p_rows_created  OUT PLS_INTEGER
)
IS
    -- Collections used for bulk processing.
    TYPE t_date_tab IS TABLE OF HOURLY_RENTAL.DTEDAY%TYPE
        INDEX BY PLS_INTEGER;

    TYPE t_hour_tab IS TABLE OF HOURLY_RENTAL.HR%TYPE
        INDEX BY PLS_INTEGER;

    TYPE t_demand_tab IS TABLE OF NUMBER
        INDEX BY PLS_INTEGER;

    v_dates   t_date_tab;
    v_hours   t_hour_tab;
    v_demands t_demand_tab;

    v_batch_size CONSTANT PLS_INTEGER := 500;

    -- Explicit cursor retrieves rental hours meeting the threshold.
    CURSOR c_high_demand IS
        SELECT
            r.DTEDAY,
            r.HR,
            r.CASUAL + r.REGISTERED AS ACTUAL_DEMAND
        FROM HOURLY_RENTAL r
        WHERE r.DTEDAY >= TRUNC(p_start_date)
          AND r.DTEDAY < TRUNC(p_end_date) + 1
          AND r.CASUAL + r.REGISTERED >= p_threshold
          AND NOT EXISTS (
              SELECT 1
              FROM DEMAND_ALERT a
              WHERE a.DTEDAY = r.DTEDAY
                AND a.HR = r.HR
          )
        ORDER BY r.DTEDAY, r.HR;

BEGIN
    -- Initialize the output parameter.
    p_rows_created := 0;

    -- Establish a savepoint before validation or data changes.
    SAVEPOINT sp_generate_alerts;

    -- Validate the input parameters.
    IF p_start_date IS NULL OR p_end_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Start date and end date are required.'
        );
    END IF;

    IF TRUNC(p_start_date) > TRUNC(p_end_date) THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Start date cannot be later than end date.'
        );
    END IF;

    IF p_threshold IS NULL OR p_threshold <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Demand threshold must be greater than zero.'
        );
    END IF;

    -- Open the explicit cursor.
    OPEN c_high_demand;

    LOOP
        -- Fetch records in batches of up to 500.
        FETCH c_high_demand
        BULK COLLECT INTO v_dates, v_hours, v_demands
        LIMIT v_batch_size;

        EXIT WHEN v_dates.COUNT = 0;

        -- Insert the fetched records using FORALL.
        FORALL i IN 1 .. v_dates.COUNT
            INSERT INTO DEMAND_ALERT (
                DTEDAY,
                HR,
                ACTUAL_DEMAND,
                DEMAND_THRESHOLD,
                ALERT_LEVEL,
                ALERT_STATUS
            )
            VALUES (
                v_dates(i),
                v_hours(i),
                v_demands(i),
                p_threshold,
                CASE
                    WHEN v_demands(i) >= p_threshold * 2
                    THEN 'VERY HIGH'
                    ELSE 'HIGH'
                END,
                'OPEN'
            );

        -- Accumulate the number of inserted alerts.
        p_rows_created := p_rows_created + SQL%ROWCOUNT;
    END LOOP;

    CLOSE c_high_demand;

EXCEPTION
    WHEN OTHERS THEN
        -- Close the cursor if it is still open.
        IF c_high_demand%ISOPEN THEN
            CLOSE c_high_demand;
        END IF;

        -- Undo changes made by this procedure.
        ROLLBACK TO sp_generate_alerts;

        p_rows_created := 0;

        RAISE_APPLICATION_ERROR(
            -20004,
            'Could not generate demand alerts: ' || SQLERRM
        );
END;
/
