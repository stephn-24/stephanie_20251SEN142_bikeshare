
/*
Project: Bike-Sharing Demand Analysis and Operational Decision Support System
Student: Uwakowe Stephanie
Student ID: 20251SEN142
Group: I
Script: 10_validation.sql

Purpose:
Perform final validation of the Bike-Sharing database.

Validation areas:
1. Staging and normalized table row counts.
2. Data completeness and date ranges.
3. Foreign-key referential integrity.
4. Daily totals compared with hourly rental totals.
5. Constraint status and validation.
6. Index tablespace verification.
7. Required views verification.

This script is read-only and does not modify project data.
*/

SET PAGESIZE 100;
SET LINESIZE 200;

PROMPT
PROMPT ============================================
PROMPT 1. STAGING AND NORMALIZED TABLE ROW COUNTS
PROMPT ============================================

SELECT 'STG_HOURLY_RENTAL' AS table_name, COUNT(*) AS total_rows
FROM STG_HOURLY_RENTAL
UNION ALL
SELECT 'STG_DAILY_RENTAL', COUNT(*)
FROM STG_DAILY_RENTAL
UNION ALL
SELECT 'SEASON', COUNT(*) FROM SEASON
UNION ALL
SELECT 'DATE_DIM', COUNT(*) FROM DATE_DIM
UNION ALL
SELECT 'HOUR_DIM', COUNT(*) FROM HOUR_DIM
UNION ALL
SELECT 'WEATHER_SITUATION', COUNT(*) FROM WEATHER_SITUATION
UNION ALL
SELECT 'HOURLY_RENTAL', COUNT(*) FROM HOURLY_RENTAL
ORDER BY table_name;

PROMPT
PROMPT ============================================
PROMPT 2. EXPECTED ROW COUNT COMPARISON
PROMPT ============================================

SELECT
    'HOURLY DATA' AS dataset,
    (SELECT COUNT(*) FROM STG_HOURLY_RENTAL) AS staging_rows,
    (SELECT COUNT(*) FROM HOURLY_RENTAL) AS loaded_rows,
    (SELECT COUNT(*) FROM STG_HOURLY_RENTAL)
      - (SELECT COUNT(*) FROM HOURLY_RENTAL) AS difference
FROM DUAL
UNION ALL
SELECT
    'DAILY DATA',
    (SELECT COUNT(*) FROM STG_DAILY_RENTAL),
    (SELECT COUNT(*) FROM DATE_DIM),
    (SELECT COUNT(*) FROM STG_DAILY_RENTAL)
      - (SELECT COUNT(*) FROM DATE_DIM)
FROM DUAL;

PROMPT
PROMPT ============================================
PROMPT 3. DATE RANGE AND RECORD COMPLETENESS
PROMPT ============================================

SELECT
    MIN(DTEDAY) AS first_date,
    MAX(DTEDAY) AS last_date,
    COUNT(DISTINCT DTEDAY) AS distinct_dates,
    COUNT(*) AS hourly_records
FROM HOURLY_RENTAL;

SELECT
    MIN(DTEDAY) AS first_date,
    MAX(DTEDAY) AS last_date,
    COUNT(*) AS daily_records
FROM DATE_DIM;

PROMPT
PROMPT ============================================
PROMPT 4. FOREIGN KEY ORPHAN VALIDATION
PROMPT ============================================

SELECT
    'DATE_DIM -> SEASON' AS relationship,
    COUNT(*) AS orphan_records
FROM DATE_DIM d
WHERE NOT EXISTS (
    SELECT 1
    FROM SEASON s
    WHERE s.SEASON_ID = d.SEASON_ID
)
UNION ALL
SELECT
    'HOURLY_RENTAL -> DATE_DIM',
    COUNT(*)
FROM HOURLY_RENTAL h
WHERE NOT EXISTS (
    SELECT 1
    FROM DATE_DIM d
    WHERE d.DTEDAY = h.DTEDAY
)
UNION ALL
SELECT
    'HOURLY_RENTAL -> HOUR_DIM',
    COUNT(*)
FROM HOURLY_RENTAL h
WHERE NOT EXISTS (
    SELECT 1
    FROM HOUR_DIM hr
    WHERE hr.HR = h.HR
)
UNION ALL
SELECT
    'HOURLY_RENTAL -> WEATHER_SITUATION',
    COUNT(*)
FROM HOURLY_RENTAL h
WHERE NOT EXISTS (
    SELECT 1
    FROM WEATHER_SITUATION w
    WHERE w.WEATHER_ID = h.WEATHER_ID
);

PROMPT
PROMPT ============================================
PROMPT 5. DAILY TOTALS VS HOURLY TOTALS
PROMPT ============================================

WITH hourly_totals AS (
    SELECT
        DTEDAY,
        SUM(CASUAL + REGISTERED) AS hourly_total
    FROM HOURLY_RENTAL
    GROUP BY DTEDAY
),
daily_totals AS (
    SELECT
        TO_DATE(TRIM(DTEDAY), 'YYYY-MM-DD') AS DTEDAY,
        TO_NUMBER(TRIM(CNT)) AS daily_total
    FROM STG_DAILY_RENTAL
)
SELECT
    COUNT(*) AS mismatched_daily_totals
FROM daily_totals d
LEFT JOIN hourly_totals h
    ON h.DTEDAY = d.DTEDAY
WHERE h.DTEDAY IS NULL
   OR d.daily_total <> h.hourly_total;

PROMPT
PROMPT ============================================
PROMPT 6. CONSTRAINT STATUS
PROMPT ============================================

SELECT
    CONSTRAINT_TYPE,
    STATUS,
    VALIDATED,
    COUNT(*) AS total_constraints
FROM USER_CONSTRAINTS
WHERE CONSTRAINT_TYPE IN ('P', 'R', 'U', 'C')
GROUP BY CONSTRAINT_TYPE, STATUS, VALIDATED
ORDER BY CONSTRAINT_TYPE, STATUS;

PROMPT
PROMPT Constraints that are not ENABLED and VALIDATED:

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE,
    STATUS,
    VALIDATED
FROM USER_CONSTRAINTS
WHERE CONSTRAINT_TYPE IN ('P', 'R', 'U', 'C')
  AND (STATUS <> 'ENABLED' OR VALIDATED <> 'VALIDATED')
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

PROMPT
PROMPT ============================================
PROMPT 7. INDEX TABLESPACE VERIFICATION
PROMPT ============================================

SELECT
    INDEX_NAME,
    TABLE_NAME,
    UNIQUENESS,
    TABLESPACE_NAME
FROM USER_INDEXES
ORDER BY TABLE_NAME, INDEX_NAME;

PROMPT
PROMPT Indexes outside BIKESHARE_IDX:

SELECT
    INDEX_NAME,
    TABLE_NAME,
    TABLESPACE_NAME
FROM USER_INDEXES
WHERE TABLESPACE_NAME <> 'BIKESHARE_IDX'
   OR TABLESPACE_NAME IS NULL;

PROMPT
PROMPT ============================================
PROMPT 8. VIEW VERIFICATION
PROMPT ============================================

SELECT
    VIEW_NAME
FROM USER_VIEWS
WHERE VIEW_NAME IN (
    'VW_HOURLY_DEMAND',
    'VW_DAILY_DEMAND',
    'VW_SEASONAL_DEMAND',
    'VW_RENTAL_READ_ONLY'
)
ORDER BY VIEW_NAME;

PROMPT
PROMPT ============================================
PROMPT 9. FINAL DATABASE VALIDATION COMPLETED
PROMPT ============================================
