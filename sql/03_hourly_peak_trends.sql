USE FoodDelivery2026;
GO

WITH HourlyOrders AS (
    SELECT
        DATEPART(HOUR, TRY_CONVERT(DATETIME2, Order_Time, 103)) AS order_hour,
        Order_Status,
        Delivery_Duration_Minutes
    FROM dbo.Order_Delivery
)
SELECT
    order_hour,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN Order_Status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN Order_Status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    CAST(
        100.0 * SUM(CASE WHEN Order_Status = 'Cancelled' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)
        AS DECIMAL(5, 2)
    ) AS cancellation_rate_pct,
    SUM(CASE WHEN Order_Status = 'Delivered' AND Delivery_Duration_Minutes > 40 THEN 1 ELSE 0 END) AS sla_breaches,
    CAST(
        100.0 * SUM(CASE WHEN Order_Status = 'Delivered' AND Delivery_Duration_Minutes > 40 THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN Order_Status = 'Delivered' THEN 1 ELSE 0 END), 0)
        AS DECIMAL(5, 2)
    ) AS sla_breach_pct_of_delivered
FROM HourlyOrders
GROUP BY order_hour
ORDER BY order_hour;