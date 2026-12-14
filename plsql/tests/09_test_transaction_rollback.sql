
/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 09_test_transaction_rollback.sql
  Purpose: Verify that failed operations leave no changes.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_created PLS_INTEGER := 0;
    v_closed  PLS_INTEGER := 0;
    v_alert_id DEMAND_ALERT.ALERT_ID%TYPE;
    v_before  PLS_INTEGER;
    v_after   PLS_INTEGER;
BEGIN
    -- Record the original number of alerts.
    SELECT COUNT(*)
    INTO v_before
    FROM DEMAND_ALERT;

    SAVEPOINT sp_transaction_test;

    -- Generate temporary alerts.
    PRC_GENERATE_DEMAND_ALERTS(
        DATE '2011-01-01',
        DATE '2011-01-01',
        1,
        v_created
    );

    DBMS_OUTPUT.PUT_LINE(
        'Temporary alerts generated: ' || v_created
    );

    IF v_created = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20101,
            'Test could not generate temporary alerts.'
        );
    END IF;

    -- Select one temporary alert.
    SELECT ALERT_ID
    INTO v_alert_id
    FROM DEMAND_ALERT
    WHERE DTEDAY = DATE '2011-01-01'
    FETCH FIRST 1 ROW ONLY;

    -- Close the selected alert successfully.
    PRC_CLOSE_DEMAND_ALERT(v_alert_id, v_closed);

    DBMS_OUTPUT.PUT_LINE(
        'Temporary alerts closed: ' || v_closed
    );

    -- Deliberately attempt to close a nonexistent alert.
    BEGIN
        PRC_CLOSE_DEMAND_ALERT(-999999, v_closed);

        RAISE_APPLICATION_ERROR(
            -20102,
            'Expected invalid alert ID error was not raised.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20102 THEN
                RAISE;
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'Expected error handled: ' || SQLERRM
                );
            END IF;
    END;

    -- Undo all changes made during this test.
    ROLLBACK TO sp_transaction_test;

    SELECT COUNT(*)
    INTO v_after
    FROM DEMAND_ALERT;

    DBMS_OUTPUT.PUT_LINE(
        'Alerts before test: ' || v_before
    );

    DBMS_OUTPUT.PUT_LINE(
        'Alerts after rollback: ' || v_after
    );

    IF v_before = v_after THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Database alert count restored after rollback.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20103,
            'FAIL: Alert count differs after rollback.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        '===== TRANSACTION TEST COMPLETED ====='
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_transaction_test;
        RAISE;
END;
/
