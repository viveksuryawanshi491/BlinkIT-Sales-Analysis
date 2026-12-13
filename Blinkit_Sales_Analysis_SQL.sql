#PROJECT: BlinkIT Sales Analysis


-- 1. DATABASE SETUP
CREATE DATABASE IF NOT EXISTS blinkit_analysis;
USE blinkit_analysis;

-- 2. DATASET OVERVIEW
SHOW TABLES;
DESCRIBE blinkit_data;

SELECT COUNT(*) AS total_records
FROM blinkit_data;

SELECT *
FROM blinkit_data
LIMIT 10;

-- 3. COLUMN NAME STANDARDIZATION
ALTER TABLE blinkit_data
RENAME COLUMN `ï»¿Item Fat Content` TO `Item_Fat_Content`;

SHOW COLUMNS FROM blinkit_data;

-- 4. FAT CONTENT STANDARDIZATION
SELECT Item_Fat_Content, COUNT(*) AS total_records
FROM blinkit_data
GROUP BY Item_Fat_Content
ORDER BY total_records DESC;

-- Standardize equivalent labels.
SET SQL_SAFE_UPDATES = 0;

UPDATE blinkit_data
SET Item_Fat_Content =
    CASE
        WHEN LOWER(TRIM(Item_Fat_Content)) IN ('reg', 'regular')
            THEN 'Regular'
        WHEN LOWER(TRIM(Item_Fat_Content)) IN ('lf', 'low fat')
            THEN 'Low Fat'
        ELSE Item_Fat_Content
    END;

SET SQL_SAFE_UPDATES = 1;

-- Verify standardized labels.
SELECT Item_Fat_Content, COUNT(*) AS total_records
FROM blinkit_data
GROUP BY Item_Fat_Content
ORDER BY total_records DESC;

-- 5. MISSING VALUE ANALYSIS
SELECT
    COUNT(*) AS total_records,
    SUM(`Item Weight` IS NULL) AS missing_item_weight,
    SUM(Item_Fat_Content IS NULL) AS missing_fat_content,
    SUM(`Item Type` IS NULL) AS missing_item_type,
    SUM(`Item Visibility` IS NULL) AS missing_item_visibility,
    SUM(`Sales` IS NULL) AS missing_sales,
    SUM(`Rating` IS NULL) AS missing_rating,
    SUM(`Outlet Size` IS NULL) AS missing_outlet_size
FROM blinkit_data;

-- 6. DUPLICATE ANALYSIS
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT `Item Identifier`, `Outlet Identifier`)
        AS unique_item_outlet_pairs
FROM blinkit_data;

SELECT
    `Item Identifier`,
    `Outlet Identifier`,
    COUNT(*) AS duplicate_count
FROM blinkit_data
GROUP BY `Item Identifier`, `Outlet Identifier`
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- 7. CREATE CLEANED ANALYTICAL VIEW
CREATE OR REPLACE VIEW blinkit_cleaned AS
SELECT
    `Item Identifier`,
    Item_Fat_Content,
    `Item Type`,
    `Outlet Establishment Year`,
    `Outlet Identifier`,
    `Outlet Location Type`,
    `Outlet Size`,
    `Outlet Type`,
    `Item Visibility`,
    `Item Weight`,
    Sales,
    Rating
FROM blinkit_data;

SELECT *
FROM blinkit_cleaned
LIMIT 10;

-- 8. OVERALL BUSINESS KPIs
SELECT
    COUNT(*) AS total_records,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales,
    ROUND(AVG(Rating), 2) AS average_rating
FROM blinkit_cleaned;

-- 9. PRODUCT ANALYSIS

-- 9.1 Sales by fat content.
SELECT
    Item_Fat_Content,
    COUNT(*) AS total_items,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales
FROM blinkit_cleaned
GROUP BY Item_Fat_Content
ORDER BY total_sales DESC;

-- 9.2 Sales by item type.
SELECT
    `Item Type`,
    COUNT(*) AS total_items,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales
FROM blinkit_cleaned
GROUP BY `Item Type`
ORDER BY total_sales DESC;

