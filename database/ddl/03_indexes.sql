-- Phase IV: Index Creation

CREATE INDEX idx_date_season
ON date_dim (season_id);

CREATE INDEX idx_rental_hour
ON hourly_rental (hr);

CREATE INDEX idx_rental_weather
ON hourly_rental (weather_id);
