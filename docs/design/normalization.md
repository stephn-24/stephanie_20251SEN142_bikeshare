# Database Normalization

## 1. Source Data

This project uses the UCI Bike Sharing Dataset. The hourly CSV contains
17,379 records and 17 attributes. Each record represents bike rental
activity for one date and hour.

The original fields are:

instant, dteday, season, yr, mnth, hr, holiday, weekday, workingday, weathersit, temp, atemp, hum, windspeed, casual, registered, cnt.

The original primary identifier is `instant`. The combination of
`dteday` and `hr` is also unique in the dataset and can serve as an
alternative candidate key.

## 2. UNF – Unnormalized Form

The original CSV is the starting relation. It stores date, calendar,
weather and rental information together in one wide table.

The following five actual records are taken from `data/raw/hour.csv`.

| instant | dteday | season | yr | mnth | hr | holiday | weekday | workingday | weathersit | temp | atemp | hum | windspeed | casual | registered | cnt |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 2011-01-01 | 1 | 0 | 1 | 0 | 0 | 6 | 0 | 1 | 0.24 | 0.2879 | 0.81 | 0 | 3 | 13 | 16 |
| 2 | 2011-01-01 | 1 | 0 | 1 | 1 | 0 | 6 | 0 | 1 | 0.22 | 0.2727 | 0.8 | 0 | 8 | 32 | 40 |
| 3 | 2011-01-01 | 1 | 0 | 1 | 2 | 0 | 6 | 0 | 1 | 0.22 | 0.2727 | 0.8 | 0 | 5 | 27 | 32 |
| 4 | 2011-01-01 | 1 | 0 | 1 | 3 | 0 | 6 | 0 | 1 | 0.24 | 0.2879 | 0.75 | 0 | 3 | 10 | 13 |
| 5 | 2011-01-01 | 1 | 0 | 1 | 4 | 0 | 6 | 0 | 1 | 0.24 | 0.2879 | 0.75 | 0 | 0 | 1 | 1 |

The source does not contain nested objects or repeating groups.
It is already structurally flat, but it combines several categories
of information in one relation.

## 3. 1NF – First Normal Form

A relation is in 1NF when every cell contains one atomic value and
each record can be uniquely identified.

The source satisfies 1NF because every field contains a single value.
`instant` identifies each record, and `(dteday, hr)` is also unique.

No split is required to achieve 1NF. The five records below illustrate
the same atomic source data.

| instant | dteday | season | yr | mnth | hr | holiday | weekday | workingday | weathersit | temp | atemp | hum | windspeed | casual | registered | cnt |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 2011-01-01 | 1 | 0 | 1 | 0 | 0 | 6 | 0 | 1 | 0.24 | 0.2879 | 0.81 | 0 | 3 | 13 | 16 |
| 2 | 2011-01-01 | 1 | 0 | 1 | 1 | 0 | 6 | 0 | 1 | 0.22 | 0.2727 | 0.8 | 0 | 8 | 32 | 40 |
| 3 | 2011-01-01 | 1 | 0 | 1 | 2 | 0 | 6 | 0 | 1 | 0.22 | 0.2727 | 0.8 | 0 | 5 | 27 | 32 |
| 4 | 2011-01-01 | 1 | 0 | 1 | 3 | 0 | 6 | 0 | 1 | 0.24 | 0.2879 | 0.75 | 0 | 3 | 10 | 13 |
| 5 | 2011-01-01 | 1 | 0 | 1 | 4 | 0 | 6 | 0 | 1 | 0.24 | 0.2879 | 0.75 | 0 | 0 | 1 | 1 |

## 4. 2NF – Second Normal Form

A relation is in 2NF when it is in 1NF and no non-key attribute
depends on only part of a candidate key.

The relation has two candidate keys: `instant` and the composite key
`(dteday, hr)`. The single-column key `instant` has no partial
dependencies. However, with respect to the composite candidate key,
the date attributes (season, year, month, weekday, holiday and
workingday) depend on `dteday` alone rather than on the complete
date-and-hour key.

This is a partial dependency with respect to `(dteday, hr)`.
Therefore, we separate date-level attributes into DATE_DIM and keep
hourly observation attributes in HOURLY_RENTAL.

### DATE_DIM after the split

| dteday | season | yr | mnth | weekday | holiday | workingday |
|---|---|---|---|---|---|---|
| 2011-01-01 | 1 | 0 | 1 | 6 | 0 | 0 |
| 2011-01-02 | 1 | 0 | 1 | 0 | 0 | 0 |
| 2011-01-03 | 1 | 0 | 1 | 1 | 0 | 1 |
| 2011-01-04 | 1 | 0 | 1 | 2 | 0 | 1 |
| 2011-01-05 | 1 | 0 | 1 | 3 | 0 | 1 |

### HOURLY observation data after the split

| instant | dteday | hr | weathersit | temp | atemp | hum | windspeed | casual | registered |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 2011-01-01 | 0 | 1 | 0.24 | 0.2879 | 0.81 | 0 | 3 | 13 |
| 2 | 2011-01-01 | 1 | 1 | 0.22 | 0.2727 | 0.8 | 0 | 8 | 32 |
| 3 | 2011-01-01 | 2 | 1 | 0.22 | 0.2727 | 0.8 | 0 | 5 | 27 |
| 4 | 2011-01-01 | 3 | 1 | 0.24 | 0.2879 | 0.75 | 0 | 3 | 10 |
| 5 | 2011-01-01 | 4 | 1 | 0.24 | 0.2879 | 0.75 | 0 | 0 | 1 |

