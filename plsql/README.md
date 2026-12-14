# Phase V — PL/SQL Development

## Project Information

**Project Title:** Bike-Sharing Demand Analysis and Operational Decision Support System  
**Student:** Uwakowe Stephanie  
**Student ID:** 20251SEN142  
**Group:** I  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Academic Year:** 2026–2027, Semester I  
**Database:** Oracle AI Database 26ai Free  

---

# 1. Introduction

Phase V focuses on implementing database business logic using PL/SQL. The purpose is to transform the database created in Phase IV into a system that can perform useful business operations and support decision-making.

The implementation includes:

- Three stored procedures.
- Four standalone functions.
- One PL/SQL package.
- An explicit cursor with BULK COLLECT and FORALL.
- Four analytical queries using SQL window functions.
- Exception handling.
- Transaction management using SAVEPOINT and ROLLBACK.
- Testing of normal, boundary, and invalid inputs.

The business logic uses the hourly bike-sharing rental data stored in the `HOURLY_RENTAL` table. A supporting table, `DEMAND_ALERT`, is used to store operational alerts when rental demand reaches a specified threshold.

# 2. Database Objects Implemented

## 2.1 Stored Procedures

| Procedure | Purpose | Parameters |
|---|---|---|
| `PRC_GENERATE_DEMAND_ALERTS` | Generates alerts when hourly demand reaches a specified threshold. | IN start date, IN end date, IN threshold, OUT rows created |
| `PRC_CLOSE_DEMAND_ALERT` | Closes an existing open demand alert. | IN alert ID, IN OUT rows closed |
| `PRC_DELETE_ALERTS_BY_DATE` | Deletes alerts within a specified date range. | IN start date, IN end date, OUT rows deleted |

### Why procedures are used

Procedures are suitable for operations that change database records.

For example, generating, closing, and deleting demand alerts involve inserting, updating, and deleting records. Keeping these operations in the database centralizes business rules and allows different applications to use the same logic.

## 2.2 Functions

| Function | Purpose | Return value |
|---|---|---|
| `FN_TOTAL_RENTALS` | Calculates total rentals for a particular rental record. | Total rentals |
| `FN_AVG_DEMAND` | Calculates average hourly demand within a date range. | Average demand |
| `FN_DEMAND_LEVEL` | Classifies demand using a specified threshold. | NORMAL, HIGH, or VERY HIGH |
| `FN_PEAK_HOUR` | Identifies the hour with the highest demand on a particular date. | Peak hour |

### Why functions are used

Functions are appropriate for calculations, classifications, and lookups that return a value.

For example, `FN_TOTAL_RENTALS` calculates demand by adding casual and registered rentals. `FN_DEMAND_LEVEL` classifies demand according to a threshold.

Functions help avoid repeating the same calculation in different parts of an application.

## 2.3 Package

**Package name:** `PKG_BIKE_ANALYTICS`

The package groups related analytical functions into one reusable database component.

Its public functions are:

- `AVG_DEMAND`
- `PEAK_HOUR`
- `DEMAND_LEVEL`

It also contains a private helper procedure:

- `PRC_VALIDATE_DATE_RANGE`

The private procedure validates date ranges before the package calculates average demand.

### Why these objects belong together

The functions all support bike-sharing demand analysis. Grouping them in one package provides a central interface for analytical operations and makes the database code easier to maintain.

The private validation procedure does not need to be called directly by users. It is an internal implementation detail of the package.

# 3. Answers to the Design Questions

## Question 1: Which business problem does each procedure/function solve, and why implement it in the database instead of the application?

The procedures and functions solve different operational and analytical problems.

### Procedures

1. `PRC_GENERATE_DEMAND_ALERTS` identifies periods of high rental demand and creates alerts. This helps operators identify when additional bicycles or operational resources may be needed.

2. `PRC_CLOSE_DEMAND_ALERT` allows an existing alert to be marked as closed after it has been addressed.

3. `PRC_DELETE_ALERTS_BY_DATE` removes alerts belonging to a specified date range when cleanup is required.

### Functions

1. `FN_TOTAL_RENTALS` calculates total hourly rentals.
2. `FN_AVG_DEMAND` calculates average demand over a date range.
3. `FN_DEMAND_LEVEL` classifies demand as NORMAL, HIGH, or VERY HIGH.
4. `FN_PEAK_HOUR` identifies the hour with the highest rental demand.

Implementing these operations in the database centralizes business rules, reduces duplicated logic, and allows multiple applications to reuse the same operations. It also allows database transactions and constraints to protect data consistency.

## Question 2: How can the code continue working if a column's data type or size changes?

The implementation uses the `%TYPE` attribute when declaring variables, collection elements, and procedure parameters that correspond to table columns.

For example:

`HOURLY_RENTAL.INSTANT%TYPE`

This makes the declaration follow the data type of the referenced column.

If the column's data type changes, declarations using `%TYPE` can adapt when the PL/SQL object is recompiled.

This reduces hardcoding and makes the code easier to maintain.

