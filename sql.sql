CREATE DATABASE supply_chain_db;
USE supply_chain_db;

select * from products;
select * from suppliers;
select * from warehouses;
select * from inventory;
select * from purchase_orders;
select * from sales_orders;
select * from returns;


-- products

DESCRIBE products;

-- Check product ID uniqueness  
SELECT
    COUNT(*) AS total_records,   -- 80
    COUNT(product_id) AS non_null_ids,   -- 80
    COUNT(DISTINCT product_id) AS unique_ids  -- 80
FROM products;

-- Add PRIMARY KEY to Products
alter table products
modify product_id varchar(20) NOT NULL,
add primary key (product_id);

DESCRIBE products; -- check pk and datatype 

-- suppliers;
DESCRIBE suppliers;
SELECT
    COUNT(*) AS total_records,
    COUNT(supplier_id) AS non_null_ids,
    COUNT(DISTINCT supplier_id) AS unique_ids
FROM suppliers;

alter table suppliers
modify supplier_id varchar(20) NOT NULL,
add primary key (supplier_id);

DESCRIBE suppliers;


-- 
DESCRIBE warehouses;

SELECT
    COUNT(*) AS total_records,
    COUNT(warehouse_id) AS non_null_ids,
    COUNT(DISTINCT warehouse_id) AS unique_ids
FROM warehouses;

ALTER TABLE warehouses
MODIFY warehouse_id VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (warehouse_id);

DESCRIBE warehouses;


-- inventory;
DESCRIBE inventory;
SELECT
    COUNT(*) AS total_records,
    COUNT(inventory_id) AS non_null_ids,
    COUNT(DISTINCT inventory_id) AS unique_ids
FROM inventory;

ALTER TABLE inventory
MODIFY inventory_id VARCHAR(30) NOT NULL,
ADD PRIMARY KEY (inventory_id);

DESCRIBE inventory;

-- we must check whether every inventory record refers to an existing product and warehouse.
-- Validate Inventory relationships
SELECT COUNT(*) AS invalid_product_ids
FROM inventory i
LEFT JOIN products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Validate Warehouse IDs
SELECT COUNT(*) AS invalid_warehouse_ids
FROM inventory i
LEFT JOIN warehouses w
    ON i.warehouse_id = w.warehouse_id
WHERE w.warehouse_id IS NULL;

-- change datatype of foreign keys
ALTER TABLE inventory
MODIFY product_id VARCHAR(20) NULL,
MODIFY warehouse_id VARCHAR(20) NULL;

# Add foreign keys to Inventory
alter table inventory
add constraint fk_inventory_product
foreign key (product_id)
references products(product_id); 

ALTER TABLE inventory
ADD CONSTRAINT fk_inventory_warehouse
FOREIGN KEY (warehouse_id)
REFERENCES warehouses(warehouse_id);


-- purchase_orders
DESCRIBE purchase_orders;
SELECT
    COUNT(*) AS total_records,
    COUNT(po_id) AS non_null_ids,
    COUNT(DISTINCT po_id) AS unique_ids
FROM purchase_orders;

-- po_id as the Primary Key
ALTER TABLE purchase_orders
MODIFY po_id VARCHAR(20) NOT NULL,
ADD PRIMARY KEY (po_id);

SELECT COUNT(*) AS invalid_product_ids
FROM purchase_orders p
LEFT JOIN products pr
    ON p.product_id = pr.product_id
WHERE p.product_id IS NOT NULL
  AND pr.product_id IS NULL;
  
SELECT COUNT(*) AS invalid_supplier_ids
FROM purchase_orders p
LEFT JOIN suppliers s
    ON p.supplier_id = s.supplier_id
WHERE p.supplier_id IS NOT NULL
  AND s.supplier_id IS NULL;
  
 SELECT COUNT(*) AS invalid_warehouse_ids
FROM purchase_orders p
LEFT JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
WHERE p.warehouse_id IS NOT NULL
  AND w.warehouse_id IS NULL; 

-- we need to change them to match their parent tables before adding foreign keys.
ALTER TABLE purchase_orders
MODIFY product_id VARCHAR(20) NULL,
MODIFY supplier_id VARCHAR(20) NULL,
MODIFY warehouse_id VARCHAR(20) NULL;

