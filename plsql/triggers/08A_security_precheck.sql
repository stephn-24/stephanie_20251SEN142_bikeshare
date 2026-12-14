
-- ============================================================
-- PROJECT : Bike-Sharing Demand Analysis and Operational
--           Decision Support System
-- COURSE  : INSY 8311 - Database Development with PL/SQL
-- STUDENT : Uwakowe Stephanie
-- ID      : 20251SEN142
-- GROUP   : I
-- PHASE   : VI - Advanced Programming and Auditing
-- FILE    : 08A_security_precheck.sql
-- PURPOSE : Inspect current PDB, user, roles, and privileges
--           before implementing access control tests.
-- ============================================================

SET PAGESIZE 100
SET LINESIZE 200
SET SERVEROUTPUT ON

PROMPT
PROMPT ==========================================
PROMPT 1. CURRENT DATABASE AND PDB INFORMATION
PROMPT ==========================================

SELECT
    SYS_CONTEXT('USERENV', 'DB_NAME') AS DATABASE_NAME,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS PDB_NAME,
    SYS_CONTEXT('USERENV', 'SESSION_USER') AS SESSION_USER,
    SYS_CONTEXT('USERENV', 'CURRENT_USER') AS CURRENT_USER,
    SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') AS CURRENT_SCHEMA
FROM DUAL;

PROMPT
PROMPT ==========================================
PROMPT 2. ROLES GRANTED TO THE CURRENT USER
PROMPT ==========================================

SELECT
    USERNAME,
    GRANTED_ROLE,
    ADMIN_OPTION,
    DEFAULT_ROLE
FROM USER_ROLE_PRIVS
ORDER BY GRANTED_ROLE;

PROMPT
PROMPT ==========================================
PROMPT 3. DIRECT SYSTEM PRIVILEGES
PROMPT ==========================================

SELECT
    PRIVILEGE,
    ADMIN_OPTION
FROM USER_SYS_PRIVS
ORDER BY PRIVILEGE;

PROMPT
PROMPT ==========================================
PROMPT 4. IMPORTANT EFFECTIVE SESSION PRIVILEGES
PROMPT ==========================================

SELECT PRIVILEGE
FROM SESSION_PRIVS
WHERE PRIVILEGE IN (
    'CREATE SESSION',
    'CREATE USER',
    'ALTER USER',
    'DROP USER',
    'CREATE ROLE',
    'CREATE TABLE',
    'CREATE TRIGGER',
    'CREATE PROCEDURE',
    'CREATE ANY TABLE',
    'ALTER ANY TABLE',
    'DROP ANY TABLE',
    'GRANT ANY PRIVILEGE',
    'GRANT ANY ROLE'
)
ORDER BY PRIVILEGE;

PROMPT
PROMPT ==========================================
PROMPT 5. OBJECT PRIVILEGES GRANTED BY THIS USER
PROMPT ==========================================

SELECT
    GRANTEE,
    TABLE_NAME,
    PRIVILEGE,
    GRANTABLE,
    TYPE
FROM USER_TAB_PRIVS_MADE
ORDER BY GRANTEE, TABLE_NAME, PRIVILEGE;

PROMPT
PROMPT ==========================================
PROMPT 6. OBJECT PRIVILEGES RECEIVED BY THIS USER
PROMPT ==========================================

SELECT
    GRANTOR,
    TABLE_NAME,
    PRIVILEGE,
    GRANTABLE,
    TYPE
FROM USER_TAB_PRIVS_RECD
ORDER BY GRANTOR, TABLE_NAME, PRIVILEGE;

PROMPT
PROMPT ==========================================
PROMPT 7. IMPORTANT PHASE VI OBJECT STATUS
PROMPT ==========================================

SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN (
    'HOLIDAYS',
    'AUDIT_LOG',
    'PKG_BIKE_CLOCK',
    'FN_IS_RESTRICTED_DAY',
    'PRC_LOG_AUDIT',
    'PRC_ENFORCE_RULE',
    'TRG_HOURLY_RENTAL_RULE'
)
ORDER BY OBJECT_TYPE, OBJECT_NAME;

PROMPT
PROMPT ==========================================
PROMPT SECURITY PRE-CHECK COMPLETED
PROMPT ==========================================
