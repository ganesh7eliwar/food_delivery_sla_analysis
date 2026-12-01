USE FoodDelivery2026;
GO

SELECT
    Driver_Availability,
    Payment_Method,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN Order_Status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    CAST(
        100.0 * SUM(CASE WHEN Order_Status = 'Cancelled' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)
        AS DECIMAL(5, 2)
    ) AS cancellation_rate_pct,
    CAST(
        100.0 * SUM(CASE WHEN Order_Status = 'Delivered' AND Delivery_Duration_Minutes > 40 THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN Order_Status = 'Delivered' THEN 1 ELSE 0 END), 0)
        AS DECIMAL(5, 2)
    ) AS sla_breach_pct,
    CAST(
        AVG(CASE WHEN Order_Status = 'Delivered' THEN CAST(Delivery_Duration_Minutes AS FLOAT) END)
        AS DECIMAL(5, 2)
    ) AS avg_delivered_mins
FROM dbo.Order_Delivery
GROUP BY Driver_Availability, Payment_Method
ORDER BY total_orders DESC;