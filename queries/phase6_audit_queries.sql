```sql
/*
===============================================================================
PROJECT   : Bike-Sharing Demand Analysis and Operational Decision Support System
COURSE    : INSY 8311 - Database Development with PL/SQL
STUDENT   : Uwakowe Stephanie
STUDENT ID: 20251SEN142
GROUP     : I
PHASE     : VI - Advanced Programming and Auditing
FILE      : phase6_audit_queries.sql

PURPOSE:
Provides queries for reviewing audit records, denied and allowed operations,
user activity, and upcoming public holidays.
===============================================================================
*/

-- 1. Display all audit records
SELECT
    LOG_ID,
    DB_USER,
    ACTION_TIME,
    TABLE_NAME,
    OPERATION,
    RESULT,
    REASON,
    ROWS_AFFECTED,
    EFFECTIVE_DATE,
    TEST_MODE,
    MESSAGE
FROM AUDIT_LOG
ORDER BY ACTION_TIME DESC, LOG_ID DESC;


-- 2. Display denied operations
SELECT
    LOG_ID,
    DB_USER,
    ACTION_TIME,
    TABLE_NAME,
    OPERATION,
    REASON,
    EFFECTIVE_DATE,
    MESSAGE
FROM AUDIT_LOG
WHERE RESULT = 'DENIED'
ORDER BY ACTION_TIME DESC;


-- 3. Display allowed operations
SELECT
    LOG_ID,
    DB_USER,
    ACTION_TIME,
    TABLE_NAME,
    OPERATION,
    ROWS_AFFECTED,
    EFFECTIVE_DATE,
    MESSAGE
FROM AUDIT_LOG
WHERE RESULT = 'ALLOWED'
ORDER BY ACTION_TIME DESC;


-- 4. Summarize operations by table, operation, and result
SELECT
    TABLE_NAME,
    OPERATION,
    RESULT,
    COUNT(*) AS TOTAL_ATTEMPTS
FROM AUDIT_LOG
GROUP BY TABLE_NAME, OPERATION, RESULT
ORDER BY TABLE_NAME, OPERATION, RESULT;


-- 5. Summarize activity by database user
SELECT
    DB_USER,
    RESULT,
    COUNT(*) AS TOTAL_ATTEMPTS
FROM AUDIT_LOG
GROUP BY DB_USER, RESULT
ORDER BY DB_USER, RESULT;


-- 6. Display upcoming calendar month's public holidays
SELECT
    HOLIDAY_DATE,
    HOLIDAY_NAME
FROM VW_UPCOMING_HOLIDAYS
ORDER BY HOLIDAY_DATE;


-- 7. Verify records from the functional tests
SELECT
    LOG_ID,
    TABLE_NAME,
    OPERATION,
    RESULT,
    REASON,
    EFFECTIVE_DATE,
    TEST_MODE
FROM AUDIT_LOG
WHERE TEST_MODE = 'Y'
ORDER BY LOG_ID;


-- 8. Display audit totals
SELECT
    COUNT(*) AS TOTAL_AUDIT_RECORDS,
    SUM(CASE WHEN RESULT = 'ALLOWED' THEN 1 ELSE 0 END)
        AS ALLOWED_ATTEMPTS,
    SUM(CASE WHEN RESULT = 'DENIED' THEN 1 ELSE 0 END)
        AS DENIED_ATTEMPTS
FROM AUDIT_LOG;
```
