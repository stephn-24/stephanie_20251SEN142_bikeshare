# Data Dictionary
## Bike-Sharing Demand Analysis and Operational Decision Support System

**Student:** Uwakowe Stephanie  
**Student ID:** 20251SEN142  
**Group:** I  
**Course:** INSY 8311 – Database Development with PL/SQL

---

## 1. Database Overview

The database stores hourly bike-sharing rental information from the Capital Bikeshare system in Washington, D.C., covering 2011–2012.

The database uses five normalized tables:

1. `SEASON`
2. `DATE_DIM`
3. `HOUR_DIM`
4. `WEATHER_SITUATION`
5. `HOURLY_RENTAL`

The design separates descriptive reference information from hourly rental measurements. This reduces unnecessary data repetition, supports data consistency, and maintains referential integrity through primary and foreign keys.

## 2. Table Definitions and Data Dictionary

### 2.1 SEASON

**Purpose:** Stores the four season categories used by the original dataset.

| Column | Oracle Data Type | Key / Constraint | Meaning | Importance | Required | Unique |
|---|---|---|---|---|---|---|
| season_id | NUMBER | PK, CHECK, NOT NULL | Original season code | Identifies the season associated with each date. | Yes | Yes |
| season_name | VARCHAR2(10) | UNIQUE, NOT NULL | Season description | Provides a readable season name for reports and analysis. | Yes | Yes |

**Table justification:**

The `SEASON` table stores each season name once. Instead of repeating season descriptions for every date, the database stores a season identifier in `DATE_DIM` that references this table.

This improves consistency and makes season descriptions easier to maintain.

### 2.2 DATE_DIM

**Purpose:** Stores calendar information for each date represented in the dataset.

| Column | Oracle Data Type | Key / Constraint | Meaning | Importance | Required | Unique |
|---|---|---|---|---|---|---|
| dteday | DATE | PK, NOT NULL | Calendar date | Identifies each calendar date and connects hourly records to it. | Yes | Yes |
| season_id | NUMBER | FK, NOT NULL | Season code | Associates each date with a valid season. | Yes | No |
| yr | NUMBER | CHECK, NOT NULL | Year code | Supports comparisons between the two dataset years. | Yes | No |
| mnth | NUMBER | CHECK, NOT NULL | Month number | Supports monthly rental demand analysis. | Yes | No |
| weekday | NUMBER | CHECK, NOT NULL | Day-of-week code | Helps analyze differences in demand across weekdays. | Yes | No |
| holiday | NUMBER | CHECK, NOT NULL | Holiday indicator | Identifies whether a date is a holiday. | Yes | No |
| workingday | NUMBER | CHECK, NOT NULL | Working-day indicator | Helps compare demand on working and non-working days. | Yes | No |

**Table justification:**

The `DATE_DIM` table stores calendar attributes once for each date. These attributes depend on the date, not on an individual hourly rental record. Storing them separately avoids repeating the same calendar information in every hourly record.

The table also references `SEASON` through `season_id`, ensuring that each date is associated with a valid season.

### 2.3 HOUR_DIM

**Purpose:** Stores valid hours of the day.

| Column | Oracle Data Type | Key / Constraint | Meaning | Importance | Required | Unique |
|---|---|---|---|---|---|---|
| hr | NUMBER | PK, CHECK, NOT NULL | Hour of day (0–23) | Provides a valid hour reference for hourly rental records. | Yes | Yes |

**Table justification:**

The `HOUR_DIM` table provides a reference for valid hours of the day. Its CHECK constraint restricts hour values to the range 0–23.

This prevents invalid hour values from being inserted into hourly rental records.

### 2.4 WEATHER_SITUATION

**Purpose:** Stores the weather categories used in the original dataset.

