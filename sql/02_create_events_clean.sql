/*
Project: E-commerce Revenue Recovery Engine
File: 02_create_events_clean.sql

Purpose:
Creates a cleaned physical event table from the raw imported event data.

Cleaning logic:
- Keeps dbo.raw_events unchanged.
- Removes the "UTC" suffix from event_time and converts it to datetime2.
- Creates event_date for date-level analysis.
- Corrects imported price values by dividing by 100.0.
- Replaces NULL category_code and brand values with "unknown".

Output:
dbo.events_clean
*/

USE ecommerce_recovery_engine;
GO

DROP TABLE IF EXISTS dbo.events_clean;
GO

SELECT
    TRY_CONVERT(datetime2, REPLACE(event_time, ' UTC', '')) AS event_time,
    CAST(TRY_CONVERT(datetime2, REPLACE(event_time, ' UTC', '')) AS date) AS event_date,
    event_type,
    product_id,
    category_id,
    ISNULL(category_code, 'unknown') AS category_code,
    ISNULL(brand, 'unknown') AS brand,
    CAST(price / 100.0 AS decimal(10,2)) AS price,
    user_id,
    user_session
INTO dbo.events_clean
FROM dbo.raw_events;
GO