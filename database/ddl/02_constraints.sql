/*
============================================================
PROJECT: Bike-Sharing Demand Analysis and Operational
         Decision Support System
COURSE: INSY 8311 - Database Development with PL/SQL
STUDENT: Uwakowe Stephanie
STUDENT ID: 20251SEN142
PHASE: IV - Database Implementation
FILE: 02_constraints.sql
DESCRIPTION: Adds foreign keys, unique constraints and
             data validation rules.
============================================================
*/

-- 1. SEASON constraints
ALTER TABLE season
ADD CONSTRAINT uq_season_name UNIQUE (season_name);

ALTER TABLE season
ADD CONSTRAINT chk_season_id
CHECK (season_id BETWEEN 1 AND 4);


-- 2. DATE_DIM constraints
ALTER TABLE date_dim
ADD CONSTRAINT fk_date_season
FOREIGN KEY (season_id)
REFERENCES season (season_id);

ALTER TABLE date_dim
ADD CONSTRAINT chk_date_yr
CHECK (yr IN (0, 1));

ALTER TABLE date_dim
ADD CONSTRAINT chk_date_month
CHECK (mnth BETWEEN 1 AND 12);

ALTER TABLE date_dim
ADD CONSTRAINT chk_date_weekday
CHECK (weekday BETWEEN 0 AND 6);

ALTER TABLE date_dim
ADD CONSTRAINT chk_date_holiday
CHECK (holiday IN (0, 1));

ALTER TABLE date_dim
ADD CONSTRAINT chk_date_workingday
CHECK (workingday IN (0, 1));


-- 3. HOUR_DIM constraints
ALTER TABLE hour_dim
ADD CONSTRAINT chk_hour_range
CHECK (hr BETWEEN 0 AND 23);


-- 4. WEATHER_SITUATION constraints
ALTER TABLE weather_situation
ADD CONSTRAINT uq_weather_description UNIQUE (description);

ALTER TABLE weather_situation
ADD CONSTRAINT chk_weather_id
CHECK (weather_id BETWEEN 1 AND 4);


-- 5. HOURLY_RENTAL constraints

-- Foreign key to DATE_DIM
ALTER TABLE HOURLY_RENTAL
ADD CONSTRAINT FK_RENTAL_DATE
FOREIGN KEY (DTEDAY)
REFERENCES DATE_DIM (DTEDAY)
ON DELETE CASCADE
ENABLE VALIDATE;

-- Foreign key to HOUR_DIM
ALTER TABLE hourly_rental
ADD CONSTRAINT fk_rental_hour
FOREIGN KEY (hr)
REFERENCES hour_dim (hr);

-- Foreign key to WEATHER_SITUATION
ALTER TABLE hourly_rental
ADD CONSTRAINT fk_rental_weather
FOREIGN KEY (weather_id)
REFERENCES weather_situation (weather_id);

-- Prevent duplicate date and hour combinations
ALTER TABLE hourly_rental
ADD CONSTRAINT uq_rental_date_hour
UNIQUE (dteday, hr);

-- Validate weather measurements
ALTER TABLE hourly_rental
ADD CONSTRAINT chk_rental_temp
CHECK (temp BETWEEN 0 AND 1);

ALTER TABLE hourly_rental
ADD CONSTRAINT chk_rental_atemp
CHECK (atemp BETWEEN 0 AND 1);

ALTER TABLE hourly_rental
ADD CONSTRAINT chk_rental_hum
CHECK (hum BETWEEN 0 AND 1);

ALTER TABLE hourly_rental
ADD CONSTRAINT chk_rental_windspeed
CHECK (windspeed BETWEEN 0 AND 1);

-- Rental counts cannot be negative
ALTER TABLE hourly_rental
ADD CONSTRAINT chk_rental_casual
CHECK (casual >= 0);

ALTER TABLE hourly_rental
ADD CONSTRAINT chk_rental_registered
CHECK (registered >= 0);
