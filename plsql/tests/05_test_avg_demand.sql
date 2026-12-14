/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 05_test_avg_demand.sql
  Purpose: Test FN_AVG_DEMAND with valid and invalid inputs.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_expected NUMBER;
    v_actual   NUMBER;
    v_count    NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('===== FUNCTION 2 TEST =====');

    -- Test 1: Valid date range.
    SELECT ROUND(AVG(CASUAL + REGISTERED), 2), COUNT(*)
    INTO v_expected, v_count
    FROM HOURLY_RENTAL
    WHERE DTEDAY >= DATE '2011-01-01'
      AND DTEDAY < DATE '2011-01-03';

    v_actual := FN_AVG_DEMAND(
        DATE '2011-01-01',
        DATE '2011-01-02'
    );

    DBMS_OUTPUT.PUT_LINE('Expected average: ' || v_expected);
    DBMS_OUTPUT.PUT_LINE('Function result: ' || v_actual);

    IF v_actual = v_expected THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Average demand calculated correctly.');
    ELSE
        RAISE_APPLICATION_ERROR(-20101, 'Average demand result is incorrect.');
    END IF;

    -- Test 2: Reversed date range.
    BEGIN
        v_actual := FN_AVG_DEMAND(
            DATE '2011-01-03',
            DATE '2011-01-01'
        );

        RAISE_APPLICATION_ERROR(-20102, 'Reversed dates were not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20042 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Reversed date range handled correctly.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Test 3: Date range with no records.
    BEGIN
        v_actual := FN_AVG_DEMAND(
            DATE '2010-01-01',
            DATE '2010-01-02'
        );

        RAISE_APPLICATION_ERROR(-20103, 'Empty date range was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20043 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Empty date range handled correctly.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Test 4: NULL input.
    BEGIN
        v_actual := FN_AVG_DEMAND(
            NULL,
            DATE '2011-01-02'
        );

        RAISE_APPLICATION_ERROR(-20104, 'NULL input was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20041 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: NULL input handled correctly.');
            ELSE
                RAISE;
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('===== FUNCTION 2 TEST COMPLETED =====');
END;
/
