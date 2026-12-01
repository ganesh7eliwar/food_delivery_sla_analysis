# Food Delivery Operations & SLA Bottleneck Analysis

An end-to-end operational analytics project analyzing **100,002 food delivery orders** across 7 Egyptian cities (June 1–16, 2025) using **SQL Server (T-SQL)**, **Python (Pandas/NumPy)**, and **Power BI**.

## Business Problem & Objectives
Food delivery operations depend on balancing fast fulfillment with low order cancellations. Using a **40-minute delivery SLA target**, this project investigates:
1. Order volume, revenue, and cancellation rates across cities, payment methods, and menu items.
2. SLA breach rates (`> 40` minutes) across cities, traffic levels, vehicle types, and hours of the day.
3. Statistical distributions and correlations to separate real operational drivers from uniform/flat patterns.

---

## Tech Stack & Architecture
* **Database & SQL Modeling:** Microsoft SQL Server (SSMS), T-SQL (`CTEs`, `CASE` aggregations, `ROW_NUMBER()` deduplication, star-schema transformation).
* **Data Auditing & Statistical EDA:** Python (`Pandas`, `NumPy`) for data quality verification, percentiles (`P50`, `P90`, `P95`), skewness, and correlation analysis.
* **Business Intelligence:** Power BI Desktop (1-to-Many Star Schema with `fact_orders`, `dim_drivers`, `dim_restaurants`, `dim_users`, and explicit DAX measures).

---

## Data Model (Star Schema)
Raw transactional data (`100,002` rows, `23` columns) was normalized into a clean star schema in SQL Server and modeled in Power BI with single-direction `1:*` relationships:
* **`fact_orders` (100,002 rows):** Order-level metrics (`Order_ID`, `Order_Time`, `Delivery_Duration_Minutes`, `Total_Price`, `Order_Status`, `Item_Name`, `Traffic_Level`, `Payment_Method`, `primary_vehicle`).
* **`dim_drivers` (500 rows):** Driver-level performance (`Driver_ID`, `primary_vehicle`, `primary_availability_status`, `completion_rate_pct`, `avg_delivery_mins`, `speed_tier`).
* **`dim_restaurants` (1,000 rows):** Restaurant-level metrics (`Restaurant_ID`, `City`, `top_ordered_item`, `delivered_revenue`, `revenue_tier`).
* **`dim_users` (9,000 rows):** Customer order behavior (`User_ID`, `preferred_payment_method`, `total_orders`, `total_delivered_spend`, `order_frequency_segment`).

---

## Key Metrics & Analytical Findings

| Metric | Value | Scope / Analytical Note |
| :--- | :--- | :--- |
| **Total Orders** | `100,002` | `85,199` Delivered (`85.20%`), `9,812` Cancelled (`9.81%`), `4,991` In Transit (`4.99%`) |
| **Delivered Revenue** | `$22.92M` (`22,917,615.13`) | Restricted strictly to `Delivered` orders |
| **Avg / Median Order Value** | `$268.99` / `$233.43` | Right-skewed (`skew = +0.775`); median better reflects a typical order |
| **Avg / Median Delivery Time** | `37.55` min / `38.00` min | Symmetric distribution (`15–60` min); `P90 = 51.00` min |
| **SLA Breach Rate (`> 40` min)** | `40.44%` (`34,456` orders) | Evaluated across `85,199` completed deliveries |

### What the Data Reveals
* **Uniform Distribution Across Operational Segments:** Order volumes, cancellation rates (`~8.65%–10.79%`), and SLA breach rates (`~39.2%–42.2%`) stay remarkably consistent across all 7 cities (`Mansoura` at `41.21%` to `Cairo` at `39.92%`), traffic levels, vehicle types, and hours of the day (`0–23`).
* **Distance vs. Delivery Duration (`r = -0.0002`):** Linear correlation between `Delivery_Distance_km` and `Delivery_Duration_Minutes` is virtually zero, indicating that delivery duration in this dataset is driven by uniform baseline variance rather than distance or traffic congestion.
* **Order Quantity Drives Order Value (`r = +0.7417`):** `Quantity` (`1–5` items) strongly correlates with `Total_Price`, while positive price skewness (`+0.775`) makes median order value (`$233.43`) an essential companion to the mean.
* **Data Limitations & Next Steps:** Because restaurant preparation time, weather conditions, and cancellation reason codes are not captured in the source log, operational recommendations focus on instrumenting prep-time timestamps and tightening dispatch buffers around the `38–40` minute threshold where high order density sits.

---

## Dashboard Preview
![Food Delivery Operations & SLA Analysis Dashboard](visuals/final_report_view.png)

---

## Repository Structure
```text
01_food_delivery_sla_analysis/
├── sql/
│   ├── 01_city_payment_kpis.sql
│   ├── 02_sla_breach_analysis.sql
│   ├── 03_hourly_peak_trends.sql
│   ├── 04_distance_vehicle_traffic.sql
│   ├── 05_item_performance.sql
│   ├── 06_availability_payment_kpis.sql
│   └── 07_star_schema_build.sql
├── notebooks/
│   └── 01_eda_and_stats.ipynb
├── powerbi/
│   └── food_delivery_sla_dashboard.pbix
├── visuals/
│   └── final_report_view.png
└── README.md
