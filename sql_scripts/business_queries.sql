USE supply_chain_db;
-- Q1: Overall business snapshot
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(oi.order_profit_per_order) / SUM(oi.sales) * 100, 2) AS profit_margin_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id;

-- Q2: Top 10 products by total sales
SELECT
    p.product_name,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    SUM(oi.order_item_quantity) AS units_sold
FROM order_items oi
JOIN products p ON oi.product_card_id = p.product_card_id
GROUP BY p.product_name
ORDER BY total_sales DESC
LIMIT 10;

-- Q3: Profit margin by product category
SELECT
    p.category_name,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(SUM(oi.order_profit_per_order), 2) AS total_profit,
    ROUND(SUM(oi.order_profit_per_order) / SUM(oi.sales) * 100, 2) AS profit_margin_pct
FROM order_items oi
JOIN products p ON oi.product_card_id = p.product_card_id
GROUP BY p.category_name
ORDER BY total_profit DESC;

-- Q4: Sales by region
SELECT
    o.order_region,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_region
ORDER BY total_sales DESC;

-- Q5: Order status breakdown
SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS pct_of_total
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- Q6: Late delivery risk % by shipping mode
SELECT
    shipping_mode,
    COUNT(*) AS total_orders,
    SUM(late_delivery_risk) AS late_orders,
    ROUND(SUM(late_delivery_risk) * 100.0 / COUNT(*), 2) AS late_pct
FROM orders
GROUP BY shipping_mode
ORDER BY late_pct DESC;

-- Q7: Average shipping delay by region (real days minus scheduled days)
SELECT
    order_region,
    ROUND(AVG(days_for_shipping_real - days_for_shipment_scheduled), 2) AS avg_delay_days
FROM orders
GROUP BY order_region
ORDER BY avg_delay_days DESC;

-- Q8: Delivery status distribution
SELECT
    delivery_status,
    COUNT(*) AS order_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS pct_of_total
FROM orders
GROUP BY delivery_status
ORDER BY order_count DESC;

-- Q9: Which market has the worst late delivery risk?
SELECT
    market,
    COUNT(*) AS total_orders,
    ROUND(SUM(late_delivery_risk) * 100.0 / COUNT(*), 2) AS late_pct
FROM orders
GROUP BY market
ORDER BY late_pct DESC;

-- Q10: Shipping mode vs profit (does faster shipping cost more profit?)
SELECT
    o.shipping_mode,
    ROUND(AVG(oi.order_profit_per_order), 2) AS avg_profit_per_order,
    ROUND(SUM(oi.order_profit_per_order) / SUM(oi.sales) * 100, 2) AS profit_margin_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.shipping_mode
ORDER BY avg_profit_per_order DESC;


-- Q11 (CTE + Window Function): Rank customers by total spend
WITH customer_spend AS (
    SELECT
        c.customer_id,
        CONCAT(c.customer_fname, ' ', c.customer_lname) AS customer_name,
        ROUND(SUM(oi.sales), 2) AS total_spend
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_id, customer_name
)
SELECT
    customer_name,
    total_spend,
    RANK() OVER (ORDER BY total_spend DESC) AS spend_rank
FROM customer_spend
ORDER BY spend_rank
LIMIT 15;

-- Q12 (Window Function): Rank products within each category by sales
SELECT
    p.category_name,
    p.product_name,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    RANK() OVER (PARTITION BY p.category_name ORDER BY SUM(oi.sales) DESC) AS rank_in_category
FROM order_items oi
JOIN products p ON oi.product_card_id = p.product_card_id
GROUP BY p.category_name, p.product_name
ORDER BY p.category_name, rank_in_category
LIMIT 30;

-- Q13 (Subquery): Customers who spent above the overall average
SELECT
    c.customer_id,
    CONCAT(c.customer_fname, ' ', c.customer_lname) AS customer_name,
    ROUND(SUM(oi.sales), 2) AS total_spend
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, customer_name
HAVING SUM(oi.sales) > (
    SELECT AVG(customer_total) FROM (
        SELECT SUM(oi2.sales) AS customer_total
        FROM orders o2
        JOIN order_items oi2 ON o2.order_id = oi2.order_id
        GROUP BY o2.customer_id
    ) AS sub
)
ORDER BY total_spend DESC
LIMIT 15;

-- Q14 (Window Function): Monthly sales trend with running total
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
    ROUND(SUM(oi.sales), 2) AS monthly_sales,
    ROUND(SUM(SUM(oi.sales)) OVER (ORDER BY DATE_FORMAT(o.order_date, '%Y-%m')), 2) AS running_total_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY order_month
ORDER BY order_month;

-- Q15: Discount rate vs profit margin (does discounting hurt profit?)
SELECT
    CASE
        WHEN order_item_discount_rate = 0 THEN 'No Discount'
        WHEN order_item_discount_rate <= 0.1 THEN 'Low (0-10%)'
        WHEN order_item_discount_rate <= 0.2 THEN 'Medium (10-20%)'
        ELSE 'High (20%+)'
    END AS discount_band,
    COUNT(*) AS order_item_count,
    ROUND(AVG(order_profit_per_order), 2) AS avg_profit,
    ROUND(SUM(order_profit_per_order) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM order_items
GROUP BY discount_band
ORDER BY avg_profit DESC;