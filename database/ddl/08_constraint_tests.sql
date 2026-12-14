
/*
Project: Bike-Sharing Demand Analysis and Operational Decision Support System
Student: Uwakowe Stephanie
Student ID: 20251SEN142
Group: I
Script: 08_constraint_tests.sql

Purpose:
Demonstrate that Oracle rejects invalid INSERT and UPDATE
operations for the following constraints:

1. PRIMARY KEY - prevents duplicate primary keys.
2. FOREIGN KEY - prevents references to nonexistent parent records.
3. UNIQUE - prevents duplicate values in unique columns.
4. CHECK - enforces specified data validation conditions.
5. NOT NULL - prevents NULL values in mandatory columns.

All five constraint types are tested using INSERT and UPDATE.

Safety:
- Each test uses a SAVEPOINT.
- Unexpectedly successful operations are rolled back.
- Expected Oracle constraint errors are captured.
- No COMMIT is performed.
- Existing project records remain unchanged.
- Final row counts verify data integrity.
*/

SET SERVEROUTPUT ON;

/* =========================================================
   TEST 1: PRIMARY KEY CONSTRAINT
   Expected error: ORA-00001
   Constraint: PK_SEASON and PK_HOURLY_RENTAL
   ========================================================= */

-- Test 1A: Duplicate primary key INSERT.

SAVEPOINT sp_pk_insert;

BEGIN
    INSERT INTO SEASON (SEASON_ID, SEASON_NAME)
    VALUES (1, 'TestSeason');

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
                'FAIL: Unexpected primary key INSERT error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_pk_insert;
END;
/

-- Test 1B: Duplicate primary key UPDATE.

SAVEPOINT sp_pk_update;

BEGIN
    UPDATE HOURLY_RENTAL
    SET INSTANT = (
        SELECT MIN(INSTANT)
        FROM HOURLY_RENTAL
    )
    WHERE INSTANT = (
        SELECT MAX(INSTANT)
        FROM HOURLY_RENTAL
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
                'FAIL: Unexpected primary key UPDATE error: '
                || SQLERRM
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

-- Test 2A: Insert a date with a nonexistent season ID.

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
        9,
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
                'FAIL: Unexpected foreign key INSERT error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_fk_insert;
END;
/

-- Test 2B: Update an existing date to a nonexistent season ID.

SAVEPOINT sp_fk_update;

BEGIN
    UPDATE DATE_DIM
    SET SEASON_ID = 9
    WHERE DTEDAY = (
        SELECT MIN(DTEDAY)
        FROM DATE_DIM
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
                'FAIL: Unexpected foreign key UPDATE error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_fk_update;
END;
/

/* =========================================================
   TEST 3: UNIQUE CONSTRAINT
   Expected error: ORA-00001
   Constraints:
   UQ_RENTAL_DATE_HOUR
   UQ_SEASON_NAME
   ========================================================= */

-- Test 3A: Insert a duplicate date/hour combination.
-- INSTANT 99999 is a new five-digit value.
-- The existing date/hour combination should violate UNIQUE.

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
        99999,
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
                'FAIL: Unexpected UNIQUE INSERT error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_uq_insert;
END;
/

-- Test 3B: Update a season name to an existing name.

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
                'FAIL: Unexpected UNIQUE UPDATE error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_uq_update;
END;
/

/* =========================================================
   TEST 4: CHECK CONSTRAINT
   Expected error: ORA-02290
   Constraints:
   CK_HOUR_RANGE
   CK_RENTAL_HUM
   ========================================================= */

-- Test 4A: Insert an invalid hour (valid range: 0-23).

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
                'FAIL: Unexpected CHECK INSERT error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_ck_insert;
END;
/

-- Test 4B: Update humidity to an invalid negative value.

SAVEPOINT sp_ck_update;

BEGIN
    UPDATE HOURLY_RENTAL
    SET HUM = -1
    WHERE INSTANT = (
        SELECT MIN(INSTANT)
        FROM HOURLY_RENTAL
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
                'FAIL: Unexpected CHECK UPDATE error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_ck_update;
END;
/

/* =========================================================
   TEST 5: NOT NULL CONSTRAINT
   Expected errors:
   ORA-01400 for INSERT
   ORA-01407 for UPDATE

   Constraint: CK_DATE_DTEDAY_NN
   ========================================================= */

-- Test 5A: Insert a NULL date.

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
                'FAIL: Unexpected NOT NULL INSERT error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_nn_insert;
END;
/

-- Test 5B: Update an existing date to NULL.

SAVEPOINT sp_nn_update;

BEGIN
    UPDATE DATE_DIM
    SET DTEDAY = NULL
    WHERE DTEDAY = (
        SELECT MIN(DTEDAY)
        FROM DATE_DIM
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
                'FAIL: Unexpected NOT NULL UPDATE error: '
                || SQLERRM
            );
        END IF;

        ROLLBACK TO sp_nn_update;
END;
/

/* =========================================================
   STEP 6: VERIFY PROJECT TABLE ROW COUNTS
   Expected counts:
   SEASON              4
   DATE_DIM          731
   HOUR_DIM           24
   WEATHER_SITUATION   4
   HOURLY_RENTAL   17379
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
   END OF SCRIPT
   ========================================================= */