-- Add the Product Foreign Key
ALTER TABLE purchase_orders
ADD CONSTRAINT fk_po_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);

-- Supplier Foreign Key
ALTER TABLE purchase_orders
ADD CONSTRAINT fk_po_supplier
FOREIGN KEY (supplier_id)
REFERENCES suppliers(supplier_id);

-- Add the product Foreign Key.
ALTER TABLE purchase_orders
ADD CONSTRAINT fk_po_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);

-- Add the Warehouse Foreign Key.
ALTER TABLE purchase_orders
ADD CONSTRAINT fk_po_warehouse
FOREIGN KEY (warehouse_id)
REFERENCES warehouses(warehouse_id);

DESCRIBE purchase_orders;

-- sales_orders;
DESCRIBE sales_orders;

SELECT
    COUNT(*) AS total_records,
    COUNT(order_id) AS non_null_ids,
    COUNT(DISTINCT order_id) AS unique_ids
FROM sales_orders;

ALTER TABLE sales_orders
MODIFY order_id VARCHAR(30) NOT NULL,
ADD PRIMARY KEY (order_id);

SELECT COUNT(*) AS invalid_product_ids
FROM sales_orders so
LEFT JOIN products p
    ON so.product_id = p.product_id
WHERE so.product_id IS NOT NULL
  AND p.product_id IS NULL;

ALTER TABLE sales_orders
MODIFY product_id VARCHAR(20) NULL,
MODIFY warehouse_id VARCHAR(20) NULL;

ALTER TABLE sales_orders
MODIFY customer_id VARCHAR(20) NULL;

ALTER TABLE sales_orders
ADD CONSTRAINT fk_sales_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);

ALTER TABLE sales_orders
ADD CONSTRAINT fk_sales_warehouse
FOREIGN KEY (warehouse_id)
REFERENCES warehouses(warehouse_id);

DESCRIBE sales_orders;


-- retuens
DESCRIBE returns;

SELECT
    COUNT(*) AS total_records,
    COUNT(return_id) AS non_null_ids,
    COUNT(DISTINCT return_id) AS unique_ids
FROM returns;

-- set primary key
ALTER TABLE returns
MODIFY return_id VARCHAR(30) NOT NULL,
ADD PRIMARY KEY (return_id);

-- Check order_id
SELECT COUNT(*) AS invalid_order_ids
FROM returns r
LEFT JOIN sales_orders so
    ON r.order_id = so.order_id
WHERE r.order_id IS NOT NULL
  AND so.order_id IS NULL;

-- check product.
SELECT COUNT(*) AS invalid_product_ids
FROM returns r
LEFT JOIN products p
    ON r.product_id = p.product_id
WHERE r.product_id IS NOT NULL
  AND p.product_id IS NULL;
  
# modify datatype of foreign key
ALTER TABLE returns
MODIFY order_id VARCHAR(30) NULL,
MODIFY product_id VARCHAR(20) NULL;

# add 1st foreign key
ALTER TABLE returns
ADD CONSTRAINT fk_returns_order
FOREIGN KEY (order_id)
REFERENCES sales_orders(order_id);

# add 2nd foreign key
ALTER TABLE returns
ADD CONSTRAINT fk_returns_product
FOREIGN KEY (product_id)
REFERENCES products(product_id);

DESCRIBE returns;

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'supply_chain_db'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;

-- Verify primary keys ,Let's check the primary keys of all seven tables.
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'supply_chain_db'
AND CONSTRAINT_NAME = 'PRIMARY'
ORDER BY TABLE_NAME;

-- Supply Chain & Inventory Management Analytics
-- Q1. What is the overall inventory health of the company?
SELECT
    COUNT(*) AS total_inventory_records,
    SUM(stock_on_hand) AS total_stock_units,
    SUM(CASE
        WHEN stock_on_hand = 0 THEN 1
        ELSE 0
    END) AS out_of_stock_records,
    SUM(CASE
        WHEN stock_on_hand <= reorder_point THEN 1
        ELSE 0
    END) AS records_at_or_below_reorder
FROM inventory;

-- - The company has 5.43 million units recorded in inventory.
-- - 7 inventory records have zero stock.
-- - 525 records are at or below their reorder point and may need replenishment.
-- - These are inventory records, not necessarily 525 distinct products

