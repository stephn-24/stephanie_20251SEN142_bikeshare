
-- ============================================================
-- PROJECT : Bike-Sharing Demand Analysis and Operational
--           Decision Support System
-- COURSE  : INSY 8311 - Database Development with PL/SQL
-- STUDENT : Uwakowe Stephanie
-- ID      : 20251SEN142
-- GROUP   : I
-- PHASE   : VI - Advanced Programming and Auditing
-- FILE    : 08C_test_restricted_user_access.sql
-- PURPOSE : Verify that a restricted application user cannot
--           read or modify protected project tables.
-- ============================================================

SET SERVEROUTPUT ON
SET LINESIZE 180

PROMPT
PROMPT ==========================================
PROMPT RESTRICTED USER ACCESS CONTROL TEST
PROMPT ==========================================

PROMPT
PROMPT 1. VERIFY CURRENT CONNECTION

SELECT
    SYS_CONTEXT('USERENV', 'SESSION_USER') AS SESSION_USER,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS PDB_NAME
FROM DUAL;

PROMPT
PROMPT 2. TEST TABLE ACCESS

DECLARE
    PROCEDURE TEST_ACCESS(
        P_TEST_NAME IN VARCHAR2,
        P_SQL       IN VARCHAR2
    )
    IS
    BEGIN
        EXECUTE IMMEDIATE P_SQL;

        DBMS_OUTPUT.PUT_LINE(
            'FAIL: ' || P_TEST_NAME ||
            ' unexpectedly succeeded.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE IN (-942, -1031) THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: ' || P_TEST_NAME ||
                    ' was blocked by database privileges.'
                );
                DBMS_OUTPUT.PUT_LINE(
                    '      Oracle error: ' || SQLCODE
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED ERROR: ' || P_TEST_NAME
                );
                DBMS_OUTPUT.PUT_LINE(
                    '      ' || SQLCODE || ': ' || SQLERRM
                );
            END IF;
    END TEST_ACCESS;

BEGIN
    -- Read access
    TEST_ACCESS(
        'SELECT from DEMAND_ALERT',
        'SELECT COUNT(*) FROM DEMAND_ALERT'
    );

    -- Insert access
    TEST_ACCESS(
        'INSERT into DEMAND_ALERT',
        'INSERT INTO DEMAND_ALERT
         (DTEDAY, HR, ACTUAL_DEMAND, DEMAND_THRESHOLD,
          ALERT_LEVEL, ALERT_STATUS, CREATED_AT)
         VALUES
         (DATE ''2026-12-19'', 0, 10, 5,
          ''HIGH'', ''OPEN'', SYSTIMESTAMP)'
    );

    -- Update access
    TEST_ACCESS(
        'UPDATE DEMAND_ALERT',
        'UPDATE DEMAND_ALERT
         SET ALERT_STATUS = ''CLOSED''
         WHERE ALERT_ID = 461'
    );

    -- Delete access
    TEST_ACCESS(
        'DELETE from DEMAND_ALERT',
        'DELETE FROM DEMAND_ALERT
         WHERE ALERT_ID = 461'
    );

END;
/

PROMPT
PROMPT ==========================================
PROMPT ACCESS CONTROL TEST FINISHED
PROMPT ==========================================
