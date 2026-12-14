/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 07_test_peak_hour.sql
  Purpose: Test FN_PEAK_HOUR with valid and invalid dates.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_expected HOURLY_RENTAL.HR%TYPE;
    v_actual   HOURLY_RENTAL.HR%TYPE;
    v_count    NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('===== FUNCTION 4 TEST =====');

    -- Test 1: Compare the function with the expected busiest hour.
    SELECT HR
    INTO v_expected
    FROM (
        SELECT HR,
               SUM(CASUAL + REGISTERED) AS TOTAL_DEMAND
        FROM HOURLY_RENTAL
        WHERE DTEDAY = DATE '2011-01-01'
        GROUP BY HR
        ORDER BY TOTAL_DEMAND DESC, HR ASC
    )
    WHERE ROWNUM = 1;

    v_actual := FN_PEAK_HOUR(DATE '2011-01-01');

    DBMS_OUTPUT.PUT_LINE('Expected peak hour: ' || v_expected);
    DBMS_OUTPUT.PUT_LINE('Function result: ' || v_actual);

    IF v_actual = v_expected THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Peak hour identified correctly.');
    ELSE
        RAISE_APPLICATION_ERROR(-20121, 'Peak hour result is incorrect.');
    END IF;

    -- Test 2: Date with no rental records.
    BEGIN
        v_actual := FN_PEAK_HOUR(DATE '2010-01-01');

        RAISE_APPLICATION_ERROR(-20122, 'Empty date was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20062 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Date without records handled correctly.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Test 3: NULL date.
    BEGIN
        v_actual := FN_PEAK_HOUR(NULL);

        RAISE_APPLICATION_ERROR(-20123, 'NULL date was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20061 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: NULL date handled correctly.');
            ELSE
                RAISE;
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('===== FUNCTION 4 TEST COMPLETED =====');
END;
/