| Column | Oracle Data Type | Key / Constraint | Meaning | Importance | Required | Unique |
|---|---|---|---|---|---|---|
| weather_id | NUMBER | PK, CHECK, NOT NULL | Weather category code | Identifies each weather category referenced by rental records. | Yes | Yes |
| description | VARCHAR2(100) | UNIQUE, NOT NULL | Weather description | Provides readable weather information for reporting and analysis. | Yes | Yes |

**Table justification:**

The `WEATHER_SITUATION` table stores weather descriptions separately instead of repeating descriptive text in every hourly rental record.

The `weather_id` column provides a unique identifier for each weather category.

### 2.5 HOURLY_RENTAL

**Purpose:** Stores hourly bike rental measurements and rental counts.

| Column | Oracle Data Type | Key / Constraint | Meaning | Importance | Required | Unique |
|---|---|---|---|---|---|---|
| instant | NUMBER | PK, NOT NULL | Original record identifier | Uniquely identifies every hourly rental record. | Yes | Yes |
| dteday | DATE | FK, UQ composite, NOT NULL | Observation date | Connects each rental record to its calendar information. | Yes | No |
| hr | NUMBER | FK, UQ composite, NOT NULL | Observation hour | Identifies the hour when the rental observation was recorded. | Yes | No |
| weather_id | NUMBER | FK, NOT NULL | Weather category | Connects each rental observation to its weather description. | Yes | No |
| temp | NUMBER | CHECK, NOT NULL | Normalized temperature | Supports analysis of rental demand in relation to temperature. | Yes | No |
| atemp | NUMBER | CHECK, NOT NULL | Normalized feeling temperature | Supports analysis using apparent temperature. | Yes | No |
| hum | NUMBER | CHECK, NOT NULL | Normalized humidity | Supports analysis of rental demand in relation to humidity. | Yes | No |
| windspeed | NUMBER | CHECK, NOT NULL | Normalized wind speed | Supports analysis of rental demand in relation to wind conditions. | Yes | No |
| casual | NUMBER | CHECK, NOT NULL | Casual rental count | Records rentals made by casual users. | Yes | No |
| registered | NUMBER | CHECK, NOT NULL | Registered rental count | Records rentals made by registered users. | Yes | No |

**Table justification:**

`HOURLY_RENTAL` is the central table of the database. It stores hourly rental measurements and counts.

It references `DATE_DIM`, `HOUR_DIM`, and `WEATHER_SITUATION` through foreign keys.

The combination of `dteday` and `hr` is unique, ensuring that the same date-and-hour combination cannot be inserted more than once.

The total rental count is derived as:

`casual + registered`

Therefore, the total count is not stored as a separate column because it can be calculated whenever required.

## 3. Normalization and Third Normal Form (3NF)

The database design follows the principles of normalization up to Third Normal Form.

### First Normal Form (1NF)

- Each column contains a single value.
- Each table has a primary key.
- There are no repeating groups or multivalued columns.

### Second Normal Form (2NF)

- Non-key attributes depend on the whole primary key.
- The `HOURLY_RENTAL` table uses a single-column primary key, `instant`, so partial dependency on a composite primary key does not occur.
- Calendar attributes are stored in `DATE_DIM` rather than being repeated for every hourly rental record.

### Third Normal Form (3NF)

- Non-key attributes describe the key of their respective tables.
- Season descriptions are stored in `SEASON`.
- Weather descriptions are stored in `WEATHER_SITUATION`.
- Hour information is stored in `HOUR_DIM`.
- Calendar attributes depend on the date (`dteday`) and are stored in `DATE_DIM`, rather than being repeated in every hourly rental record.

This organization reduces unnecessary repetition, separates reference information from rental measurements, and supports consistent data maintenance.

## 4. Database Constraints

The database uses named constraints to maintain data integrity. These constraints enforce primary keys, foreign keys, unique values, valid data ranges, and mandatory columns.

### 4.1 SEASON

