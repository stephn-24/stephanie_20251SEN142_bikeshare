/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP: I
FILE: 09_cascade_tests.sql
DESCRIPTION: Tests ON DELETE CASCADE and NO ACTION.
============================================================
*/

SET SERVEROUTPUT ON;

DECLARE
    v_instant NUMBER;
    v_child_count NUMBER;
BEGIN
    SAVEPOINT cascade_test_start;

    -- STEP 1: Create a temporary parent date.
    INSERT INTO DATE_DIM
        (DTEDAY, SEASON_ID, YR, MNTH, HOLIDAY, WEEKDAY, WORKINGDAY)
    VALUES
        (DATE '2030-01-01', 1, 0, 1, 0, 2, 1);

    DBMS_OUTPUT.PUT_LINE('PASS: Temporary parent date created.');

    -- STEP 2: Generate a new rental ID.
    SELECT MAX(INSTANT) + 1
    INTO v_instant
    FROM HOURLY_RENTAL;

    -- STEP 3: Create a child rental for the temporary date.
    INSERT INTO HOURLY_RENTAL
        (INSTANT, DTEDAY, HR, WEATHER_ID,
         TEMP, ATEMP, HUM, WINDSPEED, CASUAL, REGISTERED)
    SELECT
        v_instant,
        DATE '2030-01-01',
        HR,
        WEATHER_ID,
        TEMP,
        ATEMP,
        HUM,
        WINDSPEED,
        CASUAL,
        REGISTERED
    FROM HOURLY_RENTAL
    WHERE INSTANT = 1;

    IF SQL%ROWCOUNT <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Expected one temporary child rental.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: Temporary child rental created.');

    -- STEP 4: Delete the parent date.
    -- ON DELETE CASCADE should automatically delete its child.
    DELETE FROM DATE_DIM
    WHERE DTEDAY = DATE '2030-01-01';

    SELECT COUNT(*)
    INTO v_child_count
    FROM HOURLY_RENTAL
    WHERE INSTANT = v_instant;

    IF v_child_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: ON DELETE CASCADE automatically deleted the child.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Child rental still exists after parent deletion.'
        );
    END IF;

    -- STEP 5: Try deleting a season that is still referenced.
    -- NO ACTION should prevent this deletion.
    BEGIN
        DELETE FROM SEASON
        WHERE SEASON_ID = 1;

        DBMS_OUTPUT.PUT_LINE(
            'FAIL: Referenced season was deleted.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2292 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: NO ACTION prevented deleting the referenced season.'
                );
            ELSE
                RAISE;
            END IF;
    END;

    -- STEP 6: Undo all temporary test changes.
    ROLLBACK TO cascade_test_start;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: Temporary test changes rolled back.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO cascade_test_start;
        RAISE;
END;
/