**Dependency removed:** `dteday` determines the date-level attributes,
so those attributes are moved into `DATE_DIM` instead of being repeated
for every hourly observation.

The original `instant` identifier is retained for each hourly record.

## 5. 3NF – Third Normal Form

A relation is in 3NF when it is in 2NF and non-key attributes do not
depend transitively on a key.

We use lookup tables for descriptive information about seasons and
weather categories. The source contains numeric codes; the
descriptions are defined by the dataset documentation.

### SEASON

| season_id (PK) | season_name |
|---|---|
| 1 | Winter |
| 2 | Spring |
| 3 | Summer |
| 4 | Fall |
### WEATHER_SITUATION

| weather_id (PK) | description |
|---|---|
| 1 | Clear, few clouds or partly cloudy |
| 2 | Mist and cloudy |
| 3 | Light snow or light rain with thunderstorm/scattered clouds |
| 4 | Heavy rain, ice pellets, thunderstorm, mist, snow or fog |

**Reference-table design:** The original dataset stores season and
weather categories as numeric codes. SEASON and WEATHER_SITUATION
are introduced as reference tables to provide meaningful descriptions
for these codes. The functional dependencies are:

- `season_id → season_name`
- `weather_id → description`

These reference tables keep category descriptions in one place
instead of repeating them in date and hourly rental records.

The original CSV does not contain separate season-name or
weather-description columns, so these are reference-table refinements
rather than evidence of transitive dependencies in the original CSV.
### HOUR_DIM

| hr (PK) |
|---|
| 0 |
| 1 |
| 2 |
| 3 |
| 4 |

### Final DATE_DIM

| dteday (PK) | season_id (FK) | yr | mnth | weekday | holiday | workingday |
|---|---|---|---|---|---|---|
| 2011-01-01 | 1 | 0 | 1 | 6 | 0 | 0 |
| 2011-01-02 | 1 | 0 | 1 | 0 | 0 | 0 |
| 2011-01-03 | 1 | 0 | 1 | 1 | 0 | 1 |
| 2011-01-04 | 1 | 0 | 1 | 2 | 0 | 1 |
| 2011-01-05 | 1 | 0 | 1 | 3 | 0 | 1 |

### Final HOURLY_RENTAL

| instant (PK) | dteday (FK) | hr (FK) | weather_id (FK) | temp | atemp | hum | windspeed | casual | registered |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 2011-01-01 | 0 | 1 | 0.24 | 0.2879 | 0.81 | 0 | 3 | 13 |
| 2 | 2011-01-01 | 1 | 1 | 0.22 | 0.2727 | 0.8 | 0 | 8 | 32 |
| 3 | 2011-01-01 | 2 | 1 | 0.22 | 0.2727 | 0.8 | 0 | 5 | 27 |
| 4 | 2011-01-01 | 3 | 1 | 0.24 | 0.2879 | 0.75 | 0 | 3 | 10 |
| 5 | 2011-01-01 | 4 | 1 | 0.24 | 0.2879 | 0.75 | 0 | 0 | 1 |

The weather measurements `temp`, `atemp`, `hum` and `windspeed`
remain in `HOURLY_RENTAL` because they describe the conditions
associated with each hourly observation.

The original `cnt` field is not stored separately because it is
derived from the two rental categories:

`cnt = casual + registered`

It can be calculated in queries and compared with the original
source value for validation.

## 6. Final Logical Tables and Relationships

The proposed logical design contains five related tables:

1. **SEASON** – stores season codes and their names.
2. **DATE_DIM** – stores dates and their calendar attributes.
3. **HOUR_DIM** – stores the valid hour values.
4. **WEATHER_SITUATION** – stores weather category codes and descriptions.
5. **HOURLY_RENTAL** – stores hourly rental observations and measurements.

### Relationships

- One SEASON can be associated with many DATE_DIM records.
- Each DATE_DIM record references one SEASON.
- One DATE_DIM record can have many HOURLY_RENTAL records.
- Each HOURLY_RENTAL record references one DATE_DIM record.
- One HOUR_DIM record can be referenced by many HOURLY_RENTAL records.
- Each HOURLY_RENTAL record references one HOUR_DIM record.
- One WEATHER_SITUATION record can be referenced by many HOURLY_RENTAL records.
- Each HOURLY_RENTAL record references one WEATHER_SITUATION record.

The combination `(dteday, hr)` must be unique in HOURLY_RENTAL.

No many-to-many relationship exists in this dataset, so a junction
table is not required.

## 7. Normalization Summary

| Normal Form | Result |
|---|---|
| UNF | Original wide CSV used as the starting relation. |
| 1NF | All values are atomic and records are identifiable. |
| 2NF | Date-level attributes are separated from hourly observations to remove their partial dependency on the composite candidate key `(dteday, hr)`. |
| 3NF | Season and weather descriptions are stored in lookup tables; the final relations avoid transitive non-key dependencies. |

The final design is a proposed relational structure for implementation
and validation in Oracle Database during Phase IV.