- **Primary key:** `PK_SEASON`
- **Unique constraint:** `UQ_SEASON_NAME`
- **Check constraint:** `CK_SEASON_ID` — ensures season IDs are between 1 and 4.
- **NOT NULL constraints:**
  - `CK_SEASON_ID_NN`
  - `CK_SEASON_NAME_NN`

### 4.2 DATE_DIM

- **Primary key:** `PK_DATE_DIM`
- **Foreign key:** `FK_DATE_SEASON` — references `SEASON(SEASON_ID)`.
- **Check constraints:**
  - `CK_DATE_HOLIDAY`
  - `CK_DATE_MONTH`
  - `CK_DATE_WEEKDAY`
  - `CK_DATE_WORKINGDAY`
  - `CK_DATE_YR`
- **NOT NULL constraints:**
  - `CK_DATE_DTEDAY_NN`
  - `CK_DATE_HOLIDAY_NN`
  - `CK_DATE_MNTH_NN`
  - `CK_DATE_SEASON_NN`
  - `CK_DATE_WEEKDAY_NN`
  - `CK_DATE_WORKINGDAY_NN`
  - `CK_DATE_YR_NN`

### 4.3 HOUR_DIM

- **Primary key:** `PK_HOUR_DIM`
- **Check constraint:** `CK_HOUR_RANGE` — ensures hour values are between 0 and 23.
- **NOT NULL constraint:** `CK_HOUR_HR_NN`

### 4.4 WEATHER_SITUATION

- **Primary key:** `PK_WEATHER_SITUATION`
- **Unique constraint:** `UQ_WEATHER_DESCRIPTION`
- **Check constraint:** `CK_WEATHER_ID`
- **NOT NULL constraints:**
  - `CK_WEATHER_DESCRIPTION_NN`
  - `CK_WEATHER_ID_NN`

### 4.5 HOURLY_RENTAL

- **Primary key:** `PK_HOURLY_RENTAL`
- **Unique constraint:** `UQ_RENTAL_DATE_HOUR` — prevents duplicate date-and-hour combinations.
- **Foreign keys:**
  - `FK_RENTAL_DATE` — references `DATE_DIM(DTEDAY)` and uses `ON DELETE CASCADE`.
  - `FK_RENTAL_HOUR` — references `HOUR_DIM(HR)`.
  - `FK_RENTAL_WEATHER` — references `WEATHER_SITUATION(WEATHER_ID)`.
- **Check constraints:**
  - `CK_RENTAL_ATEMP`
  - `CK_RENTAL_CASUAL`
  - `CK_RENTAL_HUM`
  - `CK_RENTAL_REGISTERED`
  - `CK_RENTAL_TEMP`
  - `CK_RENTAL_WINDSPEED`
- **NOT NULL constraints:**
  - `CK_RENTAL_ATEMP_NN`
  - `CK_RENTAL_CASUAL_NN`
  - `CK_RENTAL_DTEDAY_NN`
  - `CK_RENTAL_HR_NN`
  - `CK_RENTAL_HUM_NN`
  - `CK_RENTAL_INSTANT_NN`
  - `CK_RENTAL_REGISTERED_NN`
  - `CK_RENTAL_TEMP_NN`
  - `CK_RENTAL_WEATHER_NN`
  - `CK_RENTAL_WINDSPEED_NN`

### 4.6 Constraint Validation

All constraints are **ENABLED** and **VALIDATED** in the Oracle database. Their status was verified using Oracle data dictionary views.

Constraint tests were performed to demonstrate that invalid INSERT and UPDATE operations are rejected. These tests confirmed that the database correctly enforces primary key, foreign key, unique, CHECK, and NOT NULL constraints.

## 5. Relationships

The database contains the following relationships:

- `SEASON` (1) to `DATE_DIM` (many).
- `DATE_DIM` (1) to `HOURLY_RENTAL` (many).
- `HOUR_DIM` (1) to `HOURLY_RENTAL` (many).
- `WEATHER_SITUATION` (1) to `HOURLY_RENTAL` (many).