-- Q2. Which warehouses have the highest inventory and replenishment requirements?
SELECT
    warehouse_id,
    COUNT(*) AS total_records,
    SUM(stock_on_hand) AS total_stock,
    SUM(CASE
        WHEN stock_on_hand = 0 THEN 1
        ELSE 0
    END) AS out_of_stock,
    SUM(CASE
        WHEN stock_on_hand <= reorder_point THEN 1
        ELSE 0
    END) AS reorder_required
FROM inventory
GROUP BY warehouse_id
ORDER BY reorder_required DESC;
-- 1. WH03 needs the most attention: 119 records require replenishment.
-- 2. WH04 is also a priority: It has 3 out-of-stock records and 111 reorder-required records.
-- 3. WH05: Has 115 records requiring replenishment.
-- 4. WH01 has the highest stock: 1,251,346 units and the lowest reorder requirement.

-- Q3.Top 10 products requiring replenishment
DESCRIBE products;

SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(i.stock_on_hand) AS total_stock,
    SUM(CASE
        WHEN i.stock_on_hand <= i.reorder_point THEN 1
        ELSE 0
    END) AS reorder_required,
    SUM(CASE
        WHEN i.stock_on_hand = 0 THEN 1
        ELSE 0
    END) AS out_of_stock
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY reorder_required DESC
LIMIT 10;
-- 1. Haircare Item 60 has the highest number of reorder-required records (15).
-- 2. Kids Item 29 needs urgent attention because 2 records are completely out of stock.
-- 3. Apparel appears multiple times among the top 10 products.
-- 4. Home & Kitchen also has several products requiring replenishment.

-- Which product categories hold the highest inventory value?
-- Management wants to know how much money is tied up in inventory.
SELECT
    p.category,
    SUM(i.stock_on_hand) AS total_stock,
    ROUND(
        SUM(i.stock_on_hand * p.unit_cost), 2
    ) AS inventory_value
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
GROUP BY p.category
ORDER BY inventory_value DESC;

-- Inventory Value = Stock on Hand × Unit Cost.

-- Q Which suppliers have the best reliability and shortest lead time?
SELECT
    supplier_id,
    AVG(reliability_score) AS avg_reliability,
    AVG(lead_time_days) AS avg_lead_time
FROM suppliers
GROUP BY supplier_id
ORDER BY avg_reliability DESC;
-- 1. SUP005: Highest reliability (98%), but its average lead time is 26 days.
-- 2. SUP006: Strong combination of 94% reliability and 22-day lead time.
-- 3. SUP012: Fastest supplier at 7 days, with 83% reliability.
-- 4. SUP004: Needs review because it has a 37-day lead time and 71% reliability.
-- 5. SUP010: Lowest reliability at 57%.

-- Which suppliers have the most delayed purchase orders?
-- Supplier-wise delayed and on-time deliveries
DESCRIBE purchase_orders;
-- We've to identified an important supplier delivery issue.
SELECT
    supplier_id,
    COUNT(*) AS total_valid_deliveries,
    SUM(CASE
        WHEN delay_days > 0 THEN 1
        ELSE 0
    END) AS delayed_orders,
    SUM(CASE
        WHEN delay_days <= 0 THEN 1
        ELSE 0
    END) AS on_time_orders,
    ROUND(AVG(delay_days), 2) AS avg_delay_days
FROM purchase_orders
WHERE valid_delivery_date = 1
AND supplier_id IS NOT NULL
GROUP BY supplier_id
ORDER BY delayed_orders DESC;

-- ROUND() is a function that rounds a number to a specified number of decimal places like 2 at last.

-- Which suppliers have the highest delay percentage?
SELECT
    supplier_id,
    COUNT(delay_days) AS valid_delay_records,
    SUM(CASE
        WHEN delay_days > 0 THEN 1
        ELSE 0
    END) AS delayed_orders,
    ROUND(
        100.0 * SUM(CASE
            WHEN delay_days > 0 THEN 1
            ELSE 0
        END) / COUNT(delay_days), 2
    ) AS delay_percentage,
    ROUND(
        AVG(CASE
            WHEN delay_days > 0 THEN delay_days
        END), 2
    ) AS avg_delay_when_late
FROM purchase_orders
WHERE valid_delivery_date = 1
AND supplier_id IS NOT NULL
GROUP BY supplier_id
ORDER BY delay_percentage DESC;

