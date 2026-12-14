/*
Project: Bike-Sharing Demand Analysis and Operational Decision Support System
Student: Uwakowe Stephanie
Student ID: 20251SEN142
Group: I

File: 08_constraint_tests.sql
Purpose: Test primary key, foreign key, unique, CHECK and NOT NULL constraints.
*/

SET SERVEROUTPUT ON;

-- TEST 1: Duplicate primary key INSERT
BEGIN
    INSERT INTO SEASON (SEASON_ID, SEASON_NAME)
    VALUES (1, 'Test Season');

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate PK INSERT accepted.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Duplicate PK INSERT rejected.');
END;
/

-- TEST 2: Duplicate primary key UPDATE
BEGIN
    UPDATE HOURLY_RENTAL
    SET INSTANT = 1
    WHERE INSTANT = 2;

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate PK UPDATE accepted.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Duplicate PK UPDATE rejected.');
END;
/

-- TEST 3: Invalid foreign key INSERT
BEGIN
    INSERT INTO DATE_DIM
        (DTEDAY, SEASON_ID, YR, MNTH, HOLIDAY, WEEKDAY, WORKINGDAY)
    VALUES
        (DATE '2030-01-01', 999, 0, 1, 0, 2, 1);

    DBMS_OUTPUT.PUT_LINE('FAIL: Invalid FK INSERT accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid FK INSERT rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 4: Invalid foreign key UPDATE
BEGIN
    UPDATE DATE_DIM
    SET SEASON_ID = 999
    WHERE DTEDAY = DATE '2011-01-01';

    DBMS_OUTPUT.PUT_LINE('FAIL: Invalid FK UPDATE accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid FK UPDATE rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 5: Duplicate unique value INSERT
BEGIN
    INSERT INTO HOURLY_RENTAL
        (INSTANT, DTEDAY, HR, WEATHER_ID,
         TEMP, ATEMP, HUM, WINDSPEED, CASUAL, REGISTERED)
    SELECT
        999999,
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
    WHERE INSTANT = 1;

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate unique INSERT accepted.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Duplicate unique INSERT rejected.');
END;
/

-- TEST 6: Duplicate unique value UPDATE
BEGIN
    UPDATE SEASON
    SET SEASON_NAME = (SELECT SEASON_NAME
                       FROM SEASON
                       WHERE SEASON_ID = 1)
    WHERE SEASON_ID = 2;

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate unique UPDATE accepted.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Duplicate unique UPDATE rejected.');
END;
/

-- TEST 7: Invalid CHECK INSERT
BEGIN
    INSERT INTO HOUR_DIM (HR)
    VALUES (24);

    DBMS_OUTPUT.PUT_LINE('FAIL: Invalid CHECK INSERT accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid CHECK INSERT rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 8: Invalid CHECK UPDATE
BEGIN
    UPDATE HOURLY_RENTAL
    SET HUM = 101
    WHERE INSTANT = 1;

    DBMS_OUTPUT.PUT_LINE('FAIL: Invalid CHECK UPDATE accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid CHECK UPDATE rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 9: NOT NULL INSERT
BEGIN
    INSERT INTO DATE_DIM
        (DTEDAY, SEASON_ID, YR, MNTH, HOLIDAY, WEEKDAY, WORKINGDAY)
    VALUES
        (NULL, 1, 0, 1, 0, 2, 1);

    DBMS_OUTPUT.PUT_LINE('FAIL: NULL INSERT accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1400 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: NOT NULL INSERT rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/
/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP: I
FILE: 08_constraint_tests.sql
DESCRIPTION: Tests PRIMARY KEY, FOREIGN KEY, UNIQUE,
             CHECK and NOT NULL constraints.
============================================================
*/

SET SERVEROUTPUT ON;

-- TEST 1: Duplicate PRIMARY KEY INSERT
BEGIN
    INSERT INTO SEASON (SEASON_ID, SEASON_NAME)
    VALUES (1, 'Test');

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate PK INSERT accepted.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Duplicate PK INSERT rejected.');
END;
/

-- TEST 2: Duplicate PRIMARY KEY UPDATE
BEGIN
    UPDATE HOURLY_RENTAL
    SET INSTANT = 1
    WHERE INSTANT = 2;

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate PK UPDATE accepted.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Duplicate PK UPDATE rejected.');
END;
/

-- TEST 3: Invalid FOREIGN KEY INSERT
BEGIN
    INSERT INTO DATE_DIM
        (DTEDAY, SEASON_ID, YR, MNTH, HOLIDAY, WEEKDAY, WORKINGDAY)
    VALUES
        (DATE '2030-01-01', 9, 0, 1, 0, 2, 1);

    DBMS_OUTPUT.PUT_LINE('FAIL: Invalid FK INSERT accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid FK INSERT rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 4: Invalid FOREIGN KEY UPDATE
BEGIN
    UPDATE DATE_DIM
    SET SEASON_ID = 9
    WHERE DTEDAY = DATE '2011-01-01';

    DBMS_OUTPUT.PUT_LINE('FAIL: Invalid FK UPDATE accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid FK UPDATE rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 5: Duplicate UNIQUE value INSERT
BEGIN
    INSERT INTO HOURLY_RENTAL
        (INSTANT, DTEDAY, HR, WEATHER_ID,
         TEMP, ATEMP, HUM, WINDSPEED, CASUAL, REGISTERED)
    SELECT
        99998,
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
    WHERE INSTANT = 1;

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate UNIQUE INSERT accepted.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Duplicate UNIQUE INSERT rejected.');
END;
/

-- TEST 6: Duplicate UNIQUE value UPDATE
BEGIN
    UPDATE SEASON
    SET SEASON_NAME = (
        SELECT SEASON_NAME
        FROM SEASON
        WHERE SEASON_ID = 1
    )
    WHERE SEASON_ID = 2;

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate UNIQUE UPDATE accepted.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Duplicate UNIQUE UPDATE rejected.');
END;
/

-- TEST 7: Invalid CHECK INSERT
BEGIN
    INSERT INTO HOUR_DIM (HR)
    VALUES (24);

    DBMS_OUTPUT.PUT_LINE('FAIL: Invalid CHECK INSERT accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid CHECK INSERT rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 8: Invalid CHECK UPDATE
BEGIN
    UPDATE HOURLY_RENTAL
    SET HUM = 1.01
    WHERE INSTANT = 1;

    DBMS_OUTPUT.PUT_LINE('FAIL: Invalid CHECK UPDATE accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: Invalid CHECK UPDATE rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 9: NOT NULL INSERT
BEGIN
    INSERT INTO DATE_DIM
        (DTEDAY, SEASON_ID, YR, MNTH, HOLIDAY, WEEKDAY, WORKINGDAY)
    VALUES
        (NULL, 1, 0, 1, 0, 2, 1);

    DBMS_OUTPUT.PUT_LINE('FAIL: NULL INSERT accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1400 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: NOT NULL INSERT rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- TEST 10: NOT NULL UPDATE
BEGIN
    UPDATE DATE_DIM
    SET DTEDAY = NULL
    WHERE DTEDAY = DATE '2011-01-01';

    DBMS_OUTPUT.PUT_LINE('FAIL: NULL UPDATE accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -1407 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: NOT NULL UPDATE rejected.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
        END IF;
END;
/

-- No permanent test data should remain.
ROLLBACK;