Each hourly rental record references exactly one date, hour, and weather category.

The combination of `dteday` and `hr` is unique in `HOURLY_RENTAL`.

## 6. Relationship Cardinality and Optionality

| Parent table | Child table | Parent-side participation | Child-side participation |
|---|---|---|---|
| SEASON | DATE_DIM | One season may have zero or many dates (0..*) | Every date must reference exactly one season (1..1) |
| DATE_DIM | HOURLY_RENTAL | One date may have zero or many hourly records (0..*) | Every hourly record must reference exactly one date (1..1) |
| HOUR_DIM | HOURLY_RENTAL | One hour may have zero or many hourly records (0..*) | Every hourly record must reference exactly one hour (1..1) |
| WEATHER_SITUATION | HOURLY_RENTAL | One weather category may have zero or many hourly records (0..*) | Every hourly record must reference exactly one weather category (1..1) |

All foreign keys in `HOURLY_RENTAL` and `DATE_DIM` are mandatory.

## 7. Foreign Key Delete Decision Table

The following deletion rules are implemented in the database.

| Foreign key | Parent table | Child table | Delete rule | Reason |
|---|---|---|---|---|
| FK_DATE_SEASON | SEASON | DATE_DIM | NO ACTION | A season referenced by dates must not be deleted. |
| FK_RENTAL_DATE | DATE_DIM | HOURLY_RENTAL | ON DELETE CASCADE | Deleting a date automatically deletes its dependent hourly rental records. |
| FK_RENTAL_HOUR | HOUR_DIM | HOURLY_RENTAL | NO ACTION | An hour referenced by rental records must not be deleted. |
| FK_RENTAL_WEATHER | WEATHER_SITUATION | HOURLY_RENTAL | NO ACTION | A weather category referenced by rental records must not be deleted. |

### 7.1 Why ON DELETE SET NULL Is Not Used

The foreign key columns in this design are mandatory and have NOT NULL constraints.

Using `ON DELETE SET NULL` would attempt to set a child foreign key to NULL when its parent is deleted. This would conflict with the mandatory relationship.

Therefore, SET NULL is not appropriate for the current database design.

### 7.2 Foreign Key Deletion Test Results

The following referential action tests were performed:

- **CASCADE test:** Passed. Deleting a temporary test date automatically deleted its dependent hourly rental record.
- **NO ACTION test:** Passed. Deleting a season referenced by a date was rejected.
- **Rollback test:** Passed. The original database records were preserved after the tests were rolled back.

### 7.3 Oracle Key Updates

Oracle does not support `ON UPDATE CASCADE`.

Referenced primary keys should therefore remain stable. If a referenced key needs to change, the related records must be handled in a controlled transaction while maintaining referential integrity.

## 8. Candidate and Unique Keys

The database uses the following primary and unique keys:

- `instant` is the primary key of `HOURLY_RENTAL`.
- `(dteday, hr)` is a composite unique key in `HOURLY_RENTAL`.
- `dteday` is the primary key of `DATE_DIM`.
- `season_id` is the primary key of `SEASON`.
- `hr` is the primary key of `HOUR_DIM`.
- `weather_id` is the primary key of `WEATHER_SITUATION`.
- `season_name` is unique in `SEASON`.
- `description` is unique in `WEATHER_SITUATION`.

## 9. Source Field Mapping

| Original field | Target table | Target column |
|---|---|---|
| instant | HOURLY_RENTAL | instant |
| dteday | DATE_DIM, HOURLY_RENTAL | dteday |
| season | SEASON, DATE_DIM | season_id |
| yr | DATE_DIM | yr |
| mnth | DATE_DIM | mnth |
| hr | HOUR_DIM, HOURLY_RENTAL | hr |
| holiday | DATE_DIM | holiday |
| weekday | DATE_DIM | weekday |
| workingday | DATE_DIM | workingday |
| weathersit | WEATHER_SITUATION, HOURLY_RENTAL | weather_id |
| temp | HOURLY_RENTAL | temp |
| atemp | HOURLY_RENTAL | atemp |
| hum | HOURLY_RENTAL | hum |
| windspeed | HOURLY_RENTAL | windspeed |
| casual | HOURLY_RENTAL | casual |
| registered | HOURLY_RENTAL | registered |
| cnt | Derived value: casual + registered | Not stored as a separate column |

