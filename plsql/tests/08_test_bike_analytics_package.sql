/*
  Project: Bike-Sharing Demand Analysis and
           Operational Decision Support System
  Student: Uwakowe Stephanie
  Student ID: 20251SEN142
  Group: I
  File: 08_test_bike_analytics_package.sql
  Purpose: Test public functions in PKG_BIKE_ANALYTICS.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_average NUMBER;
    v_peak    NUMBER;
    v_level   VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('===== PACKAGE TEST =====');

    -- Test 1: Average demand.
    v_average := PKG_BIKE_ANALYTICS.AVG_DEMAND(
        DATE '2011-01-01',
        DATE '2011-01-02'
    );

    IF v_average = 38 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Package average demand works.');
    ELSE
        RAISE_APPLICATION_ERROR(-20131, 'Package average demand is incorrect.');
    END IF;

    -- Test 2: Peak hour.
    v_peak := PKG_BIKE_ANALYTICS.PEAK_HOUR(DATE '2011-01-01');

    IF v_peak = 15 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Package peak hour works.');
    ELSE
        RAISE_APPLICATION_ERROR(-20132, 'Package peak hour is incorrect.');
    END IF;

    -- Test 3: Demand classification.
    v_level := PKG_BIKE_ANALYTICS.DEMAND_LEVEL(200, 100);

    IF v_level = 'VERY HIGH' THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Package demand classification works.');
    ELSE
        RAISE_APPLICATION_ERROR(-20133, 'Package demand classification is incorrect.');
    END IF;

    -- Test 4: Private date validation through AVG_DEMAND.
    BEGIN
        v_average := PKG_BIKE_ANALYTICS.AVG_DEMAND(
            DATE '2011-01-03',
            DATE '2011-01-01'
        );

        RAISE_APPLICATION_ERROR(-20134, 'Invalid date range was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20072 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Private date validation works.');
            ELSE
                RAISE;
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('===== PACKAGE TEST COMPLETED =====');
END;
/
