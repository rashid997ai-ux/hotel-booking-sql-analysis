# Hotel Booking Demand: SQL Analysis

## Project Overview
Analysis of 119,390 hotel bookings (City Hotel and Resort Hotel) using SQL to understand cancellations, revenue and guest behaviour.

Dataset: Hotel Booking Demand (public Kaggle dataset)
Tool: SQL (SQLite, DB Browser for SQLite)

## Business Questions
1. What is the overall cancellation rate?
2. Which hotel has more cancellations?
3. Which countries bring the most bookings?
4. Does booking far in advance affect cancellations?
5. Which market segment earns the most revenue?
6. Which months are the busiest?

## Key Findings
- Overall cancellation rate is 37.04% (44,224 of 119,390 bookings).
- City Hotel cancels 41.73% of bookings vs 27.76% for Resort Hotel.
- Cancellation rises with lead time: 9.63% for 0-7 days vs 50.65% for 90+ days.
- Portugal (PRT) is the top source country with 48,590 bookings.
- Online TA earns the most revenue (13.7M), more than double Offline TA/TO (5.7M).
- August (13,877) and July (12,661) are the busiest months.

## Interesting Pattern
Non Refund bookings show a 99.36% cancellation rate, which looks unusual. Further queries showed that 14,176 of the 14,587 Non Refund bookings are from Portugal (99.75% cancelled). This looks like a data quirk and should be investigated further before making business decisions.

## SQL Skills Used
SELECT, WHERE, GROUP BY, HAVING, ORDER BY, LIMIT, CASE WHEN, aggregate functions (COUNT, SUM, AVG, ROUND), CAST

## Revenue Definition
Revenue = average daily rate x total nights, for non-cancelled bookings only.

## Files
- 01_hotel_analysis.sql: all queries
- Screenshots: query results

## Author
Rashid Data Works