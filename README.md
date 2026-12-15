# Supply Chain & Inventory Management Analysis

An end-to-end data analytics project that examines inventory health,
supplier performance, order fulfillment, and warehouse operations using
**Python, MySQL, and Power BI**. The project transforms seven related
operational datasets into an interactive, multi-page business
intelligence report.

## Project Overview

The project simulates a manufacturing and distribution environment. It
follows an analytics workflow from raw operational data preparation
through relational database design and dashboard reporting.

**Workflow:** Raw CSV datasets → Python (Pandas, NumPy) data cleaning →
MySQL database → SQL analysis → Power BI dashboards

The main objective is to help answer practical business questions: - Are
products maintaining sufficient stock? - Which suppliers are reliable
and deliver on time? - How are customer orders performing? - Which
warehouses hold the most inventory and process the most orders? - Where
should operations teams investigate potential stock or delivery issues?

## Tools & Technologies

  -----------------------------------------------------------------------
  Tool                                How it was used
  ----------------------------------- -----------------------------------
  Python                              Data inspection, cleaning,
                                      transformation, and validation

  Pandas & NumPy                      Duplicate checks, missing-value
                                      handling, standardization, and data
                                      preparation

  MySQL                               Relational database, table
                                      creation, primary and foreign keys,
                                      and SQL analysis

  SQL                                 Joins, aggregations, filtering,
                                      validation, and business queries

  Power BI                            Interactive dashboards, KPI cards,
                                      charts, slicers, and DAX measures
  -----------------------------------------------------------------------

## Dataset Overview

The project uses seven related datasets containing **18,792 records**
after preparation.

  ------------------------------------------------------------------------
  Table                                      Records Description
  --------------------- ---------------------------- ---------------------
  `products`                                      80 Product catalog,
                                                     categories, costs,
                                                     prices, and supplier
                                                     references

  `suppliers`                                     12 Supplier details,
                                                     country, lead time,
                                                     and reliability score

  `warehouses`                                     5 Warehouse details,
                                                     locations, and
                                                     capacity

  `inventory`                                 10,600 Inventory snapshots,
                                                     stock on hand,
                                                     reorder points, and
                                                     safety stock

  `purchase_orders`                            1,800 Supplier purchase
                                                     orders and delivery
                                                     information

  `sales_orders`                               6,000 Customer sales
                                                     orders, quantities,
                                                     dates, and order
                                                     status

  `returns`                                      295 Returned products,
                                                     quantities, reasons,
                                                     and linked sales
                                                     orders

  **Total**                               **18,792** 
  ------------------------------------------------------------------------

## Data Cleaning & Preparation

Data preparation was performed in Python using Pandas and NumPy, with
data inspection before applying cleaning steps.

Key activities included: - Inspected data types, null values, duplicate
records, unique values, and invalid entries. - Removed duplicate records
from the relevant datasets. - Standardized categorical text and
order-status values. - Parsed and validated date fields. - Handled
missing values according to column context; some meaningful missing
values were retained rather than replaced. - Identified invalid or
negative quantities, stock values, and supplier lead-time values for
correction or flagging. - Checked product, supplier, warehouse, and
sales-order references for consistency. - Exported prepared datasets and
loaded them into MySQL.

**Data modeling note:** The available datasets do not include a separate
Customers master table. Therefore, `customer_id` in `sales_orders` was
not linked to a customer dimension.

## MySQL Database Design

The seven datasets were organized into a relational MySQL database named
`supply_chain_db`.

Primary keys were established for the entity and transaction tables.
Foreign-key relationships were created where matching parent records
were available:

-   `inventory` → `products`, `warehouses`
-   `purchase_orders` → `products`, `suppliers`, `warehouses`
-   `sales_orders` → `products`, `warehouses`
-   `returns` → `sales_orders`, `products`

The customer reference was not made a foreign key because a Customers
master table was not part of the supplied dataset.

## Power BI Dashboard

The Power BI report contains five pages, each focused on a different
operational area.

### 1. Executive Overview

Provides a high-level summary of supply chain operations through KPIs
and visuals for: - Latest inventory position - Total sales orders -
Supplier delivery time and supplier performance - Low-stock products and
stock capacity - Inventory distribution by category and warehouse -
Order-status distribution and inventory trends