## 10. Source Dataset Notes

- Weather measurements are stored as scaled numeric values in the source dataset.
- The raw `cnt` field is not stored separately because it is derived as `casual + registered`. It can be calculated in queries and checked against the source data.
- `day.csv` is a daily aggregation and is used for validation, not added to hourly rental totals.
- The original season codes are mapped as follows:

| Season ID | Season name |
|---|---|
| 1 | Spring |
| 2 | Summer |
| 3 | Fall |
| 4 | Winter |

- The original weather categories are represented by four weather IDs, with their descriptions stored in `WEATHER_SITUATION`.
- The original dataset contains seasonal codes whose date ranges overlap at some calendar-month boundaries. The original season labels are retained rather than changing the source classifications.

## 11. Phase IV Data Conversion Checklist

| Source field(s) | Required conversion or treatment |
|---|---|
| dteday | Convert to an Oracle DATE value. |
| instant, season, yr, mnth, hr, holiday, weekday, workingday, weathersit | Convert to numeric values. |
| temp, atemp, hum, windspeed | Convert to numeric values while preserving decimal precision. |
| casual, registered, cnt | Convert to numeric rental counts. |
| cnt | Calculate as casual + registered and validate against the original source value. |

All staging columns were imported as text before validation and conversion into the normalized database tables.

## 12. Dataset and Loading Summary

The project uses two source datasets:

- `hour.csv`: contains hourly bike rental records.
- `day.csv`: contains daily aggregated rental records and is used for validation.

The imported staging tables and normalized tables contain the following records:

| Dataset / table | Expected records |
|---|---:|
| STG_HOURLY_RENTAL | 17,379 |
| STG_DAILY_RENTAL | 731 |
| SEASON | 4 |
| DATE_DIM | 731 |
| HOUR_DIM | 24 |
| WEATHER_SITUATION | 4 |
| HOURLY_RENTAL | 17,379 |

The daily dataset is not inserted into the hourly rental table. Instead, daily rental totals are compared with totals calculated by grouping the hourly rental records by date.

The source contains 76 dates with fewer than 24 hourly records. These records are retained because they are present in the original dataset and are not automatically considered invalid.

### 12.1 Data Cleaning Summary

The source data was imported into staging tables before conversion and loading into the normalized tables.

The following checks were performed:

| Cleaning or validation activity | Result |
|---|---:|
| Hourly staging records | 17,379 |
| Daily staging records | 731 |
| Missing values in hourly source | 0 |
| Duplicate records in hourly source | 0 |
| Duplicate records in daily source | 0 |
| Hourly records loaded into HOURLY_RENTAL | 17,379 |
| Dates loaded into DATE_DIM | 731 |

No missing values or duplicate records were identified in the source datasets. Therefore, no records needed to be removed because of missing values or duplication.

The source records were retained and converted into the appropriate Oracle data types before being inserted into the normalized tables.

## 13. Phase IV Validation

The following validation checks were performed to confirm the correctness and consistency of the database.

### 13.1 Row Count Validation

| Table | Verified records |
|---|---:|
| SEASON | 4 |
| DATE_DIM | 731 |
| HOUR_DIM | 24 |
| WEATHER_SITUATION | 4 |
| HOURLY_RENTAL | 17,379 |

The staging tables contained 17,379 hourly records and 731 daily records.

The normalized tables contained the expected number of records.

### 13.2 Referential Integrity Validation

