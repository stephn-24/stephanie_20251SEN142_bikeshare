/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 06_test_demand_level.sql
  Purpose: Test FN_DEMAND_LEVEL with normal and invalid inputs.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_result VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('===== FUNCTION 3 TEST =====');

    -- Test 1: Demand below threshold.
    v_result := FN_DEMAND_LEVEL(50, 100);

    IF v_result = 'NORMAL' THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Normal demand classified correctly.');
    ELSE
        RAISE_APPLICATION_ERROR(-20111, 'Normal demand classification failed.');
    END IF;

    -- Test 2: Demand at threshold.
    v_result := FN_DEMAND_LEVEL(100, 100);

    IF v_result = 'HIGH' THEN
        DBMS_OUTPUT.PUT_LINE('PASS: High demand classified correctly.');
    ELSE
        RAISE_APPLICATION_ERROR(-20112, 'High demand classification failed.');
    END IF;

    -- Test 3: Demand at twice the threshold.
    v_result := FN_DEMAND_LEVEL(200, 100);

    IF v_result = 'VERY HIGH' THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Very high demand classified correctly.');
    ELSE
        RAISE_APPLICATION_ERROR(-20113, 'Very high demand classification failed.');
    END IF;

    -- Test 4: Negative actual demand.
    BEGIN
        v_result := FN_DEMAND_LEVEL(-1, 100);
        RAISE_APPLICATION_ERROR(-20114, 'Negative demand was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20051 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Negative demand handled correctly.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Test 5: Zero threshold.
    BEGIN
        v_result := FN_DEMAND_LEVEL(100, 0);
        RAISE_APPLICATION_ERROR(-20115, 'Zero threshold was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20052 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Invalid threshold handled correctly.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Test 6: NULL input.
    BEGIN
        v_result := FN_DEMAND_LEVEL(NULL, 100);
        RAISE_APPLICATION_ERROR(-20116, 'NULL demand was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20051 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: NULL demand handled correctly.');
            ELSE
                RAISE;
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('===== FUNCTION 3 TEST COMPLETED =====');
END;
/
