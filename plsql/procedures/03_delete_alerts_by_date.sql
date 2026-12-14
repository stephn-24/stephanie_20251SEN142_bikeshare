/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 03_delete_alerts_by_date.sql
  Purpose: Delete demand alerts within a specified date range.
*/

CREATE OR REPLACE PROCEDURE PRC_DELETE_ALERTS_BY_DATE (
    p_start_date   IN DATE,
    p_end_date     IN DATE,
    p_rows_deleted OUT PLS_INTEGER
)
IS
BEGIN
    p_rows_deleted := 0;

    SAVEPOINT sp_delete_alerts;

    -- Validate the dates.
    IF p_start_date IS NULL OR p_end_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20021,
            'Start date and end date are required.'
        );
    END IF;

    IF TRUNC(p_start_date) > TRUNC(p_end_date) THEN
        RAISE_APPLICATION_ERROR(
            -20022,
            'Start date cannot be later than end date.'
        );
    END IF;

    -- Delete alerts within the inclusive date range.
    DELETE FROM DEMAND_ALERT
    WHERE DTEDAY >= TRUNC(p_start_date)
      AND DTEDAY < TRUNC(p_end_date) + 1;

    p_rows_deleted := SQL%ROWCOUNT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_delete_alerts;
        p_rows_deleted := 0;

        RAISE_APPLICATION_ERROR(
            -20023,
            'Could not delete demand alerts: ' || SQLERRM
        );
END;
/
