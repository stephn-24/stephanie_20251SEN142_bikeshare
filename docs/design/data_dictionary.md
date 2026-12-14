# Data Dictionary
## Bike-Sharing Demand Analysis and Operational Decision Support System

**Student:** Uwakowe Stephanie  
**Student ID:** 20251SEN142  
**Group:** I  
**Course:** INSY 8311 – Database Development with PL/SQL

---

## 1. Database Overview

The database stores hourly bike-sharing rental information from the Capital Bikeshare system in Washington, D.C., covering the years 2011–2012.

The database uses five normalized tables:

1. `SEASON`
2. `DATE_DIM`
3. `HOUR_DIM`
4. `WEATHER_SITUATION`
5. `HOURLY_RENTAL`

The design separates descriptive reference information from hourly rental measurements. This reduces unnecessary data repetition, supports data consistency, and maintains referential integrity through primary and foreign keys.

---

## 2. Table Definitions and Data Dictionary

### 2.1 SEASON

**Purpose:** Stores the four season categories used by the original dataset.

| Column | Oracle Data Type | Key / Constraint | Meaning | Required | Unique |
|---|---|---|---|---|---|
| season_id | NUMBER | PK, CHECK, NOT NULL | Original season code | Yes | Yes |
| season_name | VARCHAR2(10) | UNIQUE, NOT NULL | Season description | Yes | Yes |

**Table justification:**

The `SEASON` table stores each season name once. Instead of repeating season descriptions for every date, the database stores a season identifier in `DATE_DIM` that references this table.

This improves consistency and makes season descriptions easier to maintain.

### 2.2 DATE_DIM

**Purpose:** Stores calendar information for each date represented in the dataset.

| Column | Oracle Data Type | Key / Constraint | Meaning | Required | Unique |
|---|---|---|---|---|---|
| dteday | DATE | PK, NOT NULL | Calendar date | Yes | Yes |
| season_id | NUMBER | FK, NOT NULL | Season code | Yes | No |
| yr | NUMBER | CHECK, NOT NULL | Year code | Yes | No |
| mnth | NUMBER | CHECK, NOT NULL | Month number | Yes | No |
| weekday | NUMBER | CHECK, NOT NULL | Day-of-week code | Yes | No |
| holiday | NUMBER | CHECK, NOT NULL | Holiday indicator | Yes | No |
| workingday | NUMBER | CHECK, NOT NULL | Working-day indicator | Yes | No |

**Table justification:**

The `DATE_DIM` table stores calendar attributes once for each date. These attributes do not need to be repeated in every hourly rental record.

The table also references `SEASON` through `season_id`, ensuring that each date is associated with a valid season.

### 2.3 HOUR_DIM

**Purpose:** Stores valid hours of the day.

| Column | Oracle Data Type | Key / Constraint | Meaning | Required | Unique |
|---|---|---|---|---|---|
| hr | NUMBER | PK, CHECK, NOT NULL | Hour of day (0–23) | Yes | Yes |

**Table justification:**

The `HOUR_DIM` table provides a reference for valid hours of the day. Its CHECK constraint restricts hour values to the range 0–23.

This prevents invalid hour values from being inserted into hourly rental records.

### 2.4 WEATHER_SITUATION

**Purpose:** Stores the weather categories used in the original dataset.

| Column | Oracle Data Type | Key / Constraint | Meaning | Required | Unique |
|---|---|---|---|---|---|
| weather_id | NUMBER | PK, CHECK, NOT NULL | Weather category code | Yes | Yes |
| description | VARCHAR2(100) | UNIQUE, NOT NULL | Weather description | Yes | Yes |

**Table justification:**

The `WEATHER_SITUATION` table stores weather descriptions separately instead of repeating descriptive text in every hourly rental record.

The `weather_id` column provides a unique identifier for each weather category.

### 2.5 HOURLY_RENTAL

**Purpose:** Stores hourly bike rental measurements and rental counts.

| Column | Oracle Data Type | Key / Constraint | Meaning | Required | Unique |
|---|---|---|---|---|---|
| instant | NUMBER | PK, NOT NULL | Original record identifier | Yes | Yes |
| dteday | DATE | FK, UQ composite, NOT NULL | Observation date | Yes | No |
| hr | NUMBER | FK, UQ composite, NOT NULL | Observation hour | Yes | No |
| weather_id | NUMBER | FK, NOT NULL | Weather category | Yes | No |
| temp | NUMBER | CHECK, NOT NULL | Normalized temperature | Yes | No |
| atemp | NUMBER | CHECK, NOT NULL | Normalized feeling temperature | Yes | No |
| hum | NUMBER | CHECK, NOT NULL | Normalized humidity | Yes | No |
| windspeed | NUMBER | CHECK, NOT NULL | Normalized wind speed | Yes | No |
| casual | NUMBER | CHECK, NOT NULL | Casual rental count | Yes | No |
| registered | NUMBER | CHECK, NOT NULL | Registered rental count | Yes | No |

