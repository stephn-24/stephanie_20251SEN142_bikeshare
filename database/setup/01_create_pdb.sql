-- =========================================================
-- Project: Bike-Sharing Demand Analysis and Operational
--          Decision Support System
-- Student: Uwakowe Stephanie
-- Student ID: 20251SEN142
-- Group: I
-- Phase III: Database (PDB) Creation
-- =========================================================

-- Run this script as SYSDBA from CDB$ROOT.
-- Run only once because the PDB must not already exist.

SHOW CON_NAME;

CREATE PLUGGABLE DATABASE i_20251sen142_stephanie_bk_db
    ADMIN USER stephanie_pdb_admin
    IDENTIFIED BY "<SET_PRIVATE_PASSWORD>"
    ROLES = (DBA)
    FILE_NAME_CONVERT = (
        '/opt/oracle/oradata/FREE/pdbseed/',
        '/opt/oracle/oradata/FREE/i_20251sen142_stephanie_bk_db/'
    );

-- Open the newly created PDB.
ALTER PLUGGABLE DATABASE i_20251sen142_stephanie_bk_db OPEN;

-- Save the open state so the PDB opens automatically
-- after a database restart.
ALTER PLUGGABLE DATABASE i_20251sen142_stephanie_bk_db SAVE STATE;

-- Verify PDB status.
SELECT NAME, OPEN_MODE
FROM V$PDBS
WHERE NAME = 'I_20251SEN142_STEPHANIE_BK_DB';

-- =========================================================
-- End of script
-- =========================================================