-- What is the current purchase order status distribution?
SELECT
    status_clean,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM purchase_orders),
        2
    ) AS percentage
FROM purchase_orders
GROUP BY status_clean
ORDER BY total_orders DESC;

-- Which suppliers have the highest purchase order fulfillment rate?
SELECT
    supplier_id,
    SUM(quantity_ordered) AS total_ordered,
    SUM(COALESCE(quantity_received, 0))
        AS total_received,
    ROUND(
        SUM(COALESCE(quantity_received, 0)) * 100.0 /
        NULLIF(SUM(quantity_ordered), 0),
        2
    ) AS fulfillment_percentage
FROM purchase_orders
WHERE supplier_id IS NOT NULL
GROUP BY supplier_id
ORDER BY fulfillment_percentage DESC;

-- How many units are still outstanding with each supplier?
SELECT
    supplier_id,
    SUM(quantity_ordered) AS total_ordered,
    SUM(COALESCE(quantity_received, 0))
        AS total_received,
    SUM(quantity_ordered)
        - SUM(COALESCE(quantity_received, 0))
        AS outstanding_quantity
FROM purchase_orders
WHERE supplier_id IS NOT NULL
GROUP BY supplier_id
ORDER BY outstanding_quantity DESC;

-- Which products have the highest outstanding purchase quantities?
SELECT
    p.product_id,
    p.product_name,
    p.category,

    SUM(po.quantity_ordered) AS total_ordered,
    SUM(COALESCE(po.quantity_received, 0))
        AS total_received,
    SUM(po.quantity_ordered)
        - SUM(COALESCE(po.quantity_received, 0))
        AS outstanding_quantity
FROM purchase_orders po
JOIN products p
    ON po.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY outstanding_quantity DESC
LIMIT 10;

-- Which product categories have the highest product returns?
SELECT
    p.category,
    COUNT(r.return_id) AS total_return_records,
    SUM(r.quantity) AS total_returned_quantity
FROM returns r
JOIN products p
    ON r.product_id = p.product_id
GROUP BY p.category
ORDER BY total_returned_quantity DESC;

-- What are the most common reasons for product returns?
SELECT
    COALESCE(reason, 'Missing Reason') AS return_reason,
    COUNT(*) AS total_return_records,
    SUM(quantity) AS total_returned_quantity
FROM returns
GROUP BY reason
ORDER BY total_returned_quantity DESC;

-- Which products have the highest return quantities?
SELECT
    p.product_id,
    p.product_name,
    p.category,
    COUNT(r.return_id) AS return_records,
    SUM(r.quantity) AS total_returned_quantity
FROM returns r
JOIN products p
    ON r.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_returned_quantity DESC
LIMIT 10;

-- What percentage of sold quantity is returned for each product category?
SELECT
    p.category,
    SUM(s.quantity) AS total_sold_quantity,
    COALESCE(SUM(r.returned_qty), 0) AS total_returned_quantity,
    ROUND(
        COALESCE(SUM(r.returned_qty), 0) * 100.0 /
        NULLIF(SUM(s.quantity), 0),
        2
    ) AS return_percentage
FROM sales_orders s
JOIN products p
    ON s.product_id = p.product_id
LEFT JOIN (
    SELECT
        order_id,
        product_id,
        SUM(quantity) AS returned_qty
    FROM returns
    GROUP BY order_id, product_id
) r
    ON s.order_id = r.order_id
    AND s.product_id = r.product_id
GROUP BY p.category
ORDER BY return_percentage DESC;

-- Return Rate =
-- Returned Quantity*100/ Sold Quantity 

-- How do monthly sales quantities change over time?
-- This analysis helps management understand sales trends and identify seasonal demand patterns.
SELECT
    YEAR(order_date) AS sales_year,
    MONTH(order_date) AS sales_month,
    COUNT(order_id) AS total_orders,
    SUM(quantity) AS total_sold_quantity
FROM sales_orders
WHERE order_date IS NOT NULL
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY
    sales_year,
    sales_month;

-- Which products generate the highest sales volume?
-- Now let's identify the top 10 best-selling products. This helps the company prioritize fast-moving products during inventory planning.

SELECT
    p.product_id,
    p.product_name,
    p.category,
    COUNT(s.order_id) AS total_orders,
    SUM(s.quantity) AS total_sold_quantity