**Table justification:**

`HOURLY_RENTAL` is the central table of the database. It stores hourly rental measurements and counts.

It references `DATE_DIM`, `HOUR_DIM`, and `WEATHER_SITUATION` through foreign keys.

The combination of `dteday` and `hr` is unique, ensuring that the same date-and-hour combination cannot be inserted more than once.

The total rental count is derived as:

`casual + registered`

Therefore, the total count is not stored as a separate column because it can be calculated whenever required.

---

## 3. Normalization and Third Normal Form (3NF)

The database design follows the principles of normalization up to Third Normal Form.

### First Normal Form (1NF)

- Each column contains a single value.
- Each table has a primary key.
- There are no repeating groups or multivalued columns.

### Second Normal Form (2NF)

- Non-key attributes depend on the whole key.
- Calendar information is stored in `DATE_DIM`, rather than being repeated for every hourly rental record.
- The hourly rental table uses a single-column primary key, `instant`.

### Third Normal Form (3NF)

- Non-key attributes describe the key of their respective tables.
- Season descriptions are stored in `SEASON`.
- Weather descriptions are stored in `WEATHER_SITUATION`.
- Hour information is stored in `HOUR_DIM`.
- Calendar attributes are stored against the date in `DATE_DIM`.

This organization reduces unnecessary repetition and supports consistent data maintenance.

---

## 4. Primary, Foreign, Unique and Check Constraints

The database uses named constraints to maintain data integrity.

| Table | Constraint | Purpose |
|---|---|---|
| SEASON | PK_SEASON | Uniquely identifies each season. |
| SEASON | UQ_SEASON_NAME | Prevents duplicate season names. |
| SEASON | CK_SEASON_ID | Restricts season IDs to valid values. |
| SEASON | CK_SEASON_ID_NN | Prevents NULL season IDs. |
| SEASON | CK_SEASON_NAME_NN | Prevents NULL season names. |
| DATE_DIM | PK_DATE_DIM | Uniquely identifies each date. |
| DATE_DIM | FK_DATE_SEASON | Ensures each date references an existing season. |
| DATE_DIM | CK_DATE_HOLIDAY | Validates holiday values. |
| DATE_DIM | CK_DATE_MONTH | Validates month values. |
| DATE_DIM | CK_DATE_WEEKDAY | Validates weekday values. |
| DATE_DIM | CK_DATE_WORKINGDAY | Validates working-day values. |
| DATE_DIM | CK_DATE_YR | Validates year values. |
| DATE_DIM | CK_DATE_*_NN | Ensures mandatory date columns are not NULL. |
| HOUR_DIM | PK_HOUR_DIM | Uniquely identifies each hour. |
| HOUR_DIM | CK_HOUR_RANGE | Restricts hours to 0–23. |
| HOUR_DIM | CK_HOUR_HR_NN | Prevents NULL hour values. |
| WEATHER_SITUATION | PK_WEATHER_SITUATION | Uniquely identifies each weather category. |
| WEATHER_SITUATION | UQ_WEATHER_DESCRIPTION | Prevents duplicate weather descriptions. |
| WEATHER_SITUATION | CK_WEATHER_ID | Restricts weather IDs to valid values. |
| WEATHER_SITUATION | CK_WEATHER_*_NN | Prevents NULL mandatory values. |
| HOURLY_RENTAL | PK_HOURLY_RENTAL | Uniquely identifies each hourly rental record. |
| HOURLY_RENTAL | FK_RENTAL_DATE | References an existing date. |
| HOURLY_RENTAL | FK_RENTAL_HOUR | References an existing hour. |
| HOURLY_RENTAL | FK_RENTAL_WEATHER | References an existing weather category. |
| HOURLY_RENTAL | UQ_RENTAL_DATE_HOUR | Prevents duplicate date-and-hour combinations. |
| HOURLY_RENTAL | CK_RENTAL_* | Validates measurements and rental counts. |
| HOURLY_RENTAL | CK_RENTAL_*_NN | Prevents NULL mandatory values. |

All constraints are intended to remain enabled and validated. The database validation script checks their actual status.

---

## 5. Relationships

The database contains the following relationships:

- `SEASON` (1) to `DATE_DIM` (many).
- `DATE_DIM` (1) to `HOURLY_RENTAL` (many).
- `HOUR_DIM` (1) to `HOURLY_RENTAL` (many).
- `WEATHER_SITUATION` (1) to `HOURLY_RENTAL` (many).

Each hourly rental record references exactly one date, hour, and weather category.

The combination of `dteday` and `hr` is unique in `HOURLY_RENTAL`.

---

## 6. Relationship Cardinality and Optionality

