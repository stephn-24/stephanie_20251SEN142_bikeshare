```sql
/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
PHASE: IV - Database Implementation
FILE: 01_create_tables.sql
DESCRIPTION: Creates the five core project tables.
============================================================
*/

-- 1. Create SEASON table
CREATE TABLE season (
    season_id   NUMBER(1)     NOT NULL,
    season_name VARCHAR2(10)  NOT NULL,

    CONSTRAINT pk_season PRIMARY KEY (season_id)
);

-- 2. Create DATE_DIM table
CREATE TABLE date_dim (
    dteday      DATE          NOT NULL,
    season_id   NUMBER(1)     NOT NULL,
    yr          NUMBER(1)     NOT NULL,
    mnth        NUMBER(2)     NOT NULL,
    weekday     NUMBER(1)     NOT NULL,
    holiday     NUMBER(1)     NOT NULL,
    workingday  NUMBER(1)     NOT NULL,

    CONSTRAINT pk_date_dim PRIMARY KEY (dteday)
);

-- 3. Create HOUR_DIM table
CREATE TABLE hour_dim (
    hr NUMBER(2) NOT NULL,

    CONSTRAINT pk_hour_dim PRIMARY KEY (hr)
);

-- 4. Create WEATHER_SITUATION table
CREATE TABLE weather_situation (
    weather_id  NUMBER(1)      NOT NULL,
    description VARCHAR2(100) NOT NULL,

    CONSTRAINT pk_weather_situation PRIMARY KEY (weather_id)
);

-- 5. Create HOURLY_RENTAL table
CREATE TABLE hourly_rental (
    instant     NUMBER(5)    NOT NULL,
    dteday      DATE         NOT NULL,
    hr          NUMBER(2)    NOT NULL,
    weather_id  NUMBER(1)    NOT NULL,
    temp        NUMBER(6,5)  NOT NULL,
    atemp       NUMBER(6,5)  NOT NULL,
    hum         NUMBER(6,5)  NOT NULL,
    windspeed   NUMBER(6,5)  NOT NULL,
    casual      NUMBER(5)    NOT NULL,
    registered  NUMBER(5)    NOT NULL,

    CONSTRAINT pk_hourly_rental PRIMARY KEY (instant)
);
```
