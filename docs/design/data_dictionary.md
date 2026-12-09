# Data Dictionary

Oracle data types and sizes will be specified in Phase IV.

## 1. SEASON

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| season_id | PK | Original season code | Yes | Yes |
| season_name | | Season description | Yes | Yes |

## 2. DATE_DIM

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| dteday | PK | Calendar date | Yes | Yes |
| season_id | FK | Season code | Yes | No |
| yr | | Year code | Yes | No |
| mnth | | Month number | Yes | No |
| weekday | | Day-of-week code | Yes | No |
| holiday | | Holiday indicator | Yes | No |
| workingday | | Working-day indicator | Yes | No |

## 3. HOUR_DIM

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| hr | PK | Hour of day (0–23) | Yes | Yes |

## 4. WEATHER_SITUATION

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| weather_id | PK | Weather category code | Yes | Yes |
| description | | Weather description | Yes | Yes |

## 5. HOURLY_RENTAL

| Column | Key | Meaning | Required | Unique |
|---|---|---|---|---|
| instant | PK | Original record identifier | Yes | Yes |
| dteday | FK | Observation date | Yes | No |
| hr | FK | Observation hour | Yes | No |
| weather_id | FK | Weather category | Yes | No |
| temp | | Normalized temperature | Yes | No |
| atemp | | Normalized feeling temperature | Yes | No |
| hum | | Normalized humidity | Yes | No |
| windspeed | | Normalized wind speed | Yes | No |
| casual | | Casual rental count | Yes | No |
| registered | | Registered rental count | Yes | No |

## Relationships

- SEASON (1) to DATE_DIM (many).
- DATE_DIM (1) to HOURLY_RENTAL (many).
- HOUR_DIM (1) to HOURLY_RENTAL (many).
- WEATHER_SITUATION (1) to HOURLY_RENTAL (many).

Each hourly rental record references exactly one date, hour and weather category. The combination of dteday and hr is unique in HOURLY_RENTAL.

## Source Field Mapping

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

## Notes

- Weather measurements are stored as scaled numeric values in the source dataset.
- The raw `cnt` field is not stored separately because it is derived as `casual + registered`. It can be calculated in queries and checked against the source data.
- `day.csv` is a daily aggregation and is used for validation, not added to hourly totals.

## Relationship Cardinality and Optionality

| Parent table | Child table | Parent-side participation | Child-side participation |
|---|---|---|---|
| SEASON | DATE_DIM | One season may have zero or many dates (0..*) | Every date must reference exactly one season (1..1) |
| DATE_DIM | HOURLY_RENTAL | One date may have zero or many hourly records (0..*) | Every hourly record must reference exactly one date (1..1) |
| HOUR_DIM | HOURLY_RENTAL | One hour may have zero or many hourly records (0..*) | Every hourly record must reference exactly one hour (1..1) |
| WEATHER_SITUATION | HOURLY_RENTAL | One weather category may have zero or many hourly records (0..*) | Every hourly record must reference exactly one weather category (1..1) |

All foreign keys in HOURLY_RENTAL and DATE_DIM are mandatory.

## Candidate and Unique Keys

- `instant` is the primary key of HOURLY_RENTAL.
- `(dteday, hr)` is a composite unique key in HOURLY_RENTAL.
- `dteday` is the primary key of DATE_DIM.
- `season_id` is the primary key of SEASON.
- `hr` is the primary key of HOUR_DIM.
- `weather_id` is the primary key of WEATHER_SITUATION.

## Phase IV Data Conversion Checklist

| Source field(s) | Required conversion or treatment |
|---|---|
| dteday | Convert to an Oracle DATE value. |
| instant, season, yr, mnth, hr, holiday, weekday, workingday, weathersit | Convert to numeric values. |
| temp, atemp, hum, windspeed | Convert to numeric values while preserving decimal precision. |
| casual, registered, cnt | Convert to numeric rental counts. |
| cnt | Calculate as casual + registered and validate against the original source value. |

Exact Oracle data types and sizes will be defined in Phase IV.
