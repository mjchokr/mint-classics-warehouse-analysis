/*
Mint Classics Warehouse & Inventory Analysis
Author: [Your Name]
Purpose: Analyze warehouse capacity, product inventory, and sales performance to recommend whether Mint Classics can consolidate or close a warehouse.

Note: Sales queries below exclude cancelled orders so the analysis focuses on fulfilled/active business demand.
*/

USE mintclassics;

-- 1. Confirm the tables in the database
SHOW TABLES;

-- 2. Review warehouse capacity usage
SELECT
    warehouseCode,
    warehouseName,
    warehousePctCap AS capacity_used_percent
FROM warehouses
ORDER BY CAST(warehousePctCap AS UNSIGNED) DESC;

-- 3. Inventory stored in each warehouse
SELECT
    w.warehouseCode,
    w.warehouseName,
    w.warehousePctCap AS capacity_used_percent,
    COUNT(p.productCode) AS number_of_products,
    SUM(p.quantityInStock) AS total_inventory_units
FROM warehouses AS w
JOIN products AS p
    ON w.warehouseCode = p.warehouseCode
GROUP BY
    w.warehouseCode,
    w.warehouseName,
    w.warehousePctCap
ORDER BY total_inventory_units DESC;

-- 4. Sales performance by warehouse, excluding cancelled orders
SELECT
    w.warehouseCode,
    w.warehouseName,
    SUM(od.quantityOrdered) AS total_units_sold,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_sales_revenue
FROM warehouses AS w
JOIN products AS p
    ON w.warehouseCode = p.warehouseCode
JOIN orderdetails AS od
    ON p.productCode = od.productCode
JOIN orders AS o
    ON od.orderNumber = o.orderNumber
WHERE o.status <> 'Cancelled'
GROUP BY
    w.warehouseCode,
    w.warehouseName
ORDER BY total_sales_revenue DESC;

-- 5. Compare inventory with sales demand by warehouse
SELECT
    w.warehouseCode,
    w.warehouseName,
    w.warehousePctCap AS capacity_used_percent,
    COUNT(DISTINCT p.productCode) AS number_of_products,
    SUM(p.quantityInStock) AS total_inventory_units,
    SUM(od.quantityOrdered) AS total_units_sold,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_sales_revenue,
    ROUND(SUM(p.quantityInStock) / NULLIF(SUM(od.quantityOrdered), 0), 2) AS stock_to_sales_ratio
FROM warehouses AS w
JOIN products AS p
    ON w.warehouseCode = p.warehouseCode
JOIN orderdetails AS od
    ON p.productCode = od.productCode
JOIN orders AS o
    ON od.orderNumber = o.orderNumber
WHERE o.status <> 'Cancelled'
GROUP BY
    w.warehouseCode,
    w.warehouseName,
    w.warehousePctCap
ORDER BY stock_to_sales_ratio DESC;

-- 6. Find products with no sales activity
SELECT
    p.productCode,
    p.productName,
    p.productLine,
    w.warehouseName,
    p.quantityInStock,
    COALESCE(SUM(od.quantityOrdered), 0) AS total_units_sold
FROM products AS p
JOIN warehouses AS w
    ON p.warehouseCode = w.warehouseCode
LEFT JOIN orderdetails AS od
    ON p.productCode = od.productCode
LEFT JOIN orders AS o
    ON od.orderNumber = o.orderNumber
    AND o.status <> 'Cancelled'
GROUP BY
    p.productCode,
    p.productName,
    p.productLine,
    w.warehouseName,
    p.quantityInStock
HAVING total_units_sold = 0
ORDER BY p.quantityInStock DESC;

-- 7. Find slow-moving products with high inventory compared to sales
SELECT
    p.productCode,
    p.productName,
    p.productLine,
    w.warehouseName,
    p.quantityInStock,
    COALESCE(SUM(od.quantityOrdered), 0) AS total_units_sold,
    ROUND(p.quantityInStock / NULLIF(COALESCE(SUM(od.quantityOrdered), 0), 0), 2) AS stock_to_sales_ratio
FROM products AS p
JOIN warehouses AS w
    ON p.warehouseCode = w.warehouseCode
LEFT JOIN orderdetails AS od
    ON p.productCode = od.productCode
LEFT JOIN orders AS o
    ON od.orderNumber = o.orderNumber
    AND o.status <> 'Cancelled'
GROUP BY
    p.productCode,
    p.productName,
    p.productLine,
    w.warehouseName,
    p.quantityInStock
HAVING total_units_sold > 0
ORDER BY stock_to_sales_ratio DESC
LIMIT 20;

-- 8. Product line performance by warehouse
SELECT
    w.warehouseName,
    p.productLine,
    COUNT(DISTINCT p.productCode) AS number_of_products,
    SUM(p.quantityInStock) AS total_inventory_units,
    COALESCE(SUM(od.quantityOrdered), 0) AS total_units_sold,
    ROUND(COALESCE(SUM(od.quantityOrdered * od.priceEach), 0), 2) AS total_sales_revenue
FROM warehouses AS w
JOIN products AS p
    ON w.warehouseCode = p.warehouseCode
LEFT JOIN orderdetails AS od
    ON p.productCode = od.productCode
LEFT JOIN orders AS o
    ON od.orderNumber = o.orderNumber
    AND o.status <> 'Cancelled'
GROUP BY
    w.warehouseName,
    p.productLine
ORDER BY
    w.warehouseName,
    total_sales_revenue DESC;

-- 9. Final ranking of warehouses for consolidation review
SELECT
    w.warehouseCode,
    w.warehouseName,
    w.warehousePctCap AS capacity_used_percent,
    SUM(p.quantityInStock) AS total_inventory_units,
    COALESCE(SUM(od.quantityOrdered), 0) AS total_units_sold,
    ROUND(COALESCE(SUM(od.quantityOrdered * od.priceEach), 0), 2) AS total_sales_revenue,
    ROUND(SUM(p.quantityInStock) / NULLIF(COALESCE(SUM(od.quantityOrdered), 0), 0), 2) AS stock_to_sales_ratio
FROM warehouses AS w
JOIN products AS p
    ON w.warehouseCode = p.warehouseCode
LEFT JOIN orderdetails AS od
    ON p.productCode = od.productCode
LEFT JOIN orders AS o
    ON od.orderNumber = o.orderNumber
    AND o.status <> 'Cancelled'
GROUP BY
    w.warehouseCode,
    w.warehouseName,
    w.warehousePctCap
ORDER BY
    CAST(w.warehousePctCap AS UNSIGNED) ASC,
    total_sales_revenue ASC;
