USE FoodDelivery2026;
GO

SELECT
    Driver_Vehicle,
    Traffic_Level,
    COUNT(*) AS delivered_orders,
    CAST(AVG(Delivery_Distance_km) AS DECIMAL(5, 2)) AS avg_distance_km,
    CAST(AVG(CAST(Delivery_Duration_Minutes AS FLOAT)) AS DECIMAL(5, 2)) AS avg_duration_mins,
    SUM(CASE WHEN Delivery_Duration_Minutes > 40 THEN 1 ELSE 0 END) AS sla_breaches,
    CAST(
        100.0 * SUM(CASE WHEN Delivery_Duration_Minutes > 40 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)
        AS DECIMAL(5, 2)
    ) AS sla_breach_pct
FROM dbo.Order_Delivery
WHERE Order_Status = 'Delivered'
GROUP BY Driver_Vehicle, Traffic_Level
ORDER BY sla_breach_pct DESC, delivered_orders DESC;