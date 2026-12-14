/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 03_test_delete_alerts_by_date.sql
  Purpose: Test alert deletion and transaction rollback.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_rows_created PLS_INTEGER := 0;
    v_rows_deleted PLS_INTEGER := 0;
    v_remaining    PLS_INTEGER := 0;

BEGIN
    SAVEPOINT sp_test_delete;

    DBMS_OUTPUT.PUT_LINE('===== PROCEDURE 3 TEST =====');

    -- Generate temporary alerts.
    PRC_GENERATE_DEMAND_ALERTS(
        p_start_date   => DATE '2011-01-01',
        p_end_date     => DATE '2011-01-01',
        p_threshold    => 1,
        p_rows_created => v_rows_created
    );

    DBMS_OUTPUT.PUT_LINE(
        'Temporary alerts generated: ' || v_rows_created
    );

    -- Delete the temporary alerts.
    PRC_DELETE_ALERTS_BY_DATE(
        p_start_date   => DATE '2011-01-01',
        p_end_date     => DATE '2011-01-01',
        p_rows_deleted => v_rows_deleted
    );

    DBMS_OUTPUT.PUT_LINE(
        'Alerts deleted: ' || v_rows_deleted
    );

    -- Verify that the alerts were deleted.
    SELECT COUNT(*)
    INTO v_remaining
    FROM DEMAND_ALERT
    WHERE DTEDAY = DATE '2011-01-01';

    DBMS_OUTPUT.PUT_LINE(
        'Alerts remaining after deletion: ' || v_remaining
    );

    IF v_rows_created > 0
       AND v_rows_deleted = v_rows_created
       AND v_remaining = 0 THEN

        DBMS_OUTPUT.PUT_LINE(
            'PASS: Demand alerts deleted successfully.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20111,
            'FAIL: Alert deletion test did not pass.'
        );
    END IF;

    -- Restore all temporary test data.
    ROLLBACK TO sp_test_delete;

    SELECT COUNT(*)
    INTO v_remaining
    FROM DEMAND_ALERT
    WHERE DTEDAY = DATE '2011-01-01';

    DBMS_OUTPUT.PUT_LINE(
        'Alerts remaining after rollback: ' || v_remaining
    );

    IF v_remaining = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Test changes rolled back successfully.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20112,
            'FAIL: Test records remain after rollback.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('===== TEST COMPLETED =====');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_test_delete;
        RAISE;
END;
/
