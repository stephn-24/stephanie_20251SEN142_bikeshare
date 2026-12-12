-- Phase IV: Analytical Views

-- 1. Hourly demand
CREATE OR REPLACE VIEW vw_hourly_demand AS
SELECT
    h.instant,
    h.dteday,
    h.hr,
    s.season_name,
    w.description AS weather_description,
    h.temp,
    h.atemp,
    h.hum,
    h.windspeed,
    h.casual,
    h.registered,
    (h.casual + h.registered) AS total_rentals
FROM hourly_rental h
JOIN date_dim d ON h.dteday = d.dteday
JOIN season s ON d.season_id = s.season_id
JOIN weather_situation w ON h.weather_id = w.weather_id;

-- 2. Daily demand
CREATE OR REPLACE VIEW vw_daily_demand AS
SELECT
    d.dteday,
    s.season_name,
    COUNT(h.instant) AS recorded_hours,
    SUM(h.casual) AS total_casual,
    SUM(h.registered) AS total_registered,
    SUM(h.casual + h.registered) AS total_rentals
FROM date_dim d
JOIN season s ON d.season_id = s.season_id
LEFT JOIN hourly_rental h ON d.dteday = h.dteday
GROUP BY d.dteday, s.season_name;

-- 3. Seasonal demand
CREATE OR REPLACE VIEW vw_seasonal_demand AS
SELECT
    s.season_id,
    s.season_name,
    COUNT(DISTINCT d.dteday) AS number_of_days,
    COUNT(h.instant) AS recorded_hours,
    SUM(h.casual + h.registered) AS total_rentals,
    AVG(h.casual + h.registered) AS average_hourly_rentals
FROM season s
JOIN date_dim d ON s.season_id = d.season_id
LEFT JOIN hourly_rental h ON d.dteday = h.dteday
GROUP BY s.season_id, s.season_name;
