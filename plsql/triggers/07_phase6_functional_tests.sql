
/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP: I
PHASE: VI - Advanced Programming and Auditing
FILE: 07_phase6_functional_tests.sql
DESCRIPTION: Tests weekday restrictions, weekend permission,
             public holiday restrictions and audit logging.
RUN AS: STEPHANIE_ADMIN
============================================================
*/

SET SERVEROUTPUT ON;

-- Preserve any existing uncommitted work.
SAVEPOINT PHASE6_TEST_START;

-- ========================================================
-- 1. WEEKDAY TESTS
-- Expected: INSERT, UPDATE and DELETE are denied.
-- Effective date: Wednesday, 16 December 2026.
-- ========================================================

BEGIN
    PKG_BIKE_CLOCK.SET_TEST_DATE(DATE '2026-12-16');

    DBMS_OUTPUT.PUT_LINE('--- WEEKDAY TESTS ---');
    DBMS_OUTPUT.PUT_LINE(
        'Simulated date: ' ||
        TO_CHAR(PKG_BIKE_CLOCK.TODAY, 'DD-MON-YYYY')
    );

    -- INSERT test on DEMAND_ALERT.
    BEGIN
        INSERT INTO DEMAND_ALERT (
            DTEDAY,
            HR,
            ACTUAL_DEMAND,
            DEMAND_THRESHOLD,
            ALERT_LEVEL,
            ALERT_STATUS,
            CREATED_AT
        )
        VALUES (
            DATE '2011-09-24',
            0,
            20,
            10,
            'HIGH',
            'OPEN',
            SYSTIMESTAMP
        );

        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Weekday INSERT was unexpectedly allowed.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20501 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: Weekday INSERT denied.'
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED INSERT ERROR: ' || SQLERRM
                );
            END IF;
    END;

    -- UPDATE test on DEMAND_ALERT.
    BEGIN
        UPDATE DEMAND_ALERT
        SET ALERT_STATUS = 'CLOSED'
        WHERE ALERT_ID = -999999;

        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Weekday UPDATE was unexpectedly allowed.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20501 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: Weekday UPDATE denied.'
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED UPDATE ERROR: ' || SQLERRM
                );
            END IF;
    END;

    -- DELETE test on DEMAND_ALERT.
    BEGIN
        DELETE FROM DEMAND_ALERT
        WHERE ALERT_ID = -999999;

        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Weekday DELETE was unexpectedly allowed.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20501 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: Weekday DELETE denied.'
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED DELETE ERROR: ' || SQLERRM
                );
            END IF;
    END;

    -- Test weekday restriction on compound trigger.
    BEGIN
        UPDATE HOURLY_RENTAL
        SET CASUAL = CASUAL
        WHERE INSTANT = -999999;

        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Compound-trigger UPDATE unexpectedly allowed.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20501 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: HOURLY_RENTAL weekday UPDATE denied.'
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'UNEXPECTED COMPOUND TRIGGER ERROR: ' || SQLERRM
                );
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('Weekday tests completed.');
END;
/

-- ========================================================
-- 2. NORMAL WEEKEND TEST
-- Expected: INSERT is allowed.
-- Effective date: Saturday, 19 December 2026.
-- The test INSERT is rolled back to preserve table data.
-- The autonomous audit record remains.
-- ========================================================

BEGIN
    PKG_BIKE_CLOCK.SET_TEST_DATE(DATE '2026-12-19');

    DBMS_OUTPUT.PUT_LINE('--- NORMAL WEEKEND TEST ---');

    INSERT INTO DEMAND_ALERT (
        DTEDAY,
        HR,
        ACTUAL_DEMAND,
        DEMAND_THRESHOLD,
        ALERT_LEVEL,
        ALERT_STATUS,
        CREATED_AT
    )
    VALUES (
        DATE '2011-09-24',
        0,
        20,
        10,
        'HIGH',
        'OPEN',
        SYSTIMESTAMP
    );

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Normal weekend INSERT was allowed.'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'UNEXPECTED WEEKEND INSERT ERROR: ' || SQLERRM
        );
