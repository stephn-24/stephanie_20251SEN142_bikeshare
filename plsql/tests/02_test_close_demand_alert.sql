```sql
/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 02_test_close_demand_alert.sql
  Purpose: Test alert closure, invalid IDs and rollback.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_created   PLS_INTEGER := 0;
    v_closed    PLS_INTEGER := 0;
    v_alert_id  DEMAND_ALERT.ALERT_ID%TYPE;
    v_status    DEMAND_ALERT.ALERT_STATUS%TYPE;
    v_rejected  BOOLEAN := FALSE;
BEGIN
    SAVEPOINT sp_test_close;

    DBMS_OUTPUT.PUT_LINE('===== PROCEDURE 2 TEST =====');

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
            -20151,
            'No temporary alerts were generated.'
        );
    END IF;

    -- Select one temporary alert.
    SELECT ALERT_ID
    INTO v_alert_id
    FROM DEMAND_ALERT
    WHERE DTEDAY = DATE '2011-01-01'
    FETCH FIRST 1 ROW ONLY;

    -- Test successful closure.
    PRC_CLOSE_DEMAND_ALERT(v_alert_id, v_closed);

    SELECT ALERT_STATUS
    INTO v_status
    FROM DEMAND_ALERT
    WHERE ALERT_ID = v_alert_id;

    IF v_status = 'CLOSED' AND v_closed = 1 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Alert closed successfully.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20152,
            'Alert closure failed.'
        );
    END IF;

    -- Test closing the same alert again.
    BEGIN
        PRC_CLOSE_DEMAND_ALERT(v_alert_id, v_closed);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20013 THEN
                v_rejected := TRUE;
            ELSE
                RAISE;
            END IF;
    END;

    IF v_rejected THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Already-closed alert handled correctly.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20153,
            'Already-closed alert was not rejected.'
        );
    END IF;

    -- Test invalid alert ID.
    v_rejected := FALSE;

    BEGIN
        PRC_CLOSE_DEMAND_ALERT(-999999, v_closed);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20011 THEN
                v_rejected := TRUE;
            ELSE
                RAISE;
            END IF;
    END;

    IF v_rejected THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Invalid alert ID handled correctly.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20154,
            'Invalid alert ID was not rejected.'
        );
    END IF;

    -- Restore temporary test data.
    ROLLBACK TO sp_test_close;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Test changes rolled back.'
    );

    DBMS_OUTPUT.PUT_LINE(
        '===== PROCEDURE 2 TEST COMPLETED ====='
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_test_close;
        RAISE;
END;
/
```
