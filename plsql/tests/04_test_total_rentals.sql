/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 04_test_total_rentals.sql
  Purpose: Test FN_TOTAL_RENTALS with valid and invalid inputs.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_instant  HOURLY_RENTAL.INSTANT%TYPE;
    v_expected NUMBER;
    v_actual   NUMBER;
    v_rejected BOOLEAN;
BEGIN
    DBMS_OUTPUT.PUT_LINE('===== FUNCTION 1 TEST =====');

    -- Test 1: Valid rental record.
    SELECT INSTANT, CASUAL + REGISTERED
    INTO v_instant, v_expected
    FROM HOURLY_RENTAL
    WHERE INSTANT = (
        SELECT MIN(INSTANT)
        FROM HOURLY_RENTAL
    );

    v_actual := FN_TOTAL_RENTALS(v_instant);

    DBMS_OUTPUT.PUT_LINE('Expected total: ' || v_expected);
    DBMS_OUTPUT.PUT_LINE('Function result: ' || v_actual);

    IF v_actual = v_expected THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Total rentals calculated correctly.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20141,
            'Total rentals calculation is incorrect.'
        );
    END IF;

    -- Test 2: Nonexistent rental record.
    v_rejected := FALSE;

    BEGIN
        v_actual := FN_TOTAL_RENTALS(999999999);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20032 THEN
                v_rejected := TRUE;
            ELSE
                RAISE;
            END IF;
    END;

    IF v_rejected THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: Nonexistent rental ID handled correctly.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20142,
            'Nonexistent rental ID was not rejected.'
        );
    END IF;

    -- Test 3: NULL rental ID.
    v_rejected := FALSE;

    BEGIN
        v_actual := FN_TOTAL_RENTALS(NULL);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20031 THEN
                v_rejected := TRUE;
            ELSE
                RAISE;
            END IF;
    END;

    IF v_rejected THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS: NULL rental ID handled correctly.'
        );
    ELSE
        RAISE_APPLICATION_ERROR(
            -20143,
            'NULL rental ID was not rejected.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        '===== FUNCTION 1 TEST COMPLETED ====='
    );
END;
/
