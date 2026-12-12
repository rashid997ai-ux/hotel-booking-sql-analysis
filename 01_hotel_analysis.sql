-- 1. Total bookings
SELECT COUNT(*) FROM hotel_booking;

-- 2. Cancellation rate
SELECT
  COUNT(*) AS total_bookings,
  SUM(CAST(is_canceled AS INTEGER)) AS cancelled,
  ROUND(100.0 * SUM(CAST(is_canceled AS INTEGER)) / COUNT(*), 2) AS cancel_rate_pct
FROM hotel_booking;

-- 3. City Hotel vs Resort Hotel cancellation
SELECT
  hotel,
  COUNT(*) AS bookings,
  ROUND(100.0 * SUM(CAST(is_canceled AS INTEGER)) / COUNT(*), 2) AS cancel_rate_pct
FROM hotel_booking
GROUP BY hotel;

-- 4. Top 10 countries
SELECT
  country,
  COUNT(*) AS bookings
FROM hotel_booking
WHERE country <> 'NULL'
GROUP BY country
ORDER BY bookings DESC
LIMIT 10;

-- 5. Average daily rate (not cancelled)
SELECT
  hotel,
  COUNT(*) AS bookings,
  ROUND(AVG(CAST(adr AS REAL)), 2) AS avg_daily_rate
FROM hotel_booking
WHERE CAST(is_canceled AS INTEGER) = 0
GROUP BY hotel;

-- 6. Lead time and cancellation
SELECT
  CASE
    WHEN CAST(lead_time AS INTEGER) <= 7 THEN '1. 0-7 days'
    WHEN CAST(lead_time AS INTEGER) <= 30 THEN '2. 8-30 days'
    WHEN CAST(lead_time AS INTEGER) <= 90 THEN '3. 31-90 days'
    ELSE '4. 90+ days'
  END AS lead_time_group,
  COUNT(*) AS bookings,
  ROUND(100.0 * SUM(CAST(is_canceled AS INTEGER)) / COUNT(*), 2) AS cancel_rate_pct
FROM hotel_booking
GROUP BY lead_time_group
ORDER BY lead_time_group;

-- 7. Deposit type and cancellation
SELECT
  deposit_type,
  COUNT(*) AS bookings,
  ROUND(100.0 * SUM(CAST(is_canceled AS INTEGER)) / COUNT(*), 2) AS cancel_rate_pct
FROM hotel_booking
GROUP BY deposit_type
ORDER BY cancel_rate_pct DESC;

-- 8. Non Refund bookings by market segment
SELECT
  market_segment,
  COUNT(*) AS bookings,
  ROUND(100.0 * SUM(CAST(is_canceled AS INTEGER)) / COUNT(*), 2) AS cancel_rate_pct
FROM hotel_booking
WHERE deposit_type = 'Non Refund'
GROUP BY market_segment
ORDER BY bookings DESC;

-- 9. Non Refund bookings by country
SELECT
  country,
  COUNT(*) AS bookings,
  ROUND(100.0 * SUM(CAST(is_canceled AS INTEGER)) / COUNT(*), 2) AS cancel_rate_pct
FROM hotel_booking
WHERE deposit_type = 'Non Refund'
GROUP BY country
ORDER BY bookings DESC
LIMIT 5;

-- 10. Monthly revenue (not cancelled)
SELECT
  arrival_date_year AS year,
  arrival_date_month AS month,
  ROUND(SUM(CAST(adr AS REAL) * (CAST(stays_in_weekend_nights AS INTEGER) + CAST(stays_in_week_nights AS INTEGER))), 0) AS revenue
FROM hotel_booking
WHERE CAST(is_canceled AS INTEGER) = 0
GROUP BY arrival_date_year, arrival_date_month
ORDER BY
  arrival_date_year,
  CASE arrival_date_month
    WHEN 'January' THEN 1 WHEN 'February' THEN 2 WHEN 'March' THEN 3
    WHEN 'April' THEN 4 WHEN 'May' THEN 5 WHEN 'June' THEN 6
    WHEN 'July' THEN 7 WHEN 'August' THEN 8 WHEN 'September' THEN 9
    WHEN 'October' THEN 10 WHEN 'November' THEN 11 WHEN 'December' THEN 12
  END;
  
  -- 11. Revenue by market segment (not cancelled)
SELECT
  market_segment,
  COUNT(*) AS bookings,
  ROUND(SUM(CAST(adr AS REAL) * (CAST(stays_in_weekend_nights AS INTEGER) + CAST(stays_in_week_nights AS INTEGER))), 0) AS revenue
FROM hotel_booking
WHERE CAST(is_canceled AS INTEGER) = 0
GROUP BY market_segment
HAVING COUNT(*) > 100
ORDER BY revenue DESC;

-- 12. Busiest months (all years together)
SELECT
  arrival_date_month AS month,
  COUNT(*) AS bookings
FROM hotel_booking
GROUP BY arrival_date_month
ORDER BY bookings DESC
LIMIT 5;

-- 13. Create country names table (for JOIN practice)
CREATE TABLE country_names (
  country_code TEXT,
  country_name TEXT
);

INSERT INTO country_names VALUES
  ('PRT', 'Portugal'),
  ('GBR', 'United Kingdom'),
  ('FRA', 'France'),
  ('ESP', 'Spain'),
  ('DEU', 'Germany'),
  ('ITA', 'Italy'),
  ('IRL', 'Ireland'),
  ('BEL', 'Belgium'),
  ('BRA', 'Brazil'),
  ('NLD', 'Netherlands');

