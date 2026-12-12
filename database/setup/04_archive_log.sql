-- =========================================================
-- Project: Bike-Sharing Demand Analysis and Operational
--          Decision Support System
-- Student: Uwakowe Stephanie
-- Student ID: 20251SEN142
-- Group: I
-- Phase III: Archive Logging Configuration
-- =========================================================

-- ARCHIVELOG is a CDB-level database setting.
-- It cannot be enabled for only one PDB because all PDBs
-- share the CDB's redo log infrastructure.

-- Run as SYSDBA from CDB$ROOT.

SHOW CON_NAME;

-- Check the current archive logging configuration.
ARCHIVE LOG LIST;

-- Steps performed to enable ARCHIVELOG on the local database:
--
-- 1. SHUTDOWN IMMEDIATE;
-- 2. STARTUP MOUNT;
-- 3. ALTER DATABASE ARCHIVELOG;
-- 4. ALTER DATABASE OPEN;
--
-- These steps require a database restart and must be
-- performed from CDB$ROOT as SYSDBA.
-- ARCHIVELOG has already been enabled on this database.
-- Do not execute the restart steps again unnecessarily.

-- Verify archive logging mode.
SELECT LOG_MODE
FROM V$DATABASE;

-- Verify that the database is open.
SELECT STATUS
FROM V$INSTANCE;

-- =========================================================
-- End of script
-- =========================================================
