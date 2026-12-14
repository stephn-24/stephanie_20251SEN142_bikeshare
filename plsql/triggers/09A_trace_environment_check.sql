
-- ============================================================
-- PROJECT : Bike-Sharing Demand Analysis and Operational
--           Decision Support System
-- COURSE  : INSY 8311 - Database Development with PL/SQL
-- STUDENT : Uwakowe Stephanie
-- ID      : 20251SEN142
-- GROUP   : I
-- PHASE   : VI - Advanced Programming and Auditing
-- FILE    : 09A_trace_environment_check.sql
-- PURPOSE : Inspect Oracle instance, current session,
--           trace-file location and SQL Trace availability.
-- ============================================================

SET LINESIZE 220
SET PAGESIZE 100

PROMPT
PROMPT ==========================================
PROMPT 1. DATABASE INFORMATION
PROMPT ==========================================

SELECT
    SYS_CONTEXT('USERENV', 'DB_NAME') AS DATABASE_NAME,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS PDB_NAME,
    SYS_CONTEXT('USERENV', 'SESSION_USER') AS SESSION_USER
FROM DUAL;

PROMPT
PROMPT ==========================================
PROMPT 2. ORACLE INSTANCE INFORMATION
PROMPT ==========================================

SELECT
    INSTANCE_NAME,
    HOST_NAME,
    VERSION,
    STATUS
FROM V$INSTANCE;

PROMPT
PROMPT ==========================================
PROMPT 3. CURRENT SESSION INFORMATION
PROMPT ==========================================

SELECT
    S.SID,
    S.SERIAL#,
    S.USERNAME,
    S.STATUS,
    P.SPID AS SERVER_PROCESS_ID,
    P.TRACEFILE AS SESSION_TRACE_FILE
FROM V$SESSION S
JOIN V$PROCESS P
    ON S.PADDR = P.ADDR
WHERE S.AUDSID = SYS_CONTEXT('USERENV', 'SESSIONID');

PROMPT
PROMPT ==========================================
PROMPT 4. TRACE DIRECTORY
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
PROMPT ==========================================
PROMPT 5. SQL TRACE PACKAGE AVAILABILITY
PROMPT ==========================================

SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM ALL_OBJECTS
WHERE OWNER = 'SYS'
AND OBJECT_NAME = 'DBMS_SESSION'
ORDER BY OBJECT_TYPE;

PROMPT
PROMPT TRACE ENVIRONMENT CHECK COMPLETED
PROMPT ==========================================
