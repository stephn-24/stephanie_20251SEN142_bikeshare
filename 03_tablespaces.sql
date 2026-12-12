-- =========================================================
-- Project: Bike-Sharing Demand Analysis and Operational
--          Decision Support System
-- Student: Uwakowe Stephanie
-- Student ID: 20251SEN142
-- Group: I
-- Phase III: Tablespace Creation
-- =========================================================

-- Run as SYSDBA from CDB$ROOT.
-- Switch to the project PDB.

ALTER SESSION SET CONTAINER = I_20251SEN142_STEPHANIE_BK_DB;

-- 1. Create the permanent data tablespace.
CREATE TABLESPACE bikeshare_data
DATAFILE '/opt/oracle/oradata/FREE/i_20251sen142_stephanie_bk_db/bikeshare_data01.dbf'
SIZE 100M
AUTOEXTEND ON
NEXT 10M
MAXSIZE 1G;

-- 2. Create the permanent index tablespace.
CREATE TABLESPACE bikeshare_idx
DATAFILE '/opt/oracle/oradata/FREE/i_20251sen142_stephanie_bk_db/bikeshare_idx01.dbf'
SIZE 50M
AUTOEXTEND ON
NEXT 10M
MAXSIZE 500M;

-- 3. Create the temporary tablespace.
CREATE TEMPORARY TABLESPACE bikeshare_temp
TEMPFILE '/opt/oracle/oradata/FREE/i_20251sen142_stephanie_bk_db/bikeshare_temp01.dbf'
SIZE 50M
AUTOEXTEND ON
NEXT 10M
MAXSIZE 500M;

-- 4. Verify permanent tablespaces.
SELECT TABLESPACE_NAME,
       ROUND(BYTES / 1024 / 1024, 2) AS SIZE_MB,
       AUTOEXTENSIBLE,
       ROUND(MAXBYTES / 1024 / 1024, 2) AS MAX_SIZE_MB
FROM DBA_DATA_FILES
WHERE TABLESPACE_NAME IN ('BIKESHARE_DATA', 'BIKESHARE_IDX')
ORDER BY TABLESPACE_NAME;

-- 5. Verify temporary tablespace.
SELECT TABLESPACE_NAME,
       ROUND(BYTES / 1024 / 1024, 2) AS SIZE_MB,
       AUTOEXTENSIBLE,
       ROUND(MAXBYTES / 1024 / 1024, 2) AS MAX_SIZE_MB
FROM DBA_TEMP_FILES
WHERE TABLESPACE_NAME = 'BIKESHARE_TEMP';

-- =========================================================
-- End of script
-- =========================================================
