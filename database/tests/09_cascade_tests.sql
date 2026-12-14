/*
Project: Bike-Sharing Demand Analysis and Operational Decision Support System
Student: Uwakowe Stephanie
Student ID: 20251SEN142
Group: I

File: 09_cascade_tests.sql
Purpose: Test ON DELETE CASCADE and NO ACTION.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_instant NUMBER;
    v_child_count NUMBER;
    v_error_caught BOOLEAN := FALSE;
BEGIN
    SAVEPOINT cascade_test_start;

    -- Create a temporary parent date.
    INSERT INTO DATE_DIM
        (DTEDAY, SEASON_ID, YR, MNTH, HOLIDAY, WEEKDAY, WORKINGDAY)
    VALUES
        (DATE '2030-01-01', 1, 0, 1, 0, 2, 1);

    -- Create a child rental using an existing valid rental's values.
    SELECT MAX(INSTANT) + 1
    INTO v_instant
    FROM HOURLY_RENTAL;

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

    DBMS_OUTPUT.PUT_LINE('Temporary parent and child records created.');

    -- Test CASCADE.
    DELETE FROM DATE_DIM
    WHERE DTEDAY = DATE '2030-01-01';

    SELECT COUNT(*)
    INTO v_child_count
    FROM HOURLY_RENTAL
    WHERE INSTANT = v_instant;

    IF v_child_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: CASCADE deleted the child rental.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL: Child rental still exists.');
    END IF;

    -- Test NO ACTION.
    BEGIN
        DELETE FROM SEASON
        WHERE SEASON_ID = 1;

        DBMS_OUTPUT.PUT_LINE('FAIL: NO ACTION deletion was allowed.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2292 THEN
                v_error_caught := TRUE;
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: NO ACTION prevented deleting referenced season.'
                );
            ELSE
                RAISE;
            END IF;
    END;

    -- Restore the database.
    ROLLBACK TO cascade_test_start;

    DBMS_OUTPUT.PUT_LINE('PASS: Original database changes rolled back.');

END;
/