-- 9.3 Top five item categories using a CTE.
WITH category_sales AS (
    SELECT
        `Item Type`,
        COUNT(*) AS total_items,
        ROUND(SUM(Sales), 2) AS total_sales,
        ROUND(AVG(Sales), 2) AS average_sales
    FROM blinkit_cleaned
    GROUP BY `Item Type`
)
SELECT *
FROM category_sales
ORDER BY total_sales DESC
LIMIT 5;

-- 9.4 Top 10 products by total sales across outlets.
SELECT
    `Item Identifier`,
    `Item Type`,
    COUNT(*) AS outlet_count,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales,
    ROUND(AVG(Rating), 2) AS average_rating
FROM blinkit_cleaned
GROUP BY `Item Identifier`, `Item Type`
ORDER BY total_sales DESC
LIMIT 10;

-- 9.5 Sales by item visibility category.
SELECT
    CASE
        WHEN `Item Visibility` = 0 THEN 'Zero Visibility'
        WHEN `Item Visibility` < 0.05 THEN 'Low Visibility'
        WHEN `Item Visibility` < 0.15 THEN 'Medium Visibility'
        ELSE 'High Visibility'
    END AS visibility_category,
    COUNT(*) AS total_items,
    ROUND(AVG(`Item Visibility`), 4) AS average_visibility,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales
FROM blinkit_cleaned
GROUP BY visibility_category
ORDER BY average_visibility;

-- 10. OUTLET ANALYSIS

-- 10.1 Sales by outlet type.
SELECT
    `Outlet Type`,
    COUNT(*) AS total_records,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales,
    ROUND(AVG(Rating), 2) AS average_rating
FROM blinkit_cleaned
GROUP BY `Outlet Type`
ORDER BY total_sales DESC;

-- 10.2 Sales by outlet location tier.
SELECT
    `Outlet Location Type`,
    COUNT(*) AS total_records,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales
FROM blinkit_cleaned
GROUP BY `Outlet Location Type`
ORDER BY total_sales DESC;

-- 10.3 Sales by outlet size.
SELECT
    `Outlet Size`,
    COUNT(*) AS total_records,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales,
    ROUND(AVG(Rating), 2) AS average_rating
FROM blinkit_cleaned
GROUP BY `Outlet Size`
ORDER BY total_sales DESC;

-- 10.4 Sales by outlet establishment year.
SELECT
    `Outlet Establishment Year`,
    COUNT(*) AS total_records,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales
FROM blinkit_cleaned
GROUP BY `Outlet Establishment Year`
ORDER BY `Outlet Establishment Year`;

-- 10.5 Outlet type contribution to overall sales.
SELECT
    `Outlet Type`,
    ROUND(SUM(Sales), 2) AS outlet_sales,
    ROUND(
        SUM(Sales) * 100.0 /
        (SELECT SUM(Sales) FROM blinkit_cleaned),
        2
    ) AS sales_percentage
FROM blinkit_cleaned
GROUP BY `Outlet Type`
ORDER BY sales_percentage DESC;

-- 10.6 Rank outlet types by total sales.
SELECT
    `Outlet Type`,
    ROUND(SUM(Sales), 2) AS total_sales,
    DENSE_RANK() OVER (ORDER BY SUM(Sales) DESC) AS sales_rank
FROM blinkit_cleaned
GROUP BY `Outlet Type`
ORDER BY sales_rank;

-- 11. ADVANCED SALES ANALYSIS
SELECT
    CASE
        WHEN Sales >= (SELECT AVG(Sales) FROM blinkit_cleaned)
            THEN 'Above Average'
        ELSE 'Below Average'
    END AS sales_category,
    COUNT(*) AS total_records,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales
FROM blinkit_cleaned
GROUP BY sales_category
ORDER BY total_sales DESC;

-- 12. FINAL BUSINESS PERFORMANCE SUMMARY
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT `Item Identifier`) AS unique_products,
    COUNT(DISTINCT `Outlet Identifier`) AS total_outlets,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(AVG(Sales), 2) AS average_sales,
    ROUND(AVG(Rating), 2) AS average_rating,
    ROUND(AVG(`Item Visibility`), 4) AS average_visibility,
    ROUND(AVG(`Item Weight`), 2) AS average_item_weight
FROM blinkit_cleaned;


#END OF PROJECT