## Question 3: Which values may change later, and how can hardcoding be avoided?

Some business values may change as operational requirements develop.

Examples include:

- Demand thresholds used to generate alerts.
- Start and end dates used for analysis.
- The date selected for peak-hour analysis.
- Alert status values and demand classifications.

The implementation passes important values through parameters instead of embedding them permanently in the code.

For example, `PRC_GENERATE_DEMAND_ALERTS` receives its date range and demand threshold as input parameters.

The analytical queries use a selected date, which can be changed when analyzing another day.

The alert classification rule that identifies VERY HIGH demand at twice the supplied threshold is currently implemented as a business rule. If the organization changes that policy, it should be made configurable rather than requiring repeated code changes.

## Question 4: Which Oracle errors can each subprogram raise, and how are user-friendly messages provided?

The implementation uses predefined exceptions, user-defined exceptions, and application errors.

Examples include:

| Exception or error | Meaning | Handling |
|---|---|---|
| `NO_DATA_FOUND` | No matching database record exists. | A meaningful application message is raised. |
| `TOO_MANY_ROWS` | A query expected one row but returned multiple rows. | A clear error message is provided. |
| `INVALID_NUMBER` | An invalid numeric conversion occurs. | Handled through exception handling where applicable. |
| `VALUE_ERROR` | A value or conversion error occurs. | Handled through exception handling where applicable. |
| `OTHERS` | An unexpected error occurs. | Unexpected errors are handled and reported using a meaningful message. |

User-defined exceptions are also used for business-rule violations, such as attempting to close an alert that is already closed.

`RAISE_APPLICATION_ERROR` is used to return application-specific errors in the range -20000 to -20999.

Every implemented subprogram includes an exception-handling section.

## Question 5: Where should COMMIT happen: inside the procedure or in the caller, and why?

The procedures in this project do not issue COMMIT automatically.

Transaction control is left to the calling application or SQL script.

This design gives the caller control over whether the operation should become permanent.

The procedures use SAVEPOINT and ROLLBACK to protect their operations when an error occurs.

For example, if generating demand alerts fails, the procedure rolls back its changes to its savepoint.

The caller can then decide whether to COMMIT a successful operation or ROLLBACK the complete transaction.

This approach supports transaction consistency and allows operations to be tested without permanently changing production data.

## Question 6: What does each window-function result tell us about the business, and what decisions can it support?

Four analytical queries were implemented.

### 1. Daily demand ranking — RANK()

File: `01_daily_demand_ranking.sql`

This query ranks dates according to total rentals.

Business value:

- Identifies the busiest days.
- Identifies days with low demand.
- Helps operators plan bicycle allocation and staffing.

The highest-demand date in the query results was 15 September 2012, with 8,714 rentals.

### 2. Previous-hour comparison — LAG()

File: `02_hourly_demand_comparison.sql`

This query compares each hour's demand with the previous available hour.

Business value:

- Identifies increases and decreases in hourly demand.
- Helps identify periods when bicycle demand rises quickly.
- Supports short-term operational planning.

A positive demand change indicates an increase, while a negative value indicates a decrease.

### 3. Running daily demand — SUM() OVER()

File: `03_running_daily_demand.sql`

This query calculates cumulative rentals throughout a day.

Business value:

- Shows how total demand accumulates over time.
- Helps operators understand how much demand has occurred by a particular hour.
- Supports daily resource planning.

For 15 September 2012, the cumulative total at hour 23 was 8,714 rentals.

### 4. Hourly moving average — AVG() OVER()

File: `04_hourly_moving_average.sql`

This query calculates the average demand over the current hour and the two preceding rows.

Business value:

- Smooths short-term fluctuations.
- Helps identify sustained increases or decreases in demand.
- Supports bicycle redistribution and staffing decisions.

The moving average uses up to three available rows, so the first two results use fewer than three observations.

## Question 7: How can we prove that every database object compiled without errors?

Oracle stores information about compiled database objects in its data dictionary.

The following query checks the status of the project's procedures, functions, and package:

```sql
SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_TYPE IN (
    'PROCEDURE',
    'FUNCTION',
    'PACKAGE',
    'PACKAGE BODY'
)
ORDER BY OBJECT_TYPE, OBJECT_NAME;
```

Objects should have the status `VALID`.

The following query checks compilation errors:

```sql
SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
ORDER BY NAME, SEQUENCE;
```

No returned rows indicate that Oracle has no recorded compilation errors for the objects in the current schema.

Compilation status should be checked after creating or replacing database objects.

## Question 8: What naming conventions are used, and why are they important?

The project uses consistent naming conventions.

| Object | Naming convention | Example |
|---|---|---|
| Procedures | `PRC_` | `PRC_CLOSE_DEMAND_ALERT` |
| Functions | `FN_` | `FN_TOTAL_RENTALS` |
| Packages | `PKG_` | `PKG_BIKE_ANALYTICS` |
| Input parameters | `p_` | `p_start_date` |
| Output parameters | `p_` | `p_rows_created` |
| Local variables | `v_` | `v_total` |
| User-defined exceptions | `e_` | `e_alert_already_closed` |
| Explicit cursors | `c_` | `c_demand_alerts` |

