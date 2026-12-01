-- Order Volume, Cancellation Rate & Revenue by City & Payment Method

USE FoodDelivery2026;
GO

SELECT
    City,
    Payment_Method,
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
    ) AS delivered_revenue
FROM dbo.Order_Delivery
GROUP BY City, Payment_Method
ORDER BY delivered_revenue DESC;