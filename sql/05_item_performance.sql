USE FoodDelivery2026;
GO

SELECT
    Item_Name,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN Order_Status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN Order_Status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    CAST(
        100.0 * SUM(CASE WHEN Order_Status = 'Cancelled' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)
        AS DECIMAL(5, 2)
    ) AS cancellation_rate_pct,
    CAST(
        SUM(CASE WHEN Order_Status = 'Delivered' THEN Total_Price ELSE 0 END)
        AS DECIMAL(12, 2)
    ) AS delivered_revenue,
    CAST(
        AVG(CASE WHEN Order_Status = 'Delivered' THEN Total_Price END)
        AS DECIMAL(8, 2)
    ) AS delivered_aov,
    CAST(
        100.0 * SUM(CASE WHEN Order_Status = 'Delivered' AND Delivery_Duration_Minutes > 40 THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN Order_Status = 'Delivered' THEN 1 ELSE 0 END), 0)
        AS DECIMAL(5, 2)
    ) AS sla_breach_pct
FROM dbo.Order_Delivery
GROUP BY Item_Name
ORDER BY delivered_revenue DESC;