/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 01_test_generate_demand_alerts.sql
  Purpose: Test alert generation and transaction rollback.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_rows_created PLS_INTEGER;
    v_alert_count  PLS_INTEGER;
BEGIN
    SAVEPOINT sp_test_alerts;

    -- Generate alerts for one day using a low test threshold.
    PRC_GENERATE_DEMAND_ALERTS(
        p_start_date   => DATE '2011-01-01',
        p_end_date     => DATE '2011-01-01',
        p_threshold    => 1,
        p_rows_created => v_rows_created
    );

    SELECT COUNT(*)
    INTO v_alert_count
    FROM DEMAND_ALERT
    WHERE DTEDAY = DATE '2011-01-01';

    DBMS_OUTPUT.PUT_LINE(
        'Alerts created: ' || v_rows_created
    );

    DBMS_OUTPUT.PUT_LINE(
        'Alerts found: ' || v_alert_count
    );

    IF v_rows_created > 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Alerts generated successfully.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'CHECK: No new alerts were generated.'
        );
    END IF;

    -- Undo the test data.
    ROLLBACK TO sp_test_alerts;

    SELECT COUNT(*)
    INTO v_alert_count
    FROM DEMAND_ALERT
    WHERE DTEDAY = DATE '2011-01-01';

    DBMS_OUTPUT.PUT_LINE(
        'Alerts remaining after rollback: ' || v_alert_count
    );

    IF v_alert_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Test changes rolled back.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'CHECK: Alerts remain for this date.'
        );
    END IF;

END;
/
