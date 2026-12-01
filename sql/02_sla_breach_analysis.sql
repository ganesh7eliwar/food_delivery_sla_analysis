--SLA Breach Rate (> 40 Mins) on Delivered Orders

USE FoodDelivery2026;
GO

WITH DeliveredSLA AS (
    SELECT
        City,
        Traffic_Level,
        Driver_Vehicle,
        Delivery_Duration_Minutes,
        CASE WHEN Delivery_Duration_Minutes > 40 THEN 1 ELSE 0 END AS is_sla_breach
    FROM dbo.Order_Delivery
    WHERE Order_Status = 'Delivered'
)
SELECT
    City,
    Traffic_Level,
    COUNT(*) AS delivered_orders,
    SUM(is_sla_breach) AS sla_breaches,
    CAST(
        100.0 * SUM(is_sla_breach) / NULLIF(COUNT(*), 0)
        AS DECIMAL(5, 2)
    ) AS sla_breach_pct,
    CAST(AVG(CAST(Delivery_Duration_Minutes AS FLOAT)) AS DECIMAL(5, 2)) AS avg_duration_mins
FROM DeliveredSLA
GROUP BY City, Traffic_Level
ORDER BY sla_breach_pct DESC, delivered_orders DESC;