### 2. Inventory Analysis

Explores: - Latest stock position by product category and warehouse -
Low-stock and out-of-stock product indicators - Reorder requirement
status - Monthly inventory trend - Warehouse utilization

### 3. Supplier Performance

Evaluates: - Total suppliers - Average supplier lead time - Average
supplier reliability - On-time purchase-order delivery rate - Supplier
delivery status distribution - Supplier-level lead-time and reliability
comparisons

### 4. Order Management & Delivery Analysis

Monitors: - Total, delivered, delayed, and cancelled orders - Order
fulfillment rate and delayed-order rate - Monthly order trend - Orders
by product category - Delayed orders by warehouse - Calculated customer
delivery time by warehouse

### 5. Warehouse Performance

Compares: - Total warehouses and total order volume - Latest inventory
position by warehouse - Inventory reorder status by warehouse -
Low-stock products by warehouse - Warehouse utilization percentage -
Order volume distribution across warehouses

The report includes interactive slicers for relevant dimensions such as
date, product category, warehouse, and order status.

## Selected Business Metrics

The following figures are based on the prepared datasets and the
measures used in the Power BI report:

  Metric                                                     Result
  ------------------------------------------- ---------------------
  Total suppliers                                                12
  Average supplier lead time                             22.25 days
  Average supplier reliability                          79.67 / 100
  Supplier on-time delivery rate                             47.72%
  Total sales orders                                          6,000
  Delivered orders                              Approximately 4,917
  Delayed orders                                                791
  Cancelled orders                                              292
  Order fulfillment rate                                     81.95%
  Delayed order rate                                         13.18%
  Average calculated customer delivery time               5.03 days

**Metric definitions:** - Supplier on-time delivery rate is calculated
using purchase orders classified as either `ON TIME` or `DELAYED`;
orders classified as `NOT DELIVERED` are excluded from that
denominator. - Order fulfillment rate is delivered sales orders divided
by total sales orders. - Delayed-order rate is delayed sales orders
divided by total sales orders. - Average calculated customer delivery
time is based on the difference between sales `order_date` and
`delivery_date`. - Current inventory position is calculated from the
latest available inventory snapshot date, rather than summing stock
across all historical snapshots.

## Business Questions Addressed

-   Which product categories hold the largest current inventory?
-   Which warehouses have the highest and lowest stock positions?
-   Which products are below stock or reorder thresholds?
-   How does inventory distribution vary by warehouse and category?
-   What are the average supplier lead time and reliability levels?
-   What percentage of eligible purchase orders are delivered on time?
-   How many sales orders are delivered, delayed, or cancelled?
-   How does order volume change over time?
-   Which warehouses process more orders, and how does delivery time
    compare across warehouses?

## Repository Structure

The following is a suggested structure. Keep only folders and files that
are actually present in the GitHub repository.

``` text
supply-chain-inventory-analysis/
├── data/                 # Prepared datasets, only if sharing is permitted
├── notebooks/            # Python cleaning and analysis notebooks
├── sql/                  # MySQL schema, relationships, and SQL queries
├── powerbi/              # Power BI .pbix report
├── images/               # Dashboard screenshots
└── README.md
```

## How to Explore

1.  Review the Python notebooks to understand the data inspection and
    cleaning workflow.
2.  Review the SQL scripts for database structure, relationships,
    validation, and analysis queries.
3.  Open the Power BI `.pbix` report to explore the five dashboard
    pages.
4.  Use the report slicers to interact with the data and compare
    categories, warehouses, dates, and order statuses.

## Important Notes

-   This project uses the prepared dataset counts listed above; it does
    not claim 50K+ records.
-   The database used for this project is **MySQL**, not SQL Server.
-   The project does not contain a separate Customers master table.
-   Inventory is recorded across multiple dates, so current stock
    reporting uses the latest available snapshot.
-   Do not publish confidential, licensed, or personally identifiable
    data. If the datasets cannot be shared, publish the code, SQL
    scripts, documentation, and dashboard screenshots instead.

## Project Outcome

This project demonstrates a practical analytics workflow: cleaning
operational data with Python, organizing related datasets in MySQL,
validating and analyzing data with SQL, and communicating business
metrics through interactive Power BI dashboards.
