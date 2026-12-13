# BlinkIT Sales Analysis — SQL Project

## Overview
A MySQL project analyzing BlinkIT grocery sales data through data inspection, standardization, data-quality checks, business KPIs, product analysis, outlet analysis, and advanced SQL.

## Tools
- MySQL
- MySQL Workbench
- SQL

## Dataset
The imported MySQL table is `blinkit_data`. The user's current dataset contains 7,060 records.

Fields used include item identifier, fat content, item type, item weight, item visibility, outlet identifier, outlet establishment year, outlet location type, outlet size, outlet type, sales, and rating.

## Workflow
1. Database setup and table inspection
2. Column-name standardization
3. Fat-content label standardization
4. Missing-value analysis
5. Duplicate item-outlet combination analysis
6. Creation of the `blinkit_cleaned` view
7. Overall KPI analysis
8. Product analysis by fat content, item type, visibility, and product
9. Outlet analysis by type, location tier, size, and establishment year
10. Advanced analysis using `CASE`, subqueries, CTEs, and `DENSE_RANK()`
11. Consolidated business performance summary

## SQL Skills Demonstrated
`SELECT`, `GROUP BY`, `HAVING`, `ORDER BY`, aggregate functions, `UPDATE`, `CASE`, NULL checks, duplicate analysis, views, subqueries, CTEs, window functions, ranking, and percentage calculations.

## How to Run
1. Import the CSV into MySQL Workbench as `blinkit_data` in the `blinkit_analysis` database.
2. Open `BlinkIT_Sales_Analysis.sql`.
3. Execute it section by section in order.
4. If the first column is already named `Item_Fat_Content`, skip the `ALTER TABLE` statement in Section 3.
5. Review the result sets and add your actual findings below.

## Data Quality Notes
- The fat-content update standardizes `reg` / `Regular` to `Regular` and `LF` / `Low Fat` to `Low Fat`.
- The duplicate query identifies repeated item-outlet combinations; it does not delete rows. A repeated combination is not automatically an erroneous duplicate.
- The NULL analysis checks SQL NULLs in selected columns only; it does not test every possible blank or invalid value.
- The visibility bands are analytical categories defined for this project, not official BlinkIT classifications.
- The user's reported NULL check returned zero missing values across the selected columns. Re-run the checks if the source table changes.

## Business Insights
Add findings here only after reviewing the actual query outputs. For example, document the highest-sales item category, best-performing outlet type, location-tier comparison, and sales contribution percentages using your measured results.

## Repository Structure
```text
BlinkIT-Sales-Analysis/
├── BlinkIT_Sales_Analysis.sql
└── README.md
```
