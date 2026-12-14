
-- File: 10_test_generate_alerts_invalid_inputs.sql
-- Project: Bike-Sharing Demand Analysis and Operational Decision Support System
-- Student: Uwakowe Stephanie
-- Student ID: 20251SEN142
-- Group: I
-- Purpose: Test invalid inputs for PRC_GENERATE_DEMAND_ALERTS

SET SERVEROUTPUT ON;

DECLARE
    v_rows_created PLS_INTEGER;

BEGIN
    DBMS_OUTPUT.PUT_LINE('===== INVALID INPUT TEST =====');

    -- Test 1: NULL start date
    BEGIN
        PRC_GENERATE_DEMAND_ALERTS(
            NULL,
            DATE '2011-01-02',
            100,
            v_rows_created
        );

        DBMS_OUTPUT.PUT_LINE('FAIL: NULL start date was accepted.');

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20001 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: NULL start date handled correctly.'
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'FAIL: Unexpected error: ' || SQLERRM
                );
            END IF;
    END;

    -- Test 2: End date before start date
    BEGIN
        PRC_GENERATE_DEMAND_ALERTS(
            DATE '2011-01-02',
            DATE '2011-01-01',
            100,
            v_rows_created
        );

        DBMS_OUTPUT.PUT_LINE('FAIL: Reversed dates were accepted.');

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20002 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: Reversed date range handled correctly.'
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'FAIL: Unexpected error: ' || SQLERRM
                );
            END IF;
    END;

    -- Test 3: Zero threshold
    BEGIN
        PRC_GENERATE_DEMAND_ALERTS(
            DATE '2011-01-01',
            DATE '2011-01-02',
            0,
            v_rows_created
        );

        DBMS_OUTPUT.PUT_LINE('FAIL: Zero threshold was accepted.');

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20003 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS: Zero threshold handled correctly.'
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'FAIL: Unexpected error: ' || SQLERRM
                );
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('===== INVALID INPUT TEST COMPLETED =====');
END;
/
