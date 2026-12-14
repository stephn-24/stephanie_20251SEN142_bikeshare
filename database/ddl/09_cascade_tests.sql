```sql
/*
Project: Bike-Sharing Demand Analysis and Operational Decision Support System
Student: Uwakowe Stephanie
Student ID: 20251SEN142
Group: I
Script: 09_cascade_tests.sql

Purpose:
Demonstrate and verify foreign-key deletion behaviors.

Tests performed:
1. ON DELETE CASCADE:
   Deleting a parent date automatically deletes its
   dependent hourly rental records.

2. NO ACTION:
   Oracle prevents deleting a parent season while
   child date records still reference it.

3. ROLLBACK AND DATA INTEGRITY:
   Temporary test changes are rolled back, and original
   project table counts are verified.

Design decision:
ON DELETE SET NULL is not used because all foreign-key
columns in this design are mandatory (NOT NULL).
In particular, every hourly rental must have a valid
weather classification. Making a mandatory relationship
optional would weaken data integrity.

Safety:
- Uses temporary test records.
- Uses a SAVEPOINT and ROLLBACK.
- Does not commit test changes.
- Does not delete original project records.
*/

SET SERVEROUTPUT ON;

DECLARE
    -- Temporary test values
    v_test_date DATE := DATE '2030-01-01';
    v_test_instant NUMBER(5,0);

    -- Test verification variables
    v_child_count NUMBER;
    v_no_action_blocked BOOLEAN := FALSE;

    -- Original table counts
    v_before_season NUMBER;
    v_before_date NUMBER;
    v_before_hour NUMBER;
    v_before_weather NUMBER;
    v_before_rental NUMBER;

    -- Counts after rollback
    v_after_season NUMBER;
    v_after_date NUMBER;
    v_after_hour NUMBER;
    v_after_weather NUMBER;
    v_after_rental NUMBER;

BEGIN
    SAVEPOINT cascade_test_start;

    --------------------------------------------------
    -- RECORD ORIGINAL TABLE COUNTS
    --------------------------------------------------

    SELECT COUNT(*) INTO v_before_season
    FROM SEASON;

    SELECT COUNT(*) INTO v_before_date
    FROM DATE_DIM;

    SELECT COUNT(*) INTO v_before_hour
    FROM HOUR_DIM;

    SELECT COUNT(*) INTO v_before_weather
    FROM WEATHER_SITUATION;

    SELECT COUNT(*) INTO v_before_rental
    FROM HOURLY_RENTAL;

    DBMS_OUTPUT.PUT_LINE('======================================');
    DBMS_OUTPUT.PUT_LINE('FOREIGN KEY DELETE ACTION TESTS');
    DBMS_OUTPUT.PUT_LINE('======================================');

    --------------------------------------------------
    -- TEST 1: ON DELETE CASCADE
    --------------------------------------------------

    DBMS_OUTPUT.PUT_LINE('TEST 1: ON DELETE CASCADE');

    -- Generate an unused instant value.
    SELECT MAX(INSTANT) + 1
    INTO v_test_instant
    FROM HOURLY_RENTAL;

    -- Create a temporary parent date.
    -- Existing valid date attributes are reused.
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
        v_test_date,
        SEASON_ID,
        YR,
        MNTH,
        WEEKDAY,
        HOLIDAY,
        WORKINGDAY
    FROM DATE_DIM
    WHERE ROWNUM = 1;

    -- Create a temporary child rental record.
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
        v_test_instant,
        v_test_date,
        0,
        WEATHER_ID,
        TEMP,
        ATEMP,
        HUM,
        WINDSPEED,
        CASUAL,
        REGISTERED
    FROM HOURLY_RENTAL
    WHERE ROWNUM = 1;

    -- Verify that the temporary child exists.
    SELECT COUNT(*)
    INTO v_child_count
    FROM HOURLY_RENTAL
    WHERE DTEDAY = v_test_date;

    IF v_child_count <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Temporary rental record was not created.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Temporary parent and child records created successfully.'
    );

    -- Delete the temporary parent.
    DELETE FROM DATE_DIM
    WHERE DTEDAY = v_test_date;

    -- Verify automatic deletion of the child.
    SELECT COUNT(*)
    INTO v_child_count
    FROM HOURLY_RENTAL
    WHERE DTEDAY = v_test_date;

    IF v_child_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Deleting the parent automatically deleted its child.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20002,
            'CASCADE test failed: child record still exists.'
        );
    END IF;

    --------------------------------------------------
    -- TEST 2: NO ACTION
    --------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 2: NO ACTION');

    BEGIN
        -- Season 1 is referenced by existing dates.
        DELETE FROM SEASON
        WHERE SEASON_ID = 1;

        -- If deletion succeeds, the test has failed.
        RAISE_APPLICATION_ERROR(
            -20003,
            'NO ACTION test failed: parent deletion was allowed.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2292 THEN
                v_no_action_blocked := TRUE;

                DBMS_OUTPUT.PUT_LINE(
                    'PASS: Oracle prevented deletion of a referenced season.'
                );
            ELSE
                RAISE;
            END IF;
    END;

    IF NOT v_no_action_blocked THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'NO ACTION behavior was not demonstrated.'
        );
    END IF;

    --------------------------------------------------
    -- TEST 3: ROLLBACK AND DATA INTEGRITY
    --------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 3: ROLLBACK AND DATA INTEGRITY');

    -- Roll back temporary test changes.
    ROLLBACK TO cascade_test_start;

    -- Obtain final table counts.
    SELECT COUNT(*) INTO v_after_season
    FROM SEASON;

    SELECT COUNT(*) INTO v_after_date
    FROM DATE_DIM;

    SELECT COUNT(*) INTO v_after_hour
    FROM HOUR_DIM;

    SELECT COUNT(*) INTO v_after_weather
    FROM WEATHER_SITUATION;

    SELECT COUNT(*) INTO v_after_rental
    FROM HOURLY_RENTAL;

    -- Compare original and final counts.
    IF v_before_season = v_after_season
       AND v_before_date = v_after_date
       AND v_before_hour = v_after_hour
       AND v_before_weather = v_after_weather
       AND v_before_rental = v_after_rental
    THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: All original table counts remain unchanged.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20005,
            'Data integrity check failed: table counts changed.'
        );
    END IF;

    --------------------------------------------------
    -- DISPLAY FINAL TABLE COUNTS
    --------------------------------------------------

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('ORIGINAL TABLE COUNTS');

    DBMS_OUTPUT.PUT_LINE('SEASON: ' || v_after_season);
    DBMS_OUTPUT.PUT_LINE('DATE_DIM: ' || v_after_date);
    DBMS_OUTPUT.PUT_LINE('HOUR_DIM: ' || v_after_hour);
    DBMS_OUTPUT.PUT_LINE('WEATHER_SITUATION: ' || v_after_weather);
    DBMS_OUTPUT.PUT_LINE('HOURLY_RENTAL: ' || v_after_rental);

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('ALL TESTS COMPLETED SUCCESSFULLY.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO cascade_test_start;

        DBMS_OUTPUT.PUT_LINE(
            'TEST FAILED: ' || SQLERRM
        );

        RAISE;
END;
/
```
