/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP: I
PHASE: VI - Advanced Programming and Auditing
FILE: 04_audit_and_enforce_procedures.sql
DESCRIPTION: Creates audit logging and DML enforcement
             procedures for weekday and public holiday rules.
RUN AS: STEPHANIE_ADMIN
============================================================
*/

-- ========================================================
-- 1. PROCEDURE: PRC_LOG_AUDIT
-- Records an operation in AUDIT_LOG.
-- Uses an autonomous transaction so the audit record
-- can survive a rollback of the original DML transaction.
-- ========================================================

CREATE OR REPLACE PROCEDURE PRC_LOG_AUDIT (
    p_table_name    IN VARCHAR2,
    p_operation     IN VARCHAR2,
    p_result        IN VARCHAR2,
    p_reason        IN VARCHAR2,
    p_rows_affected IN NUMBER DEFAULT NULL,
    p_message       IN VARCHAR2 DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO AUDIT_LOG (
        DB_USER,
        OS_USER,
        ACTION_TIME,
        TABLE_NAME,
        OPERATION,
        RESULT,
        REASON,
        ROWS_AFFECTED,
        EFFECTIVE_DATE,
        TEST_MODE,
        MESSAGE
    )
    VALUES (
        SYS_CONTEXT('USERENV', 'SESSION_USER'),
        SYS_CONTEXT('USERENV', 'OS_USER'),
        SYSTIMESTAMP,
        UPPER(p_table_name),
        UPPER(p_operation),
        UPPER(p_result),
        UPPER(p_reason),
        p_rows_affected,
        PKG_BIKE_CLOCK.TODAY,
        PKG_BIKE_CLOCK.IS_TEST_MODE,
        p_message
    );

    -- Commit the audit record independently.
    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;

        RAISE_APPLICATION_ERROR(
            -20504,
            'Audit logging failed: ' || SQLERRM
        );
END PRC_LOG_AUDIT;
/

-- ========================================================
-- 2. PROCEDURE: PRC_ENFORCE_RULE
-- Checks whether the current effective date allows DML.
--
-- WEEKDAY: Operations are denied.
-- HOLIDAY: Operations are denied.
-- ALLOWED: Operations are permitted.
--
-- p_log_allowed:
-- TRUE  = Log permitted operations immediately.
-- FALSE = Let a compound trigger log after the statement.
-- ========================================================

CREATE OR REPLACE PROCEDURE PRC_ENFORCE_RULE (
    p_table_name  IN VARCHAR2,
    p_operation   IN VARCHAR2,
    p_log_allowed IN BOOLEAN DEFAULT TRUE
)
IS
    v_status  VARCHAR2(20);
    v_message VARCHAR2(400);
BEGIN
    -- Determine whether today's effective date is restricted.
    v_status := FN_IS_RESTRICTED_DAY(PKG_BIKE_CLOCK.TODAY);

    -- ----------------------------------------------------
    -- CASE 1: WEEKDAY - DENY THE OPERATION
    -- ----------------------------------------------------

    IF v_status = 'WEEKDAY' THEN

        v_message :=
            'Operation denied: INSERT, UPDATE and DELETE '
            || 'are not permitted from Monday to Friday. '
            || 'Please try again on a non-holiday weekend day.';

        -- Record the denied attempt before raising the error.
        PRC_LOG_AUDIT(
            p_table_name,
            p_operation,
            'DENIED',
            'WEEKDAY',
            0,
            v_message
        );

        RAISE_APPLICATION_ERROR(-20501, v_message);

    -- ----------------------------------------------------
    -- CASE 2: PUBLIC HOLIDAY - DENY THE OPERATION
    -- ----------------------------------------------------

    ELSIF v_status = 'HOLIDAY' THEN

        v_message :=
            'Operation denied: INSERT, UPDATE and DELETE '
            || 'are not permitted on public holidays. '
            || 'Please try again on a non-holiday weekend day.';

        -- Record the denied attempt before raising the error.
        PRC_LOG_AUDIT(
            p_table_name,
            p_operation,
            'DENIED',
            'HOLIDAY',
            0,
            v_message
        );

        RAISE_APPLICATION_ERROR(-20502, v_message);

    -- ----------------------------------------------------
    -- CASE 3: PERMITTED WEEKEND - ALLOW THE OPERATION
    -- ----------------------------------------------------

    ELSIF v_status = 'ALLOWED' THEN

        -- Simple triggers log permitted operations here.
        -- The compound trigger can defer logging until
        -- AFTER STATEMENT by setting p_log_allowed to FALSE.

        IF p_log_allowed THEN
            PRC_LOG_AUDIT(
                p_table_name,
                p_operation,
                'ALLOWED',
                'PERMITTED_DAY',
                NULL,
                'Operation permitted on a non-holiday weekend.'
            );
        END IF;

    END IF;

EXCEPTION
    WHEN OTHERS THEN
        -- Preserve the intended weekday and holiday errors.
        IF SQLCODE IN (-20501, -20502, -20504) THEN
            RAISE;
        END IF;

        -- Do not silently ignore unexpected enforcement errors.
        RAISE_APPLICATION_ERROR(
            -20505,
            'DML enforcement failed: ' || SQLERRM
        );
END PRC_ENFORCE_RULE;
/

-- ========================================================
-- 3. VERIFY PROCEDURE COMPILATION
-- ========================================================

SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN (
    'PRC_LOG_AUDIT',
    'PRC_ENFORCE_RULE'
)
ORDER BY OBJECT_NAME;

-- ========================================================
-- 4. CHECK FOR COMPILATION ERRORS
-- ========================================================

SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE NAME IN (
    'PRC_LOG_AUDIT',
    'PRC_ENFORCE_RULE'
)
ORDER BY NAME, SEQUENCE;