| Relationship checked | Orphan records |
|---|---:|
| DATE_DIM → SEASON | 0 |
| HOURLY_RENTAL → DATE_DIM | 0 |
| HOURLY_RENTAL → HOUR_DIM | 0 |
| HOURLY_RENTAL → WEATHER_SITUATION | 0 |

No orphan foreign key records were found.

### 13.3 Daily and Hourly Total Validation

Daily rental totals were compared with the totals calculated by grouping hourly rental records by date.

**Result:** 0 daily total mismatches were identified.

### 13.4 Constraint Validation

All database constraints were verified as:

- Status: `ENABLED`
- Validation status: `VALIDATED`

Constraint tests confirmed that invalid INSERT and UPDATE operations were rejected.

### 13.5 Other Validation Activities

The following activities were also performed:

1. Date ranges and hourly record completeness were checked.
2. Foreign key relationships were checked for orphan records.
3. Primary key, foreign key, unique, CHECK, and NOT NULL constraints were tested.
4. Referential action tests verified the implemented foreign key deletion behavior.
5. Indexes were checked to confirm that they were stored in the `BIKESHARE_IDX` tablespace.
6. Database views were checked to confirm their availability and definitions.
7. Reporting queries using JOIN, GROUP BY, and subqueries were prepared to examine the loaded data.

The database validation results are recorded in the Phase IV SQL test scripts and supporting screenshots.

## 14. Indexing Strategy

Indexes are used to improve the performance of queries involving foreign keys and frequently searched columns.

The database includes the following indexes:

- `IDX_DATE_SEASON` on `DATE_DIM(SEASON_ID)`.
- `IDX_RENTAL_HOUR` on `HOURLY_RENTAL(HR)`.
- `IDX_RENTAL_WEATHER` on `HOURLY_RENTAL(WEATHER_ID)`.
- A unique composite index created by `UQ_RENTAL_DATE_HOUR` on `HOURLY_RENTAL(DTEDAY, HR)`.
- Primary key and unique constraint indexes.

All indexes were verified as being stored in the `BIKESHARE_IDX` tablespace.

### 14.1 Execution Plan Comparison

An execution plan comparison was performed using the following query:

```sql
SELECT *
FROM HOURLY_RENTAL
WHERE HR = 8;
```

The query was examined without forcing index usage and then with an index hint requesting `IDX_RENTAL_HOUR`.

The following results were obtained:

| Execution plan | Access method | Estimated cost |
|---|---|---:|
| Without forced index usage | TABLE ACCESS FULL | 32 |
| With index hint | INDEX RANGE SCAN followed by TABLE ACCESS BY INDEX ROWID | 114 |

Without the index hint, Oracle selected a full table scan because it estimated that this was more efficient for retrieving the matching records.

When index usage was requested, Oracle used `IDX_RENTAL_HOUR` to locate matching records. However, retrieving the corresponding table rows increased the estimated total cost.

This comparison demonstrates that creating an index does not guarantee that every query will execute more efficiently using that index. Oracle's optimizer selects an execution plan based on its cost estimates and the expected number of rows returned.

## 15. Database Views

The database provides the following views:

| View | Purpose |
|---|---|
| VW_HOURLY_DEMAND | Provides hourly rental information through a reporting join. |
| VW_DAILY_DEMAND | Summarizes rental demand by date using GROUP BY. |
| VW_SEASONAL_DEMAND | Summarizes rental demand by season. |
| VW_RENTAL_READ_ONLY | Provides a protected read-only view of selected rental columns. |

The `VW_RENTAL_READ_ONLY` view uses the `WITH READ ONLY` option to prevent INSERT, UPDATE, and DELETE operations through the view.

The read-only protection was tested by attempting an UPDATE through the view. Oracle rejected the operation with `ORA-42399`, confirming that the view is read-only.

The views support reporting and analysis without requiring users to repeatedly write the underlying queries.
