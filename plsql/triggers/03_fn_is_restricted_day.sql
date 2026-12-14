
/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP: I
PHASE: VI - Advanced Programming and Auditing
FILE: 03_fn_is_restricted_day.sql
DESCRIPTION: Classifies dates as WEEKDAY, HOLIDAY or
             ALLOWED and displays upcoming-month holidays.
RUN AS: STEPHANIE_ADMIN
============================================================
*/

-- 1. FUNCTION: CHECK WHETHER A DATE IS RESTRICTED

CREATE OR REPLACE FUNCTION FN_IS_RESTRICTED_DAY (
    p_date IN DATE DEFAULT NULL
)
RETURN VARCHAR2
IS
    v_day DATE;
    v_holiday_count NUMBER;
BEGIN
    -- Use the supplied date, or the current/simulated date.
    v_day := TRUNC(NVL(p_date, PKG_BIKE_CLOCK.TODAY));

    -- Check public holidays first.
    SELECT COUNT(*)
    INTO v_holiday_count
    FROM HOLIDAYS
    WHERE HOLIDAY_DATE = v_day;

    IF v_holiday_count > 0 THEN
        RETURN 'HOLIDAY';
    END IF;

    -- Check whether the date is Monday to Friday.
    IF TO_CHAR(v_day, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH')
       NOT IN ('SAT', 'SUN') THEN
        RETURN 'WEEKDAY';
    END IF;

    -- A weekend that is not a public holiday is allowed.
    RETURN 'ALLOWED';

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20402,
            'Unable to determine whether the date is restricted: '
            || SQLERRM
        );
END FN_IS_RESTRICTED_DAY;
/

-- 2. VIEW: HOLIDAYS IN THE NEXT CALENDAR MONTH

CREATE OR REPLACE VIEW VW_UPCOMING_HOLIDAYS AS
SELECT
    HOLIDAY_DATE,
    TO_CHAR(
        HOLIDAY_DATE,
        'FMDay',
        'NLS_DATE_LANGUAGE=ENGLISH'
    ) AS DAY_NAME,
    HOLIDAY_NAME
FROM HOLIDAYS
WHERE HOLIDAY_DATE BETWEEN
      TRUNC(ADD_MONTHS(PKG_BIKE_CLOCK.TODAY, 1), 'MM')
      AND LAST_DAY(ADD_MONTHS(PKG_BIKE_CLOCK.TODAY, 1));

-- 3. CHECK OBJECT COMPILATION STATUS

SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN (
    'FN_IS_RESTRICTED_DAY',
    'VW_UPCOMING_HOLIDAYS'
)
ORDER BY OBJECT_TYPE;

-- 4. CHECK FOR COMPILATION ERRORS

SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE NAME IN (
    'FN_IS_RESTRICTED_DAY',
    'VW_UPCOMING_HOLIDAYS'
)
ORDER BY NAME, SEQUENCE;

-- 5. TEST THE FUNCTION WITH DIFFERENT DATES

SELECT
    DATE '2026-12-16' AS TEST_DATE,
    FN_IS_RESTRICTED_DAY(DATE '2026-12-16') AS RESULT
FROM DUAL
UNION ALL
SELECT
    DATE '2026-12-19',
    FN_IS_RESTRICTED_DAY(DATE '2026-12-19')
FROM DUAL
UNION ALL
SELECT
    DATE '2026-12-26',
    FN_IS_RESTRICTED_DAY(DATE '2026-12-26')
FROM DUAL
UNION ALL
SELECT
    DATE '2026-12-28',
    FN_IS_RESTRICTED_DAY(DATE '2026-12-28')
FROM DUAL;

-- 6. DISPLAY HOLIDAYS IN THE UPCOMING CALENDAR MONTH

SELECT
    HOLIDAY_DATE,
    DAY_NAME,
    HOLIDAY_NAME
FROM VW_UPCOMING_HOLIDAYS
ORDER BY HOLIDAY_DATE;
