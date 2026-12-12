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