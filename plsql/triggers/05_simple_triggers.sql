/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP: I
PHASE: VI - Advanced Programming and Auditing
FILE: 05_simple_triggers.sql
DESCRIPTION: Creates simple statement-level triggers to
             enforce weekday and public holiday restrictions.
RUN AS: STEPHANIE_ADMIN
============================================================
*/

-- ========================================================
-- 1. DEMAND_ALERT TRIGGER
-- ========================================================

CREATE OR REPLACE TRIGGER TRG_DEMAND_ALERT_RULE
BEFORE INSERT OR UPDATE OR DELETE
ON DEMAND_ALERT
BEGIN
    IF INSERTING THEN
        PRC_ENFORCE_RULE('DEMAND_ALERT', 'INSERT');
    ELSIF UPDATING THEN
        PRC_ENFORCE_RULE('DEMAND_ALERT', 'UPDATE');
    ELSIF DELETING THEN
        PRC_ENFORCE_RULE('DEMAND_ALERT', 'DELETE');
    END IF;
END;
/

-- ========================================================
-- 2. DATE_DIM TRIGGER
-- ========================================================

CREATE OR REPLACE TRIGGER TRG_DATE_DIM_RULE
BEFORE INSERT OR UPDATE OR DELETE
ON DATE_DIM
BEGIN
    IF INSERTING THEN
        PRC_ENFORCE_RULE('DATE_DIM', 'INSERT');
    ELSIF UPDATING THEN
        PRC_ENFORCE_RULE('DATE_DIM', 'UPDATE');
    ELSIF DELETING THEN
        PRC_ENFORCE_RULE('DATE_DIM', 'DELETE');
    END IF;
END;
/

-- ========================================================
-- 3. HOUR_DIM TRIGGER
-- ========================================================

CREATE OR REPLACE TRIGGER TRG_HOUR_DIM_RULE
BEFORE INSERT OR UPDATE OR DELETE
ON HOUR_DIM
BEGIN
    IF INSERTING THEN
        PRC_ENFORCE_RULE('HOUR_DIM', 'INSERT');
    ELSIF UPDATING THEN
        PRC_ENFORCE_RULE('HOUR_DIM', 'UPDATE');
    ELSIF DELETING THEN
        PRC_ENFORCE_RULE('HOUR_DIM', 'DELETE');
    END IF;
END;
/

-- ========================================================
-- 4. SEASON TRIGGER
-- ========================================================

CREATE OR REPLACE TRIGGER TRG_SEASON_RULE
BEFORE INSERT OR UPDATE OR DELETE
ON SEASON
BEGIN
    IF INSERTING THEN
        PRC_ENFORCE_RULE('SEASON', 'INSERT');
    ELSIF UPDATING THEN
        PRC_ENFORCE_RULE('SEASON', 'UPDATE');
    ELSIF DELETING THEN
        PRC_ENFORCE_RULE('SEASON', 'DELETE');
    END IF;
END;
/

-- ========================================================
-- 5. WEATHER_SITUATION TRIGGER
-- ========================================================

CREATE OR REPLACE TRIGGER TRG_WEATHER_SITUATION_RULE
BEFORE INSERT OR UPDATE OR DELETE
ON WEATHER_SITUATION
BEGIN
    IF INSERTING THEN
        PRC_ENFORCE_RULE('WEATHER_SITUATION', 'INSERT');
    ELSIF UPDATING THEN
        PRC_ENFORCE_RULE('WEATHER_SITUATION', 'UPDATE');
    ELSIF DELETING THEN
        PRC_ENFORCE_RULE('WEATHER_SITUATION', 'DELETE');
    END IF;
END;
/

-- ========================================================
-- 6. AUDIT_LOG PROTECTION TRIGGER
-- Prevents modification or deletion of audit records.
-- INSERT remains permitted so audit logging can work.
-- ========================================================

CREATE OR REPLACE TRIGGER TRG_AUDIT_LOG_APPEND_ONLY
BEFORE UPDATE OR DELETE
ON AUDIT_LOG
BEGIN
    RAISE_APPLICATION_ERROR(
        -20503,
        'AUDIT_LOG is append-only. UPDATE and DELETE are prohibited.'
    );
END;
/

-- ========================================================
-- 7. VERIFY TRIGGER COMPILATION
-- ========================================================

SELECT
    TRIGGER_NAME,
    TABLE_NAME,
    STATUS
FROM USER_TRIGGERS
WHERE TRIGGER_NAME IN (
    'TRG_DEMAND_ALERT_RULE',
    'TRG_DATE_DIM_RULE',
    'TRG_HOUR_DIM_RULE',
    'TRG_SEASON_RULE',
    'TRG_WEATHER_SITUATION_RULE',
    'TRG_AUDIT_LOG_APPEND_ONLY'
)
ORDER BY TRIGGER_NAME;

-- ========================================================
-- 8. CHECK FOR COMPILATION ERRORS
-- ========================================================

SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE TYPE = 'TRIGGER'
  AND NAME IN (
      'TRG_DEMAND_ALERT_RULE',
      'TRG_DATE_DIM_RULE',
      'TRG_HOUR_DIM_RULE',
      'TRG_SEASON_RULE',
      'TRG_WEATHER_SITUATION_RULE',
      'TRG_AUDIT_LOG_APPEND_ONLY'
  )
ORDER BY NAME, SEQUENCE;
