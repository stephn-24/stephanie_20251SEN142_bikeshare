
/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP: I
PHASE: VI - Advanced Programming and Auditing
FILE: 02_pkg_bike_clock.sql
DESCRIPTION: Provides the current or simulated date for
             testing weekday and public holiday rules.
RUN AS: STEPHANIE_ADMIN
============================================================
*/

-- IMPORTANT:
-- Do not grant EXECUTE on this package to ordinary
-- application users. SET_TEST_DATE is for controlled
-- testing by the database administrator.

-- =========================================================
-- 1. PACKAGE SPECIFICATION
-- =========================================================

CREATE OR REPLACE PACKAGE PKG_BIKE_CLOCK AS

    FUNCTION TODAY
        RETURN DATE;

    FUNCTION IS_TEST_MODE
        RETURN VARCHAR2;

    PROCEDURE SET_TEST_DATE (
        p_date IN DATE
    );

    PROCEDURE CLEAR_TEST_DATE;

END PKG_BIKE_CLOCK;
/

-- =========================================================
-- 2. PACKAGE BODY
-- =========================================================

CREATE OR REPLACE PACKAGE BODY PKG_BIKE_CLOCK AS

    -- Session-specific simulated date.
    g_test_date DATE := NULL;

    -- Returns simulated date if set; otherwise actual date.
    FUNCTION TODAY
        RETURN DATE
    IS
    BEGIN
        RETURN TRUNC(NVL(g_test_date, SYSDATE));
    END TODAY;

    -- Indicates whether testing mode is active.
    FUNCTION IS_TEST_MODE
        RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE
                   WHEN g_test_date IS NULL THEN 'N'
                   ELSE 'Y'
               END;
    END IS_TEST_MODE;

    -- Sets a simulated date for testing.
    PROCEDURE SET_TEST_DATE (
        p_date IN DATE
    )
    IS
    BEGIN
        IF p_date IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20401,
                'A test date is required.'
            );
        END IF;

        g_test_date := TRUNC(p_date);
    END SET_TEST_DATE;

    -- Restores the actual system date.
    PROCEDURE CLEAR_TEST_DATE
    IS
    BEGIN
        g_test_date := NULL;
    END CLEAR_TEST_DATE;

END PKG_BIKE_CLOCK;
/

-- =========================================================
-- 3. VERIFY PACKAGE COMPILATION
-- =========================================================

SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PKG_BIKE_CLOCK'
ORDER BY OBJECT_TYPE;

-- Check compilation errors.
SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE NAME = 'PKG_BIKE_CLOCK'
ORDER BY SEQUENCE;
