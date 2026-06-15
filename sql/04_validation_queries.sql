/*
Project: E-commerce Revenue Recovery Engine
File: 04_validation_queries.sql

Purpose:
Validates source data, clean event table, and the final recovery action queue.
These queries produce the summary outputs used in the Power BI dashboard
and portfolio documentation.
*/

USE ecommerce_recovery_engine;
GO

-- 1. Raw row count
SELECT COUNT(*) AS total_rows
FROM dbo.raw_events;

-- 2. Event type distribution
SELECT 
    event_type,
    COUNT(*) AS event_count
FROM dbo.raw_events
GROUP BY event_type
ORDER BY event_count DESC;

-- 3. Date range
SELECT
    MIN(event_time) AS first_event_time,
    MAX(event_time) AS last_event_time
FROM dbo.events_clean;

-- 4. Unique counts
SELECT
    COUNT(DISTINCT user_id) AS unique_users,
    COUNT(DISTINCT user_session) AS unique_sessions,
    COUNT(DISTINCT product_id) AS unique_products
FROM dbo.events_clean;

-- 5. Action queue row count
SELECT COUNT(*) AS action_queue_rows
FROM dbo.fact_recovery_action_queue;

-- 6. Priority segment summary
SELECT
    priority_segment,
    COUNT(*) AS user_product_count,
    SUM(cart_value) AS recoverable_cart_value,
    AVG(cart_value) AS avg_cart_value,
    AVG(hours_since_cart) AS avg_hours_since_cart
FROM dbo.fact_recovery_action_queue
GROUP BY priority_segment
ORDER BY recoverable_cart_value DESC;

-- 7. Campaign action summary
SELECT
    recommended_channel,
    campaign_action,
    COUNT(*) AS action_count,
    SUM(cart_value) AS recoverable_cart_value,
    AVG(cart_value) AS avg_cart_value
FROM dbo.fact_recovery_action_queue
GROUP BY 
    recommended_channel,
    campaign_action
ORDER BY recoverable_cart_value DESC;

-- 8. Recency summary
SELECT
    recency_bucket,
    COUNT(*) AS action_count,
    SUM(cart_value) AS recoverable_cart_value,
    AVG(cart_value) AS avg_cart_value
FROM dbo.fact_recovery_action_queue
GROUP BY recency_bucket
ORDER BY recoverable_cart_value DESC;

-- 9. Top categories by recoverable value
SELECT TOP 10
    category_code,
    COUNT(*) AS action_count,
    SUM(cart_value) AS recoverable_cart_value,
    AVG(cart_value) AS avg_cart_value
FROM dbo.fact_recovery_action_queue
GROUP BY category_code
ORDER BY recoverable_cart_value DESC;

-- 10. Sample action queue rows
SELECT TOP 100 *
FROM dbo.fact_recovery_action_queue
ORDER BY cart_value DESC, cart_count DESC;