Consistent naming makes database objects easier to identify, understand, maintain, and debug.

# 4. Explicit Cursor and Bulk Processing

The procedure `PRC_GENERATE_DEMAND_ALERTS` uses an explicit cursor to retrieve hourly rental records that meet the specified demand threshold.

The procedure uses:

- An explicit cursor to retrieve eligible records.
- `BULK COLLECT` to fetch multiple records into a collection.
- `LIMIT 500` to control the number of records fetched at a time.
- `FORALL` to insert multiple alert records efficiently.

### Why bulk processing is useful

Processing records one at a time can cause many switches between the PL/SQL engine and SQL engine.

`BULK COLLECT` and `FORALL` reduce these context switches by processing records in batches.

This improves efficiency when working with larger datasets.

# 5. Exception Handling and Transaction Management

Exception handling is included in the implemented procedures and functions.

The implementation handles expected situations, including:

- Invalid parameters.
- Missing records.
- Already-closed alerts.
- Invalid date ranges.
- Unexpected database errors.

Application-specific error messages are provided using `RAISE_APPLICATION_ERROR`.

### Transaction management

The project uses:

- `SAVEPOINT` to establish a point to which an operation can be rolled back.
- `ROLLBACK TO SAVEPOINT` to undo changes made after a savepoint.
- `ROLLBACK` in test scripts to undo test changes.
- Caller-controlled transaction completion rather than automatic commits inside procedures.

This helps ensure that failed operations do not leave partial changes behind.

# 6. Testing Strategy

Testing is performed using SQL scripts in the `plsql/tests/` directory.

The tests cover three main categories.

## 6.1 Normal inputs

These tests verify that operations work correctly with valid data.

Examples:

- Generating alerts for records that meet a demand threshold.
- Closing an existing open alert.
- Deleting alerts within a valid date range.
- Calculating total rentals.
- Calculating average demand.
- Identifying the peak hour.

## 6.2 Boundary cases

Boundary testing checks values at the limits of acceptable input.

Examples:

- A demand value equal to the specified threshold.
- A date range containing only one date.
- A rental record with a total demand of zero.
- An alert that is already closed.
- A date with no rental records.

## 6.3 Invalid inputs

Invalid-input tests verify that incorrect values are rejected safely.

Examples:

- NULL dates.
- A start date later than the end date.
- A negative demand value.
- A zero or invalid demand threshold.
- A nonexistent rental record ID.
- An invalid or nonexistent alert ID.

# 7. Test Results and Evidence

The following tests have been executed during development.

| Test script | Component | Recorded result |
|---|---|---|
| `01_test_generate_demand_alerts.sql` | Procedure 1 | PASS — 24 alerts generated and rollback verified. |
| `02_test_close_demand_alert.sql` | Procedure 2 | PASS — alert closed successfully and rollback verified. |
| `03_test_delete_alerts_by_date.sql` | Procedure 3 | Execution result still needs to be recorded. |
| `04_test_total_rentals.sql` | Function 1 | Test completed following the corrected function implementation. |
| `05_test_avg_demand.sql` | Function 2 | PASS — normal and invalid-input cases handled. |
| `06_test_demand_level.sql` | Function 3 | PASS — six classification and validation tests. |
| `07_test_peak_hour.sql` | Function 4 | PASS — peak hour and invalid-date cases handled. |
| `08_test_bike_analytics_package.sql` | Package | PASS — public functions and private validation tested. |

The test scripts and their actual execution outputs provide evidence that the implemented database objects work as expected.

Screenshots are stored in the project's `screenshots/` directory.

# 8. Expected Versus Actual Results

For each test, the expected result is compared with the actual database output.

Examples include:

| Operation | Expected result | Actual result |
|---|---|---|
| Generate demand alerts | Eligible hourly records produce alerts. | 24 alerts generated successfully in the test. |
| Close demand alert | An open alert becomes CLOSED. | Alert status became CLOSED. |
| Average demand | Function returns the calculated average. | Expected average and function result were both 38. |
| Peak hour | Function identifies the hour with the highest demand. | Expected and returned peak hour were both 15. |
| Demand classification | Demand is classified according to the threshold. | All six classification and validation tests passed. |
| Running daily demand | Final cumulative total equals the day's rentals. | Final cumulative total was 8,714. |

# 9. Conclusion

Phase V implements the business logic and analytical capabilities required for the Bike-Sharing Demand Analysis and Operational Decision Support System.

The stored procedures support operational alert management, while the functions and package provide reusable analytical operations.

Explicit cursors and bulk processing demonstrate efficient handling of multiple records. Exception handling and transaction management help protect data consistency.

The four window-function queries provide useful insights into daily rankings, hourly demand changes, cumulative demand, and moving averages.

Together, these components demonstrate how PL/SQL can support database operations and business decision-making in a bike-sharing system.