SELECT * FROM country_names;

-- 14. INNER JOIN: bookings by country full name
SELECT
  c.country_name,
  COUNT(*) AS bookings,
  ROUND(100.0 * SUM(CAST(h.is_canceled AS INTEGER)) / COUNT(*), 2) AS cancel_rate_pct
FROM hotel_booking h
INNER JOIN country_names c
  ON h.country = c.country_code
GROUP BY c.country_name
ORDER BY bookings DESC;

-- 15. LEFT JOIN: keep all bookings, group unmatched as Other countries
SELECT
  COALESCE(c.country_name, 'Other countries') AS country_name,
  COUNT(*) AS bookings,
  ROUND(100.0 * SUM(CAST(h.is_canceled AS INTEGER)) / COUNT(*), 2) AS cancel_rate_pct
FROM hotel_booking h
LEFT JOIN country_names c
  ON h.country = c.country_code
GROUP BY COALESCE(c.country_name, 'Other countries')
ORDER BY bookings DESC;

-- 16. Subquery: bookings with daily rate above the overall average
SELECT
  (SELECT ROUND(AVG(CAST(adr AS REAL)), 2) FROM hotel_booking) AS avg_adr,
  COUNT(*) AS above_avg_bookings
FROM hotel_booking
WHERE CAST(adr AS REAL) > (SELECT AVG(CAST(adr AS REAL)) FROM hotel_booking);

-- 17. CTE: hotel stats first, then cancellation rate
WITH hotel_stats AS (
  SELECT
    hotel,
    COUNT(*) AS bookings,
    SUM(CAST(is_canceled AS INTEGER)) AS cancelled
  FROM hotel_booking
  GROUP BY hotel
)
SELECT
  hotel,
  bookings,
  cancelled,
  ROUND(100.0 * cancelled / bookings, 2) AS cancel_rate_pct
FROM hotel_stats;

-- 18. Window function: top 3 countries within each hotel
WITH country_counts AS (
  SELECT
    hotel,
    country,
    COUNT(*) AS bookings
  FROM hotel_booking
  WHERE country <> 'NULL'
  GROUP BY hotel, country
),
ranked AS (
  SELECT
    hotel,
    country,
    bookings,
    RANK() OVER (PARTITION BY hotel ORDER BY bookings DESC) AS rank_in_hotel
  FROM country_counts
)
SELECT *
FROM ranked
WHERE rank_in_hotel <= 3
ORDER BY hotel, rank_in_hotel;

-- 19. Running total of monthly revenue (not cancelled)
WITH monthly AS (
  SELECT
    arrival_date_year AS year,
    CASE arrival_date_month
      WHEN 'January' THEN 1 WHEN 'February' THEN 2 WHEN 'March' THEN 3
      WHEN 'April' THEN 4 WHEN 'May' THEN 5 WHEN 'June' THEN 6
      WHEN 'July' THEN 7 WHEN 'August' THEN 8 WHEN 'September' THEN 9
      WHEN 'October' THEN 10 WHEN 'November' THEN 11 WHEN 'December' THEN 12
    END AS month_num,
    arrival_date_month AS month,
    ROUND(SUM(CAST(adr AS REAL) * (CAST(stays_in_weekend_nights AS INTEGER) + CAST(stays_in_week_nights AS INTEGER))), 0) AS revenue
  FROM hotel_booking
  WHERE CAST(is_canceled AS INTEGER) = 0
  GROUP BY arrival_date_year, month_num, arrival_date_month
)
SELECT
  year,
  month,
  revenue,
  SUM(revenue) OVER (ORDER BY year, month_num) AS running_total
FROM monthly
ORDER BY year, month_num;

-- 20. LAG: month-over-month revenue growth (not cancelled)
WITH monthly AS (
  SELECT
    arrival_date_year AS year,
    CASE arrival_date_month
      WHEN 'January' THEN 1 WHEN 'February' THEN 2 WHEN 'March' THEN 3
      WHEN 'April' THEN 4 WHEN 'May' THEN 5 WHEN 'June' THEN 6
      WHEN 'July' THEN 7 WHEN 'August' THEN 8 WHEN 'September' THEN 9
      WHEN 'October' THEN 10 WHEN 'November' THEN 11 WHEN 'December' THEN 12
    END AS month_num,
    arrival_date_month AS month,
    ROUND(SUM(CAST(adr AS REAL) * (CAST(stays_in_weekend_nights AS INTEGER) + CAST(stays_in_week_nights AS INTEGER))), 0) AS revenue
  FROM hotel_booking
  WHERE CAST(is_canceled AS INTEGER) = 0
  GROUP BY arrival_date_year, month_num, arrival_date_month
),
with_prev AS (
  SELECT
    year,
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY year, month_num) AS prev_revenue
  FROM monthly
)
SELECT
  year,
  month,
  revenue,
  prev_revenue,
  ROUND(100.0 * (revenue - prev_revenue) / prev_revenue, 2) AS growth_pct
FROM with_prev
ORDER BY year, CASE month
  WHEN 'January' THEN 1 WHEN 'February' THEN 2 WHEN 'March' THEN 3
  WHEN 'April' THEN 4 WHEN 'May' THEN 5 WHEN 'June' THEN 6
  WHEN 'July' THEN 7 WHEN 'August' THEN 8 WHEN 'September' THEN 9
  WHEN 'October' THEN 10 WHEN 'November' THEN 11 WHEN 'December' THEN 12
END;