END;
/

-- Test the compound trigger on the permitted weekend.
BEGIN
    -- UPDATE matching no rows: verifies statement-level trigger.
    UPDATE HOURLY_RENTAL
    SET CASUAL = CASUAL
    WHERE INSTANT = -999999;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: HOURLY_RENTAL weekend UPDATE permitted.'
    );

    -- DELETE matching no rows: verifies statement-level trigger.
    DELETE FROM HOURLY_RENTAL
    WHERE INSTANT = -999999;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: HOURLY_RENTAL weekend DELETE permitted.'
    );

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'UNEXPECTED COMPOUND TRIGGER ERROR: ' || SQLERRM
        );
END;
/

-- ========================================================
-- 3. PUBLIC HOLIDAY TEST
-- Expected: INSERT is denied.
-- Effective date: Friday, 25 December 2026.
-- ========================================================

BEGIN
    PKG_BIKE_CLOCK.SET_TEST_DATE(DATE '2026-12-25');

    DBMS_OUTPUT.PUT_LINE('--- PUBLIC HOLIDAY TEST ---');

    INSERT INTO DEMAND_ALERT (
        DTEDAY,
        HR,
        ACTUAL_DEMAND,
        DEMAND_THRESHOLD,
        ALERT_LEVEL,
        ALERT_STATUS,
        CREATED_AT
    )
    VALUES (
        DATE '2011-09-24',
        0,
        20,
        10,
        'HIGH',
        'OPEN',
        SYSTIMESTAMP
    );

    DBMS_OUTPUT.PUT_LINE(
        'ERROR: Public holiday INSERT was unexpectedly allowed.'
    );

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20502 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Public holiday INSERT denied.'
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'UNEXPECTED HOLIDAY ERROR: ' || SQLERRM
            );
        END IF;
END;
/

-- ========================================================
-- 4. CLEAR SIMULATED DATE
-- Restore the package to the real database date.
-- ========================================================

BEGIN
    PKG_BIKE_CLOCK.CLEAR_TEST_DATE;

    DBMS_OUTPUT.PUT_LINE(
        'Simulated date cleared. Actual database date restored.'
    );
END;
/

-- ========================================================
-- 5. ROLLBACK TEST DATA
-- The autonomous audit records remain committed.
-- ========================================================

ROLLBACK TO PHASE6_TEST_START;

-- ========================================================
-- 6. VERIFY AUDIT RECORDS
-- Display the most recent test audit entries.
-- ========================================================

SELECT
    LOG_ID,
    DB_USER,
    TABLE_NAME,
    OPERATION,
    RESULT,
    REASON,
    ROWS_AFFECTED,
    EFFECTIVE_DATE,
    TEST_MODE,
    MESSAGE
FROM (
    SELECT *
    FROM AUDIT_LOG
    WHERE TEST_MODE = 'Y'
    ORDER BY LOG_ID DESC
)
WHERE ROWNUM <= 20
ORDER BY LOG_ID;

-- ========================================================
-- 7. VERIFY THAT TEST DATA WAS NOT LEFT BEHIND
-- ========================================================

SELECT COUNT(*) AS TEST_ALERT_ROWS_REMAINING
FROM DEMAND_ALERT
WHERE DTEDAY = DATE '2011-09-24'
  AND HR = 0
  AND ACTUAL_DEMAND = 20
  AND DEMAND_THRESHOLD = 10
  AND ALERT_LEVEL = 'HIGH'
  AND ALERT_STATUS = 'OPEN';

-- ========================================================
-- 8. VERIFY SIMULATED DATE WAS CLEARED
-- ========================================================

SELECT
    PKG_BIKE_CLOCK.TODAY AS EFFECTIVE_DATE,
    PKG_BIKE_CLOCK.IS_TEST_MODE AS TEST_MODE
FROM DUAL;