FROM sales_orders s
JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_sold_quantity DESC
LIMIT 10;

-- Which products generate the highest sales revenue?
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(s.quantity) AS total_sold_quantity,
    ROUND(SUM(s.quantity * p.unit_price), 2)
        AS total_revenue
FROM sales_orders s
JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_revenue DESC
LIMIT 10;

-- Which products generate the highest profit?
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(s.quantity) AS total_sold_quantity,
    ROUND(
        SUM(s.quantity * p.unit_price), 2
    ) AS total_revenue,
    ROUND(
        SUM(s.quantity * (p.unit_price - p.unit_cost)), 2
    ) AS total_profit
FROM sales_orders s
JOIN products p
    ON s.product_id = p.product_id
WHERE p.unit_cost IS NOT NULL
AND p.unit_price IS NOT NULL
GROUP BY p.product_id,p.product_name,p.category
ORDER BY total_profit DESC
LIMIT 10;

-- Which product categories generate the highest total profit?
SELECT
    p.category,
    SUM(s.quantity) AS total_sold_quantity,
    ROUND(
        SUM(s.quantity * p.unit_price), 2
    ) AS total_revenue,
    ROUND(
        SUM(s.quantity * (p.unit_price - p.unit_cost)), 2
    ) AS total_profit
FROM sales_orders s
JOIN products p
    ON s.product_id = p.product_id
WHERE p.unit_cost IS NOT NULL
AND p.unit_price IS NOT NULL
GROUP BY p.category
ORDER BY total_profit DESC;

-- Which product category has the highest profit margin?
SELECT p.category,
    ROUND(
        SUM(s.quantity * p.unit_price), 2
    ) AS total_revenue,
    ROUND(
        SUM(s.quantity * (p.unit_price - p.unit_cost)), 2
    ) AS total_profit,
    ROUND(
        SUM(s.quantity * (p.unit_price - p.unit_cost))
        * 100.0 /
        NULLIF(SUM(s.quantity * p.unit_price), 0),
        2
    ) AS profit_margin_percentage
FROM sales_orders s
JOIN products p
    ON s.product_id = p.product_id
WHERE p.unit_cost IS NOT NULL
AND p.unit_price IS NOT NULL
GROUP BY p.category
ORDER BY profit_margin_percentage DESC;

-- Monthly revenue and profit trends
-- We already analyzed monthly sales quantities. Now let's understand how much revenue and estimated gross profit the company generates each month.
SELECT
    YEAR(s.order_date) AS sales_year,
    MONTH(s.order_date) AS sales_month,
    ROUND(
        SUM(s.quantity * p.unit_price), 2
    ) AS total_revenue,
    ROUND(
        SUM(s.quantity * (p.unit_price - p.unit_cost)), 2
    ) AS total_profit
FROM sales_orders s
JOIN products p
    ON s.product_id = p.product_id
WHERE s.order_date IS NOT NULL
AND p.unit_cost IS NOT NULL
AND p.unit_price IS NOT NULL
GROUP BY
    YEAR(s.order_date),
    MONTH(s.order_date)
ORDER BY
    sales_year,
    sales_month;

-- Warehouse-wise sales performance
SELECT
    s.warehouse_id,
    COUNT(s.order_id) AS total_orders,
    SUM(s.quantity) AS total_sold_quantity,
    ROUND(
        SUM(s.quantity * p.unit_price), 2
    ) AS total_revenue
FROM sales_orders s
JOIN products p
    ON s.product_id = p.product_id
WHERE s.warehouse_id IS NOT NULL
GROUP BY s.warehouse_id
ORDER BY total_revenue DESC;

-- What is the inventory value in each warehouse?
SELECT
    i.warehouse_id,
    COUNT(*) AS total_inventory_records,
    SUM(i.stock_on_hand) AS total_stock_units,
    ROUND(
        SUM(i.stock_on_hand * p.unit_cost), 2
    ) AS inventory_value
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
GROUP BY i.warehouse_id
ORDER BY inventory_value DESC;

