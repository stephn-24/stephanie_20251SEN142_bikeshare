
-- ============================================================
-- PROJECT : Bike-Sharing Demand Analysis and Operational
--           Decision Support System
-- COURSE  : INSY 8311 - Database Development with PL/SQL
-- STUDENT : Uwakowe Stephanie
-- ID      : 20251SEN142
-- GROUP   : I
-- PHASE   : VI - Advanced Programming and Auditing
-- FILE    : 08B_create_restricted_test_user.sql
-- PURPOSE : Create a restricted database user to test
--           access control and least-privilege security.
-- ============================================================

SET SERVEROUTPUT ON

PROMPT
PROMPT ==========================================
PROMPT CREATING RESTRICTED TEST USER
PROMPT ==========================================

-- Replace the sample password with a strong,
-- unique password before running this script.
-- Do not share your password in screenshots or chat.

CREATE USER BIKE_APP_TEST
IDENTIFIED BY "Replace_With_Your_Strong_Password_2026!";

-- Give the user permission to connect only.
-- No table, trigger, procedure, or package privileges.

GRANT CREATE SESSION TO BIKE_APP_TEST;

PROMPT
PROMPT ==========================================
PROMPT VERIFYING TEST USER
PROMPT ==========================================

SELECT
    USERNAME,
    ACCOUNT_STATUS,
    DEFAULT_TABLESPACE
FROM DBA_USERS
WHERE USERNAME = 'BIKE_APP_TEST';

PROMPT
PROMPT ==========================================
PROMPT VERIFYING SYSTEM PRIVILEGES
PROMPT ==========================================

SELECT
    GRANTEE,
    PRIVILEGE
FROM DBA_SYS_PRIVS
WHERE GRANTEE = 'BIKE_APP_TEST'
ORDER BY PRIVILEGE;

PROMPT
PROMPT ==========================================
PROMPT VERIFYING OBJECT PRIVILEGES
PROMPT ==========================================

SELECT
    OWNER,
    TABLE_NAME,
    PRIVILEGE
FROM DBA_TAB_PRIVS
WHERE GRANTEE = 'BIKE_APP_TEST'
ORDER BY OWNER, TABLE_NAME, PRIVILEGE;

PROMPT
PROMPT RESTRICTED USER SETUP COMPLETED
PROMPT ==========================================
