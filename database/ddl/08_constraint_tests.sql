
/*
Project: Bike-Sharing Demand Analysis and Operational Decision Support System
Student: Uwakowe Stephanie
Student ID: 20251SEN142
Group: I
Script: 08_constraint_tests.sql
Purpose: Test PK, FK, UNIQUE, CHECK and NOT NULL constraints.
Database: Oracle AI Database 26ai Free

IMPORTANT:
- These are controlled negative tests.
- Expected Oracle errors are captured and displayed.
- Test changes are rolled back.
- Existing project data must remain unchanged.
*/

SET SERVEROUTPUT ON;

/* =========================================================
   TEST 1: PRIMARY KEY CONSTRAINT
   Expected error: ORA-00001
   Constraint: PK_SEASON / PK_HOURLY_RENTAL
   ========================================================= */

-- 1A. Attempt to insert a duplicate primary key.

SAVEPOINT sp_pk_insert;

BEGIN
    INSERT INTO SEASON (SEASON_ID, SEASON_NAME)
    VALUES (1, 'Test Season');

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Duplicate primary key INSERT was accepted.'
    );

    ROLLBACK TO sp_pk_insert;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Duplicate primary key INSERT rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_pk_insert;
END;
/

-- 1B. Attempt to update a primary key to an existing value.

SAVEPOINT sp_pk_update;

BEGIN
    UPDATE HOURLY_RENTAL
    SET INSTANT = (
        SELECT MIN(INSTANT) FROM HOURLY_RENTAL
    )
    WHERE INSTANT = (
        SELECT MAX(INSTANT) FROM HOURLY_RENTAL
    );

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Duplicate primary key UPDATE was accepted.'
    );

    ROLLBACK TO sp_pk_update;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Duplicate primary key UPDATE rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_pk_update;
END;
/

/* =========================================================
   TEST 2: FOREIGN KEY CONSTRAINT
   Expected error: ORA-02291
   Constraint: FK_DATE_SEASON
   ========================================================= */

-- 2A. Attempt to insert a date with a nonexistent season.

SAVEPOINT sp_fk_insert;

BEGIN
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
        DATE '2013-01-01',
        9999,
        YR,
        MNTH,
        WEEKDAY,
        HOLIDAY,
        WORKINGDAY
    FROM DATE_DIM
    WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Invalid foreign key INSERT was accepted.'
    );

    ROLLBACK TO sp_fk_insert;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid foreign key INSERT rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_fk_insert;
END;
/

-- 2B. Attempt to update a date to a nonexistent season.

SAVEPOINT sp_fk_update;

BEGIN
    UPDATE DATE_DIM
    SET SEASON_ID = 9999
    WHERE DTEDAY = (
        SELECT MIN(DTEDAY) FROM DATE_DIM
    );

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Invalid foreign key UPDATE was accepted.'
    );

    ROLLBACK TO sp_fk_update;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid foreign key UPDATE rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_fk_update;
END;
/

/* =========================================================
   TEST 3: UNIQUE CONSTRAINT
   Expected error: ORA-00001
   Constraint: UQ_RENTAL_DATE_HOUR / UQ_SEASON_NAME
   ========================================================= */

-- 3A. Attempt to insert a duplicate date and hour.

SAVEPOINT sp_uq_insert;

BEGIN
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
        (SELECT MAX(INSTANT) + 1000000
         FROM HOURLY_RENTAL),
        DTEDAY,
        HR,
        WEATHER_ID,
        TEMP,
        ATEMP,
        HUM,
        WINDSPEED,
        CASUAL,
        REGISTERED
    FROM HOURLY_RENTAL
    WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Duplicate date/hour INSERT was accepted.'
    );

    ROLLBACK TO sp_uq_insert;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Duplicate date/hour INSERT rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_uq_insert;
END;
/

-- 3B. Attempt to update a season name to an existing name.

SAVEPOINT sp_uq_update;

BEGIN
    UPDATE SEASON
    SET SEASON_NAME = (
        SELECT SEASON_NAME
        FROM SEASON
        WHERE SEASON_ID = 1
    )
    WHERE SEASON_ID = 2;

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Duplicate season name UPDATE was accepted.'
    );

    ROLLBACK TO sp_uq_update;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Duplicate season name UPDATE rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_uq_update;
END;
/

/* =========================================================
   TEST 4: CHECK CONSTRAINT
   Expected error: ORA-02290
   Constraints: CK_HOUR_RANGE / CK_RENTAL_HUM
   ========================================================= */

-- 4A. Attempt to insert an invalid hour.

SAVEPOINT sp_ck_insert;

BEGIN
    INSERT INTO HOUR_DIM (HR)
    VALUES (24);

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Invalid hour INSERT was accepted.'
    );

    ROLLBACK TO sp_ck_insert;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid hour INSERT rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_ck_insert;
END;
/

-- 4B. Attempt to update humidity to an invalid value.

SAVEPOINT sp_ck_update;

BEGIN
    UPDATE HOURLY_RENTAL
    SET HUM = -1
    WHERE INSTANT = (
        SELECT MIN(INSTANT) FROM HOURLY_RENTAL
    );

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: Invalid humidity UPDATE was accepted.'
    );

    ROLLBACK TO sp_ck_update;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: Invalid humidity UPDATE rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_ck_update;
END;
/

/* =========================================================
   TEST 5: NOT NULL CONSTRAINT
   Expected errors: ORA-01400 / ORA-01407
   Constraint: CK_DATE_DTEDAY_NN
   ========================================================= */

-- 5A. Attempt to insert a NULL date.

SAVEPOINT sp_nn_insert;

BEGIN
    INSERT INTO DATE_DIM (
        DTEDAY,
        SEASON_ID,
        YR,
        MNTH,
        WEEKDAY,
        HOLIDAY,
        WORKINGDAY
    )
    VALUES (
        NULL,
        1,
        1,
        1,
        1,
        0,
        1
    );

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: NULL date INSERT was accepted.'
    );

    ROLLBACK TO sp_nn_insert;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1400 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: NULL date INSERT rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_nn_insert;
END;
/

-- 5B. Attempt to update an existing date to NULL.

SAVEPOINT sp_nn_update;

BEGIN
    UPDATE DATE_DIM
    SET DTEDAY = NULL
    WHERE DTEDAY = (
        SELECT MIN(DTEDAY) FROM DATE_DIM
    );

    DBMS_OUTPUT.PUT_LINE(
        'FAIL: NULL date UPDATE was accepted.'
    );

    ROLLBACK TO sp_nn_update;

EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1407 THEN
            DBMS_OUTPUT.PUT_LINE(
                'PASS: NULL date UPDATE rejected. '
                || SQLERRM
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'FAIL: Unexpected error: ' || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_nn_update;
END;
/

/* =========================================================
   STEP 6: VERIFY ORIGINAL ROW COUNTS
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
   END OF CONSTRAINT TESTS
   ========================================================= */
