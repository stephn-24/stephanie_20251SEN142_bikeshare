
-- Phase IV: Staging Tables
-- Bike-Sharing Demand Analysis

-- Staging table for hourly rental data
CREATE TABLE stg_hourly_rental (
    instant       NUMBER(5),
    dteday        VARCHAR2(20),
    season        NUMBER(1),
    yr            NUMBER(1),
    mnth          NUMBER(2),
    hr            NUMBER(2),
    holiday       NUMBER(1),
    weekday       NUMBER(1),
    workingday    NUMBER(1),
    weather_id    NUMBER(1),
    temp          NUMBER(6,5),
    atemp         NUMBER(6,5),
    hum           NUMBER(6,5),
    windspeed     NUMBER(6,5),
    casual        NUMBER(5),
    registered    NUMBER(5),
    cnt           NUMBER(5)
);

-- Staging table for daily rental data
CREATE TABLE stg_daily_rental (
    instant       NUMBER(5),
    dteday        VARCHAR2(20),
    season        NUMBER(1),
    yr            NUMBER(1),
    mnth          NUMBER(2),
    holiday       NUMBER(1),
    weekday       NUMBER(1),
    workingday    NUMBER(1),
    weather_id    NUMBER(1),
    temp          NUMBER(6,5),
    atemp         NUMBER(6,5),
    hum           NUMBER(6,5),
    windspeed     NUMBER(6,5),
    casual        NUMBER(5),
    registered    NUMBER(5),
    cnt           NUMBER(5)
);
