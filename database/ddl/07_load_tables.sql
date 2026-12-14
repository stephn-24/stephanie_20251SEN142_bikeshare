```sql
/*
Project: Bike-Sharing Demand Analysis and Operational Decision Support System
Student: Uwakowe Stephanie
Student ID: 20251SEN142
Group: I
Script: 07_load_tables.sql
Purpose: Load validated staging data into normalized tables.
Database: Oracle AI Database 26ai Free
PDB: i_20251sen142_stephanie_bk_db

IMPORTANT:
- Staging tables must already contain validated data.
- All target tables must be empty before execution.
- Parent/reference tables are loaded before child tables.
- HOURLY_RENTAL.cnt is derived from CASUAL + REGISTERED.
*/

SET SERVEROUTPUT ON;

/* =========================================================
   STEP 1: CHECK THAT TARGET TABLES ARE EMPTY
   ========================================================= */

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM SEASON;

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'SEASON is not empty. Loading cancelled.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count FROM DATE_DIM;

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'DATE_DIM is not empty. Loading cancelled.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count FROM HOUR_DIM;

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'HOUR_DIM is not empty. Loading cancelled.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count FROM WEATHER_SITUATION;

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'WEATHER_SITUATION is not empty. Loading cancelled.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count FROM HOURLY_RENTAL;

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'HOURLY_RENTAL is not empty. Loading cancelled.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Pre-load check passed: all target tables are empty.'
    );
END;
/

/* =========================================================
   STEP 2: LOAD SEASON REFERENCE DATA
   ========================================================= */

INSERT INTO SEASON (SEASON_ID, SEASON_NAME)
VALUES (1, 'Spring');

INSERT INTO SEASON (SEASON_ID, SEASON_NAME)
VALUES (2, 'Summer');

INSERT INTO SEASON (SEASON_ID, SEASON_NAME)
VALUES (3, 'Fall');

INSERT INTO SEASON (SEASON_ID, SEASON_NAME)
VALUES (4, 'Winter');

DBMS_OUTPUT.PUT_LINE('SEASON reference data loaded.');

/* =========================================================
   STEP 3: LOAD HOUR REFERENCE DATA
   ========================================================= */

INSERT INTO HOUR_DIM (HR)
SELECT LEVEL - 1
FROM DUAL
CONNECT BY LEVEL <= 24;

DBMS_OUTPUT.PUT_LINE('HOUR_DIM reference data loaded.');

/* =========================================================
   STEP 4: LOAD WEATHER REFERENCE DATA
   ========================================================= */

INSERT INTO WEATHER_SITUATION (WEATHER_ID, DESCRIPTION)
VALUES (
    1,
    'Clear, Few clouds, Partly cloudy, Partly cloudy'
);

INSERT INTO WEATHER_SITUATION (WEATHER_ID, DESCRIPTION)
VALUES (
    2,
    'Mist + Cloudy, Mist + Broken clouds, Mist + Few clouds, Mist'
);

INSERT INTO WEATHER_SITUATION (WEATHER_ID, DESCRIPTION)
VALUES (
    3,
    'Light Snow, Light Rain + Thunderstorm + Scattered clouds, Light Rain + Scattered clouds'
);

INSERT INTO WEATHER_SITUATION (WEATHER_ID, DESCRIPTION)
VALUES (
    4,
    'Heavy Rain + Ice Pallets + Thunderstorm + Mist, Snow + Fog'
);

DBMS_OUTPUT.PUT_LINE('WEATHER_SITUATION reference data loaded.');

/* =========================================================
   STEP 5: LOAD DATE_DIM FROM DAILY STAGING DATA
   ========================================================= */

INSERT INTO DATE_DIM (
    DTEDAY,
    SEASON_ID,
    YR,
    MNTH,
    WEEKDAY,
    HOLIDAY,
    WORKINGDAY
)
SELECT
    TO_DATE(TRIM(d.DTEDAY), 'YYYY-MM-DD'),
    TO_NUMBER(TRIM(d.SEASON)),
    TO_NUMBER(TRIM(d.YR)),
    TO_NUMBER(TRIM(d.MNTH)),
    TO_NUMBER(TRIM(d.WEEKDAY)),
    TO_NUMBER(TRIM(d.HOLIDAY)),
    TO_NUMBER(TRIM(d.WORKINGDAY))
FROM STG_DAILY_RENTAL d;

DBMS_OUTPUT.PUT_LINE(
    SQL%ROWCOUNT || ' DATE_DIM records loaded.'
);

/* =========================================================
   STEP 6: LOAD HOURLY_RENTAL FROM HOURLY STAGING DATA
   ========================================================= */

INSERT INTO HOURLY_RENTAL (
    INSTANT,
    DTEDAY,
    HR,
    WEATHER_ID,
    TEMP,
    ATEMP,
    HUM,
    WINDSPEED,
    CASUAL,
    REGISTERED
)
SELECT
    TO_NUMBER(TRIM(h.INSTANT)),
    TO_DATE(TRIM(h.DTEDAY), 'YYYY-MM-DD'),
    TO_NUMBER(TRIM(h.HR)),
    TO_NUMBER(TRIM(h.WEATHERSIT)),
    TO_NUMBER(TRIM(h.TEMP)),
    TO_NUMBER(TRIM(h.ATEMP)),
    TO_NUMBER(TRIM(h.HUM)),
    TO_NUMBER(TRIM(h.WINDSPEED)),
    TO_NUMBER(TRIM(h.CASUAL)),
    TO_NUMBER(TRIM(h.REGISTERED))
FROM STG_HOURLY_RENTAL h;

DBMS_OUTPUT.PUT_LINE(
    SQL%ROWCOUNT || ' HOURLY_RENTAL records loaded.'
);

/* =========================================================
   STEP 7: COMMIT TRANSACTION
   ========================================================= */

COMMIT;

DBMS_OUTPUT.PUT_LINE(
    'All normalized data successfully committed.'
);

/* =========================================================
   STEP 8: VERIFY LOADED ROW COUNTS
   ========================================================= */

SELECT 'SEASON' AS TABLE_NAME, COUNT(*) AS TOTAL_ROWS
FROM SEASON

UNION ALL

SELECT 'DATE_DIM', COUNT(*)
FROM DATE_DIM

UNION ALL

SELECT 'HOUR_DIM', COUNT(*)
FROM HOUR_DIM

UNION ALL

SELECT 'WEATHER_SITUATION', COUNT(*)
FROM WEATHER_SITUATION

UNION ALL

SELECT 'HOURLY_RENTAL', COUNT(*)
FROM HOURLY_RENTAL

ORDER BY TABLE_NAME;

/* =========================================================
   STEP 9: VERIFY REFERENCE DATA
   ========================================================= */

SELECT *
FROM SEASON
ORDER BY SEASON_ID;

SELECT *
FROM HOUR_DIM
ORDER BY HR;

SELECT *
FROM WEATHER_SITUATION
ORDER BY WEATHER_ID;

/* =========================================================
   END OF SCRIPT
   ========================================================= */
```
