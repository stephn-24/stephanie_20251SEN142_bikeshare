
-- ============================================================
-- Project: Bike-Sharing Demand Analysis and Operational
--          Decision Support System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Student: Uwakowe Stephanie
-- Student ID: 20251SEN142
-- Group: I
-- Phase: VI - Advanced Programming and Auditing
-- File: 09C_trace_two_dml_transactions.sql
-- Purpose: Trace two separate committed DML transactions.
--          Transaction 1: INSERT into DEMAND_ALERT.
--          Transaction 2: UPDATE the inserted DEMAND_ALERT.
--          Remove the temporary test record after tracing.
-- ============================================================

SET SERVEROUTPUT ON;

VARIABLE v_alert_id NUMBER;

-- Identify the trace file.
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'PHASE6_DML';

-- ------------------------------------------------------------
-- TRANSACTION 1: INSERT a temporary demand alert
-- Simulate Saturday, 19 December 2026.
-- ------------------------------------------------------------

BEGIN
    PKG_BIKE_CLOCK.SET_TEST_DATE(DATE '2026-12-19');

    DBMS_SESSION.SESSION_TRACE_ENABLE(
        WAITS => TRUE,
        BINDS => FALSE
    );

    INSERT INTO DEMAND_ALERT (
        DTEDAY,
        HR,
        ACTUAL_DEMAND,
        DEMAND_THRESHOLD,
        ALERT_LEVEL,
        ALERT_STATUS
    )
    VALUES (
        DATE '2011-01-01',
        0,
        900,
        500,
        'HIGH',
        'OPEN'
    )
    RETURNING ALERT_ID INTO :v_alert_id;

    COMMIT;

    DBMS_SESSION.SESSION_TRACE_DISABLE;

    DBMS_OUTPUT.PUT_LINE(
        'TRANSACTION 1: INSERT committed successfully.'
    );
    DBMS_OUTPUT.PUT_LINE(
        'Temporary ALERT_ID = ' || :v_alert_id
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_SESSION.SESSION_TRACE_DISABLE;
        PKG_BIKE_CLOCK.CLEAR_TEST_DATE;
        RAISE;
END;
/

-- ------------------------------------------------------------
-- TRANSACTION 2: UPDATE the same temporary demand alert
-- This is a separate committed transaction.
-- ------------------------------------------------------------

BEGIN
    DBMS_SESSION.SESSION_TRACE_ENABLE(
        WAITS => TRUE,
        BINDS => FALSE
    );

    UPDATE DEMAND_ALERT
       SET ALERT_STATUS = 'CLOSED',
           ACTUAL_DEMAND = 950
     WHERE ALERT_ID = :v_alert_id;

    IF SQL%ROWCOUNT <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20601,
            'Expected exactly one temporary alert to be updated.'
        );
    END IF;

    COMMIT;

    DBMS_SESSION.SESSION_TRACE_DISABLE;

    DBMS_OUTPUT.PUT_LINE(
        'TRANSACTION 2: UPDATE committed successfully.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_SESSION.SESSION_TRACE_DISABLE;
        PKG_BIKE_CLOCK.CLEAR_TEST_DATE;
        RAISE;
END;
/

-- ------------------------------------------------------------
-- CLEANUP: Remove the temporary record after tracing.
-- Cleanup is deliberately outside the two traced transactions.
-- ------------------------------------------------------------

BEGIN
    DELETE FROM DEMAND_ALERT
     WHERE ALERT_ID = :v_alert_id;

    IF SQL%ROWCOUNT <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20602,
            'Temporary alert cleanup did not remove one row.'
        );
    END IF;

    COMMIT;

    PKG_BIKE_CLOCK.CLEAR_TEST_DATE;

    DBMS_OUTPUT.PUT_LINE(
        'CLEANUP: Temporary alert removed successfully.'
    );
    DBMS_OUTPUT.PUT_LINE(
        'Simulated date cleared.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        PKG_BIKE_CLOCK.CLEAR_TEST_DATE;
        RAISE;
END;
/

-- Display the generated trace-file location.
SELECT NAME, VALUE
FROM V$DIAG_INFO
WHERE NAME IN ('Diag Trace', 'Default Trace File');

-- Confirm the temporary alert no longer exists.
SELECT COUNT(*) AS REMAINING_TEST_ROWS
FROM DEMAND_ALERT
WHERE ALERT_ID = :v_alert_id;

-- Show audit records for the test operations.
SELECT
    LOG_ID,
    DB_USER,
    TABLE_NAME,
    OPERATION,
    RESULT,
    EFFECTIVE_DATE,
    TEST_MODE,
    MESSAGE
FROM AUDIT_LOG
WHERE TABLE_NAME = 'DEMAND_ALERT'
  AND ACTION_TIME >= SYSTIMESTAMP - INTERVAL '30' MINUTE
ORDER BY LOG_ID;
