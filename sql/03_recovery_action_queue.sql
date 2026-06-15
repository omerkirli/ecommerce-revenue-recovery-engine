/*
Project: E-commerce Revenue Recovery Engine
File: 03_recovery_action_queue.sql

Purpose:
Creates the final abandoned cart recovery action queue at user-product level.

Business logic:
- Works at user_id + product_id level instead of session level.
- Identifies products added to cart but not purchased after the latest cart event.
- Uses MAX(price) as cart_value to avoid inflating value from repeated cart events.
- Uses dataset-based analysis_time instead of hardcoded current date.
- Prioritizes recovery actions by cart value, repeated intent, and cart recency.

Output:
dbo.fact_recovery_action_queue
*/

USE ecommerce_recovery_engine;
GO

DROP TABLE IF EXISTS dbo.fact_recovery_action_queue;
GO

WITH analysis_clock AS (
    SELECT MAX(event_time) AS analysis_time
    FROM dbo.events_clean
),

cart_base AS (
    SELECT
        user_id,
        product_id,
        MAX(category_code) AS category_code,
        MAX(brand) AS brand,
        MAX(event_time) AS last_cart_time,
        COUNT(*) AS cart_count,
        MAX(price) AS cart_value
    FROM dbo.events_clean
    WHERE event_type = 'cart'
    GROUP BY user_id, product_id
),

purchase_base AS (
    SELECT
        user_id,
        product_id,
        MAX(event_time) AS last_purchase_time
    FROM dbo.events_clean
    WHERE event_type = 'purchase'
    GROUP BY user_id, product_id
),

abandoned_cart AS (
    SELECT
        c.user_id,
        c.product_id,
        c.category_code,
        c.brand,
        c.last_cart_time,
        DATEDIFF(hour, c.last_cart_time, a.analysis_time) AS hours_since_cart,
        c.cart_count,
        c.cart_value
    FROM cart_base c
    CROSS JOIN analysis_clock a
    LEFT JOIN purchase_base p
        ON c.user_id = p.user_id
       AND c.product_id = p.product_id
    WHERE 
        (p.last_purchase_time IS NULL OR p.last_purchase_time < c.last_cart_time)
        AND DATEDIFF(hour, c.last_cart_time, a.analysis_time) >= 2
),

scored_cart AS (
    SELECT
        *,
        NTILE(3) OVER (ORDER BY cart_value DESC) AS value_tier
    FROM abandoned_cart
)

SELECT
    user_id,
    product_id,
    category_code,
    brand,
    last_cart_time,
    hours_since_cart,
    cart_count,
    cart_value,

    CASE
        WHEN hours_since_cart <= 24 THEN 'Hot'
        WHEN hours_since_cart <= 72 THEN 'Warm'
        ELSE 'Cold'
    END AS recency_bucket,

    CASE
        WHEN value_tier = 1 AND cart_count >= 2 THEN 'P1 - High value + repeated intent'
        WHEN value_tier = 1 THEN 'P1 - High value abandoned cart'
        WHEN cart_count >= 2 THEN 'P2 - Repeated cart intent'
        WHEN value_tier = 2 THEN 'P2 - Medium value abandoned cart'
        ELSE 'P3 - Low value reminder'
    END AS priority_segment,

    CASE
        WHEN value_tier = 1 THEN 'Limited-time discount or free shipping'
        WHEN cart_count >= 2 THEN 'Urgency-based reminder'
        WHEN value_tier = 2 THEN 'Small incentive or bundle'
        ELSE 'Soft reminder'
    END AS suggested_offer_type,

    CASE
        WHEN value_tier = 1 THEN 'Price objection / urgency'
        WHEN cart_count >= 2 THEN 'Strong purchase intent'
        WHEN value_tier = 2 THEN 'Consideration / comparison'
        ELSE 'Simple product reminder'
    END AS message_angle,

    CASE
        WHEN value_tier = 1 AND hours_since_cart <= 72 THEN 'Meta retargeting + email'
        WHEN value_tier = 1 THEN 'Email winback'
        WHEN cart_count >= 2 THEN 'Meta retargeting'
        ELSE 'Email reminder'
    END AS recommended_channel,

    CASE
        WHEN value_tier = 1 AND hours_since_cart <= 24 THEN 'Launch urgent cart recovery campaign'
        WHEN value_tier = 1 THEN 'Offer free shipping or limited discount'
        WHEN cart_count >= 2 THEN 'Use urgency-based reminder'
        WHEN value_tier = 2 THEN 'Test small incentive or bundle'
        ELSE 'Send soft product reminder'
    END AS campaign_action

INTO dbo.fact_recovery_action_queue
FROM scored_cart;
GO