| Parent table | Child table | Parent-side participation | Child-side participation |
|---|---|---|---|
| SEASON | DATE_DIM | One season may have zero or many dates (0..*) | Every date must reference exactly one season (1..1) |
| DATE_DIM | HOURLY_RENTAL | One date may have zero or many hourly records (0..*) | Every hourly record must reference exactly one date (1..1) |
| HOUR_DIM | HOURLY_RENTAL | One hour may have zero or many hourly records (0..*) | Every hourly record must reference exactly one hour (1..1) |
| WEATHER_SITUATION | HOURLY_RENTAL | One weather category may have zero or many hourly records (0..*) | Every hourly record must reference exactly one weather category (1..1) |

All foreign keys in `HOURLY_RENTAL` and `DATE_DIM` are mandatory.

---

## 7. Foreign Key Delete Decision Table

The following deletion rules are implemented in the database.

| Foreign key | Parent table | Child table | Delete rule | Reason |
|---|---|---|---|---|
| FK_DATE_SEASON | SEASON | DATE_DIM | NO ACTION | A season referenced by dates must not be deleted. |
| FK_RENTAL_DATE | DATE_DIM | HOURLY_RENTAL | ON DELETE CASCADE | Deleting a date automatically deletes its dependent hourly rental records. |
| FK_RENTAL_HOUR | HOUR_DIM | HOURLY_RENTAL | NO ACTION | An hour referenced by rental records must not be deleted. |
| FK_RENTAL_WEATHER | WEATHER_SITUATION | HOURLY_RENTAL | NO ACTION | A weather category referenced by rental records must not be deleted. |

### Why ON DELETE SET NULL Is Not Used

The foreign key columns in this design are mandatory and have NOT NULL constraints.

Using `ON DELETE SET NULL` would attempt to set a child foreign key to NULL when its parent is deleted. This would conflict with the mandatory relationship.

Therefore, SET NULL is not appropriate for the current database design.

### Oracle Key Updates

Oracle does not support `ON UPDATE CASCADE`.

Referenced primary keys should therefore remain stable. If a referenced key needs to change, the related records must be handled in a controlled transaction while maintaining referential integrity.

---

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

---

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

---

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

---

## 11. Phase IV Data Conversion Checklist

| Source field(s) | Required conversion or treatment |
|---|---|
| dteday | Convert to an Oracle DATE value. |
| instant, season, yr, mnth, hr, holiday, weekday, workingday, weathersit | Convert to numeric values. |
| temp, atemp, hum, windspeed | Convert to numeric values while preserving decimal precision. |
| casual, registered, cnt | Convert to numeric rental counts. |
| cnt | Calculate as casual + registered and validate against the original source value. |

All staging columns were imported as text before validation and conversion into the normalized database tables.

---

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

---

## 13. Phase IV Validation

The following validation checks are performed:

1. Staging and normalized table row counts are compared.
2. Date ranges and hourly record completeness are checked.
3. Foreign key relationships are checked for orphan records.
4. Daily totals are compared against grouped hourly totals.
5. Primary key, foreign key, unique, CHECK, and NOT NULL constraints are verified.
6. Constraint status and validation status are checked.
7. Indexes are verified to ensure they are stored in the `BIKESHARE_IDX` tablespace.
8. Database views are checked to confirm their availability and definitions.
9. Constraint tests verify that invalid INSERT and UPDATE operations are rejected.
10. Referential action tests verify the implemented foreign key deletion behavior.

The database validation results are recorded in the Phase IV SQL test scripts and supporting screenshots.

---

## 14. Indexing Strategy

Indexes are used to improve the performance of queries involving foreign keys and frequently searched columns.

The database includes:

- An index on `DATE_DIM.SEASON_ID`.
- An index on `HOURLY_RENTAL.HR`.
- An index on `HOURLY_RENTAL.WEATHER_ID`.
- A unique composite index on `HOURLY_RENTAL(DTEDAY, HR)`.
- Primary key and unique constraint indexes.

The indexes are stored in the `BIKESHARE_IDX` tablespace.

Execution plans are compared to demonstrate how indexes influence query execution. The Oracle optimizer may still choose a full table scan when it estimates that this is more efficient.

---

## 15. Database Views

The database provides the following views:

| View | Purpose |
|---|---|
| VW_HOURLY_DEMAND | Provides hourly rental information through a reporting join. |
| VW_DAILY_DEMAND | Summarizes rental demand by date using GROUP BY. |
| VW_SEASONAL_DEMAND | Summarizes rental demand by season. |
| VW_RENTAL_READ_ONLY | Provides a protected read-only view of selected rental columns. |

The `VW_RENTAL_READ_ONLY` view uses the `WITH READ ONLY` option to prevent INSERT, UPDATE, and DELETE operations through the view.

---