-- Which products have stockout risk?
SELECT
    i.warehouse_id,
    i.product_id,
    p.product_name,
    i.stock_on_hand,
    i.reorder_point,
    CASE
        WHEN i.stock_on_hand < 0 THEN 'NEGATIVE STOCK - DATA ISSUE'
        WHEN i.stock_on_hand = 0 THEN 'OUT OF STOCK'
        WHEN i.stock_on_hand < i.reorder_point THEN 'LOW STOCK'
        WHEN i.stock_on_hand = i.reorder_point THEN 'REORDER LEVEL'
    END AS stock_status
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
WHERE i.stock_on_hand IS NOT NULL
AND i.reorder_point IS NOT NULL
AND i.stock_on_hand <= i.reorder_point
ORDER BY i.stock_on_hand ASC
LIMIT 20;

-- Which products have excess inventory?
SELECT
    i.warehouse_id,
    i.product_id,
    p.product_name,
    i.stock_on_hand,
    i.reorder_point,
    ROUND(
        i.stock_on_hand / NULLIF(i.reorder_point, 0),
        2
    ) AS stock_to_reorder_ratio
FROM inventory i
JOIN products p
    ON i.product_id = p.product_id
WHERE i.stock_on_hand > 0
AND i.reorder_point > 0
AND i.stock_on_hand > (2 * i.reorder_point)
ORDER BY stock_to_reorder_ratio DESC
LIMIT 20;

-- Which suppliers have the best on-time delivery performance?
SELECT
    s.supplier_id,
    ROUND(s.reliability_score, 2) AS reliability_score,
    COUNT(po.po_id) AS total_purchase_orders,
    SUM(
        CASE
            WHEN po.valid_delivery_date = 1 THEN 1
            ELSE 0
        END
    ) AS valid_deliveries,
    SUM(
        CASE
            WHEN po.valid_delivery_date = 1
            AND po.delivery_delay = 0 THEN 1
            ELSE 0
        END
    ) AS on_time_deliveries,
    ROUND(
        SUM(
            CASE
                WHEN po.valid_delivery_date = 1
                AND po.delivery_delay = 0 THEN 1
                ELSE 0
            END
        ) * 100.0 /
        NULLIF(
            SUM(
                CASE
                    WHEN po.valid_delivery_date = 1 THEN 1
                    ELSE 0
                END
            ), 0
        ), 2
    ) AS on_time_percentage
FROM suppliers s
JOIN purchase_orders po
    ON s.supplier_id = po.supplier_id
GROUP BY
    s.supplier_id,
    s.reliability_score
ORDER BY on_time_percentage DESC;

-- Compare total purchase quantity with total sales quantity by product
SELECT
    p.product_id,
    p.product_name,
    p.category,
    COALESCE(po.total_ordered, 0) AS total_purchase_quantity,
    COALESCE(so.total_sold, 0) AS total_sales_quantity,
    COALESCE(po.total_ordered, 0)
    - COALESCE(so.total_sold, 0) AS quantity_difference
FROM products p
LEFT JOIN (
    SELECT
        product_id,
        SUM(quantity_ordered) AS total_ordered
    FROM purchase_orders
    GROUP BY product_id
) po
    ON p.product_id = po.product_id
LEFT JOIN (
    SELECT
        product_id,
        SUM(quantity) AS total_sold
    FROM sales_orders
    GROUP BY product_id
) so
    ON p.product_id = so.product_id
ORDER BY quantity_difference DESC;

-- Final query – Overall supply chain performance summary
SELECT
    (SELECT COUNT(*)
     FROM sales_orders) AS total_sales_orders,

    (SELECT SUM(quantity)
     FROM sales_orders) AS total_sold_quantity,

    (SELECT ROUND(SUM(s.quantity * p.unit_price), 2)
     FROM sales_orders s
     JOIN products p
       ON s.product_id = p.product_id) AS total_sales_revenue,

    (SELECT COUNT(*)
     FROM purchase_orders) AS total_purchase_orders,

    (SELECT SUM(quantity_ordered)
     FROM purchase_orders) AS total_purchase_quantity,

    (SELECT SUM(COALESCE(quantity_received, 0))
     FROM purchase_orders) AS total_received_quantity,

    (SELECT SUM(stock_on_hand)
     FROM inventory) AS total_stock_units,

    (SELECT COUNT(*)
     FROM inventory
     WHERE stock_on_hand = 0) AS out_of_stock_records,

    (SELECT COUNT(*)
     FROM returns) AS total_return_records,

    (SELECT SUM(quantity)
     FROM returns) AS total_returned_quantity;








