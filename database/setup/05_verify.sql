-- =========================================================
-- Project: Bike-Sharing Demand Analysis and Operational
--          Decision Support System
-- Student: Uwakowe Stephanie
-- Student ID: 20251SEN142
-- Group: I
-- Phase III: Database Verification
-- =========================================================

-- PART 1: Verify PDB status.
-- Run as SYSDBA from CDB$ROOT.

SHOW CON_NAME;

SELECT NAME, OPEN_MODE
FROM V$PDBS
WHERE NAME = 'I_20251SEN142_STEPHANIE_BK_DB';

-- PART 2: Verify ARCHIVELOG mode.
-- Run as SYSDBA from CDB$ROOT.

SELECT LOG_MODE
FROM V$DATABASE;

-- PART 3: Verify HTTPS port.

SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS HTTPS_PORT
FROM DUAL;

-- PART 4: Switch to the project PDB.
ALTER SESSION SET CONTAINER = I_20251SEN142_STEPHANIE_BK_DB;

-- PART 5: Verify administrator account.

SELECT USERNAME,
       ACCOUNT_STATUS,
       DEFAULT_TABLESPACE,
       TEMPORARY_TABLESPACE
FROM DBA_USERS
WHERE USERNAME = 'STEPHANIE_ADMIN';

-- PART 6: Verify DBA role.

SELECT GRANTED_ROLE, DEFAULT_ROLE
FROM DBA_ROLE_PRIVS
WHERE GRANTEE = 'STEPHANIE_ADMIN';

-- PART 7: Verify permanent tablespaces.

SELECT TABLESPACE_NAME,
       ROUND(BYTES / 1024 / 1024, 2) AS SIZE_MB,
       AUTOEXTENSIBLE,
       ROUND(MAXBYTES / 1024 / 1024, 2) AS MAX_SIZE_MB
FROM DBA_DATA_FILES
WHERE TABLESPACE_NAME IN ('BIKESHARE_DATA', 'BIKESHARE_IDX')
ORDER BY TABLESPACE_NAME;

-- PART 8: Verify temporary tablespace.

SELECT TABLESPACE_NAME,
       ROUND(BYTES / 1024 / 1024, 2) AS SIZE_MB,
       AUTOEXTENSIBLE,
       ROUND(MAXBYTES / 1024 / 1024, 2) AS MAX_SIZE_MB
FROM DBA_TEMP_FILES
WHERE TABLESPACE_NAME = 'BIKESHARE_TEMP';

-- PART 9: Verify unlimited quotas.

SELECT TABLESPACE_NAME, MAX_BYTES
FROM DBA_TS_QUOTAS
WHERE USERNAME = 'STEPHANIE_ADMIN'
AND TABLESPACE_NAME IN ('BIKESHARE_DATA', 'BIKESHARE_IDX')
ORDER BY TABLESPACE_NAME;

-- =========================================================
-- End of script
-- =========================================================
