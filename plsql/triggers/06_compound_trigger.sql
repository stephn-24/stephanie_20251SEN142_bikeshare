
/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP: I
PHASE: VI - Advanced Programming and Auditing
FILE: 06_compound_trigger.sql
DESCRIPTION: Creates a compound trigger to enforce
             restrictions and audit HOURLY_RENTAL operations.
RUN AS: STEPHANIE_ADMIN
============================================================
*/

-- ========================================================
-- COMPOUND TRIGGER: HOURLY_RENTAL
--
-- BEFORE STATEMENT:
-- Checks the date restriction before the DML operation.
--
-- AFTER EACH ROW:
-- Counts the rows affected by the operation.
--
-- AFTER STATEMENT:
-- Records the permitted operation in AUDIT_LOG.
-- ========================================================

CREATE OR REPLACE TRIGGER TRG_HOURLY_RENTAL_RULE
FOR INSERT OR UPDATE OR DELETE
ON HOURLY_RENTAL
COMPOUND TRIGGER

    -- Variables shared by all timing sections.
    g_operation     VARCHAR2(10);
    g_rows_affected NUMBER := 0;

    -- ----------------------------------------------------
    -- 1. BEFORE STATEMENT
    -- Determine operation and enforce the date rule.
    -- ----------------------------------------------------

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN
            g_operation := 'INSERT';

        ELSIF UPDATING THEN
            g_operation := 'UPDATE';

        ELSIF DELETING THEN
            g_operation := 'DELETE';
        END IF;

        -- FALSE means that an allowed operation will be
        -- logged later, in the AFTER STATEMENT section.
        PRC_ENFORCE_RULE(
            'HOURLY_RENTAL',
            g_operation,
            FALSE
        );
    END BEFORE STATEMENT;

    -- ----------------------------------------------------
    -- 2. AFTER EACH ROW
    -- Count each affected row.
    -- ----------------------------------------------------

    AFTER EACH ROW IS
    BEGIN
        g_rows_affected := g_rows_affected + 1;
    END AFTER EACH ROW;

    -- ----------------------------------------------------
    -- 3. AFTER STATEMENT
    -- Record the permitted operation.
    -- ----------------------------------------------------

    AFTER STATEMENT IS
    BEGIN
        PRC_LOG_AUDIT(
            'HOURLY_RENTAL',
            g_operation,
            'ALLOWED',
            'PERMITTED_DAY',
            g_rows_affected,
            'Operation permitted and statement completed. '
            || 'Rows affected: '
            || TO_CHAR(g_rows_affected)
        );
    END AFTER STATEMENT;

END TRG_HOURLY_RENTAL_RULE;
/

-- ========================================================
-- 4. VERIFY TRIGGER STATUS
-- ========================================================

SELECT
    TRIGGER_NAME,
    TABLE_NAME,
    STATUS
FROM USER_TRIGGERS
WHERE TRIGGER_NAME = 'TRG_HOURLY_RENTAL_RULE';

-- ========================================================
-- 5. CHECK FOR COMPILATION ERRORS
-- ========================================================

SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE NAME = 'TRG_HOURLY_RENTAL_RULE'
  AND TYPE = 'TRIGGER'
ORDER BY SEQUENCE;
