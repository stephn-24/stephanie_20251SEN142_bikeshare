
-- ============================================================
-- PROJECT : Bike-Sharing Demand Analysis and Operational
--           Decision Support System
-- COURSE  : INSY 8311 - Database Development with PL/SQL
-- STUDENT : Uwakowe Stephanie
-- ID      : 20251SEN142
-- GROUP   : I
-- PHASE   : VI - Advanced Programming and Auditing
-- FILE    : 08D_sql_injection_protection.sql
-- PURPOSE : Demonstrate SQL injection protection using
--           parameterized SQL and bind variables.
-- ============================================================

SET SERVEROUTPUT ON
SET LINESIZE 180

PROMPT
PROMPT ==========================================
PROMPT SQL INJECTION PROTECTION TEST
PROMPT ==========================================

-- Confirm the database session.

SELECT
    SYS_CONTEXT('USERENV', 'SESSION_USER') AS SESSION_USER,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS PDB_NAME
FROM DUAL;

DECLARE
    V_USER_INPUT VARCHAR2(100);
    V_RESULT     NUMBER;
BEGIN
    -- Harmless test input resembling an injection attempt.
    V_USER_INPUT := ''' OR ''1''=''1';

    DBMS_OUTPUT.PUT_LINE(
        'Test input: ' || V_USER_INPUT
    );

    -- The input is passed as a bind variable.
    -- It is treated as data, not executable SQL.

    EXECUTE IMMEDIATE
        'SELECT COUNT(*)
           FROM DEMAND_ALERT
          WHERE ALERT_STATUS = :input_value'
    INTO V_RESULT
    USING V_USER_INPUT;

    DBMS_OUTPUT.PUT_LINE(
        'Query executed successfully using a bind variable.'
    );

    DBMS_OUTPUT.PUT_LINE(
        'Rows matching the complete input value: ' || V_RESULT
    );

    IF V_RESULT = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: The input was treated as a literal value.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'CHECK: Matching rows were found; inspect the data.'
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'TEST ERROR: ' || SQLCODE || ' - ' || SQLERRM
        );
        RAISE;
END;
/

PROMPT
PROMPT ==========================================
PROMPT SQL INJECTION TEST COMPLETED
PROMPT ==========================================
