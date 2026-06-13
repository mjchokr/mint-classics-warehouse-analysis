# Mint Classics Warehouse & Inventory Analysis

## Project Overview
This SQL project analyzes the Mint Classics relational database to evaluate warehouse performance, inventory levels, product sales, and stock-to-sales ratios. The main business objective is to determine whether the company can reduce storage costs by consolidating inventory or closing one warehouse without negatively affecting sales operations.

## Business Question
Can Mint Classics reduce or close one of its warehouses while still maintaining enough inventory to meet customer demand?

## Tools Used
- SQL
- MySQL Workbench
- Relational database analysis

## Tables Analyzed
The analysis focused mainly on:
- `warehouses`
- `products`
- `orders`
- `orderdetails`

These tables were used to connect inventory data with sales activity and warehouse capacity.

## Analysis Performed
The SQL queries were used to:
1. Review warehouse capacity usage.
2. Calculate total inventory stored in each warehouse.
3. Calculate sales revenue and units sold by warehouse.
4. Compare stock levels with sales demand using a stock-to-sales ratio.
5. Identify products with no sales activity.
6. Identify slow-moving products with high inventory compared to sales.
7. Compare product line performance across warehouses.
8. Rank warehouses for possible consolidation.

## Key Findings
- The East warehouse generated the highest sales revenue, so closing it would be risky.
- The South warehouse had the strongest inventory movement compared with its stock level.
- The West warehouse had the lowest capacity usage, making it a strong candidate for consolidation or reduction.
- Some products had high inventory levels compared with the number of units sold, which suggests overstocking.
- At least one product showed no sales activity, meaning it should be reviewed before purchasing or storing more units.

## Recommendation
Based on the analysis, Mint Classics should consider reducing or consolidating the West warehouse first because it has the lowest capacity usage and weaker sales performance compared with other warehouses. Before making a final decision, the company should transfer high-demand products to other warehouses and reduce stock levels for slow-moving or unsold products.

## Skills Demonstrated
- Writing SQL queries
- Joining multiple tables
- Using aggregate functions such as `SUM()`, `COUNT()`, and `ROUND()`
- Using `GROUP BY`, `ORDER BY`, `HAVING`, and `LEFT JOIN`
- Handling missing sales activity with `COALESCE()` and `NULLIF()`
- Translating SQL results into business recommendations
