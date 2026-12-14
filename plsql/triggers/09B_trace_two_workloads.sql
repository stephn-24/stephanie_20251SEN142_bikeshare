
-- ============================================================
-- PROJECT : Bike-Sharing Demand Analysis and Operational
--           Decision Support System
-- COURSE  : INSY 8311 - Database Development with PL/SQL
-- STUDENT : Uwakowe Stephanie
-- ID      : 20251SEN142
-- GROUP   : I
-- PHASE   : VI - Advanced Programming and Auditing
-- FILE    : 09B_trace_two_workloads.sql
-- PURPOSE : Trace two different read-only workloads using
--           Oracle SQL Trace for TKPROF analysis.
-- ============================================================

SET SERVEROUTPUT ON
SET TIMING ON
SET LINESIZE 200
SET PAGESIZE 100

PROMPT
PROMPT ==========================================
PROMPT VERIFY DATABASE SESSION
PROMPT ==========================================

SELECT
    SYS_CONTEXT('USERENV', 'SESSION_USER') AS SESSION_USER,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS PDB_NAME
FROM DUAL;

-- Give the trace file a recognizable identifier.
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'PHASE6_BIKE';

PROMPT
PROMPT ==========================================
PROMPT WORKLOAD 1: HOURLY RENTAL SUMMARY
PROMPT ==========================================

-- Start tracing workload 1.
BEGIN
    DBMS_SESSION.SESSION_TRACE_ENABLE(
        WAITS => TRUE,
        BINDS => FALSE
    );
END;
/

SELECT
    COUNT(*) AS TOTAL_RECORDS,
    ROUND(AVG(CASUAL + REGISTERED), 2) AS AVG_RENTALS,
    MAX(CASUAL + REGISTERED) AS MAX_RENTALS
FROM HOURLY_RENTAL;

-- Stop tracing workload 1.
BEGIN
    DBMS_SESSION.SESSION_TRACE_DISABLE;
END;
/

PROMPT
PROMPT WORKLOAD 1 TRACE COMPLETED

PROMPT
PROMPT ==========================================
PROMPT WORKLOAD 2: HOURLY DEMAND ANALYSIS
PROMPT ==========================================

-- Start tracing workload 2.
BEGIN
    DBMS_SESSION.SESSION_TRACE_ENABLE(
        WAITS => TRUE,
        BINDS => FALSE
    );
END;
/

SELECT
    HR,
    COUNT(*) AS RECORD_COUNT,
    ROUND(AVG(CASUAL + REGISTERED), 2) AS AVG_RENTALS
FROM HOURLY_RENTAL
GROUP BY HR
ORDER BY HR;

-- Stop tracing workload 2.
BEGIN
    DBMS_SESSION.SESSION_TRACE_DISABLE;
END;
/

PROMPT
PROMPT WORKLOAD 2 TRACE COMPLETED

PROMPT
PROMPT ==========================================
PROMPT TRACE FILE INFORMATION
PROMPT ==========================================

SELECT
    NAME,
    VALUE
FROM V$DIAG_INFO
WHERE NAME IN (
    'Diag Trace',
    'Default Trace File'
)
ORDER BY NAME;

PROMPT
PROMPT BOTH WORKLOADS TRACED SUCCESSFULLY
PROMPT ==========================================
