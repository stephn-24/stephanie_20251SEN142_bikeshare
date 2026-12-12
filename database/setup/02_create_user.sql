-- =========================================================
-- Project: Bike-Sharing Demand Analysis and Operational
--          Decision Support System
-- Student: Uwakowe Stephanie
-- Student ID: 20251SEN142
-- Group: I
-- Phase III: PDB Administration
-- =========================================================

-- Run as SYSDBA.
-- Switch to the project PDB before creating the user.

ALTER SESSION SET CONTAINER = I_20251SEN142_STEPHANIE_BK_DB;

-- Create the project administrator.
-- Replace the placeholder with the required lab password
-- before execution. Never commit a real password to GitHub.

CREATE USER stephanie_admin
IDENTIFIED BY "<SET_PRIVATE_PASSWORD>"
DEFAULT TABLESPACE bikeshare_data
TEMPORARY TABLESPACE bikeshare_temp;

-- Grant DBA privileges.
GRANT DBA TO stephanie_admin;

-- Grant unlimited quota on the data and index tablespaces.
ALTER USER stephanie_admin QUOTA UNLIMITED ON bikeshare_data;

ALTER USER stephanie_admin QUOTA UNLIMITED ON bikeshare_idx;

-- Verify the administrator account.
SELECT USERNAME,
       ACCOUNT_STATUS,
       DEFAULT_TABLESPACE,
       TEMPORARY_TABLESPACE
FROM DBA_USERS
WHERE USERNAME = 'STEPHANIE_ADMIN';

-- Verify the DBA role.
SELECT GRANTED_ROLE, DEFAULT_ROLE
FROM DBA_ROLE_PRIVS
WHERE GRANTEE = 'STEPHANIE_ADMIN';

-- Verify tablespace quotas.
SELECT TABLESPACE_NAME, MAX_BYTES
FROM DBA_TS_QUOTAS
WHERE USERNAME = 'STEPHANIE_ADMIN'
ORDER BY TABLESPACE_NAME;

-- =========================================================
-- End of script
-- =========================================================
