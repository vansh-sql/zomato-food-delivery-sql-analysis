# Zomato Food Delivery – End-to-End SQL Analysis

An end-to-end PostgreSQL analysis of a Zomato-style food delivery dataset. Covers business performance, sales and revenue, customer behaviour, restaurant and menu performance, delivery operations, payments, coupons, and customer reviews through 40 business-focused SQL queries.

---

## Project Overview

Food delivery platforms generate data across multiple business operations, including customer orders, restaurant performance, payments, delivery partners, discounts and customer feedback.

This project explores how a relational database can be used to analyse these operations, identify performance gaps and generate insights that support business decisions.

The analysis was performed using PostgreSQL, with a focus on practical business questions and real query results rather than isolated SQL exercises.

## Business Situation

A food delivery platform needs visibility into its day-to-day business performance.

Some important questions include:

- Which restaurants generate the highest revenue?
- How frequently do customers place orders?
- Which food categories contribute most to sales?
- How efficiently are orders delivered?
- How much business is affected by cancellations?
- Which payment methods have more failed transactions?
- How do coupons and discounts relate to order activity?
- What do customer ratings reveal about food and delivery experience?

Without analysing these areas together, it becomes difficult to understand where the business is performing well and where improvements may be needed.

## Project Objectives

The objective was to build a structured SQL analysis that could:

- Measure overall order and revenue performance.
- Understand customer purchasing patterns and spending behaviour.
- Evaluate restaurant and menu-item performance.
- Analyse delivery time, distance and cancellation trends.
- Review payment transactions and coupon usage.
- Examine customer ratings and feedback.
- Apply advanced SQL techniques to derive customer and business-level insights.

## Dataset & Source

**Dataset:** Zomato-style Food Delivery Dataset

**Source:** [DBMS – Zomato Food Delivery Dataset](https://github.com/edusatyaki/DBMS-Zomato-Food-Delivery)

The dataset was obtained from the public source repository and organised into CSV files for import into PostgreSQL.

It contains 11 relational tables representing different parts of a food delivery workflow.

**Dataset note:** This is a Zomato-style sample dataset, not official internal Zomato business data.

### Dataset Structure

| Table | Description |
|---|---|
| cities | City and state information |
| localities | Locality and pincode details |
| customers | Customer information and membership status |
| restaurants | Restaurant details, location, cuisine and ratings |
| menu_items | Menu items, categories, prices and availability |
| delivery_partners | Delivery partner information and status |
| coupons | Coupon codes, discount percentages and validity |
| orders | Order details, timestamps, charges and status |
| order_items | Items and quantities included in each order |
| payments | Payment methods, amounts and transaction status |
| reviews | Food ratings, delivery ratings and written feedback |

## Project Workflow

The project followed a structured process, from source data preparation to business analysis.

```mermaid
flowchart TD
    A["Public Dataset Source"] --> B["11 CSV Files"]
    B --> C["PostgreSQL Database"]
    C --> D["Table Design & Relationships"]
    D --> E["Data Import"]
    E --> F["Data Quality Checks"]
    F --> G["40 SQL Business Queries"]
    G --> H["Business Findings"]
    H --> I["Recommendations"]
```

## Database Design

The database consists of 11 relational tables connected through primary and foreign key relationships.

The structure represents the main entities involved in a food delivery workflow, from customer registration and restaurant information to orders, payments and reviews.

### Entity Relationship Diagram (ERD)

The following diagram illustrates the database structure and the relationships between its tables.

```mermaid
erDiagram
    CITIES ||--o{ CUSTOMERS : has
    CITIES ||--o{ LOCALITIES : contains
    CITIES ||--o{ DELIVERY_PARTNERS : has
    LOCALITIES ||--o{ RESTAURANTS : contains

    CUSTOMERS ||--o{ ORDERS : places
    RESTAURANTS ||--o{ ORDERS : receives
    DELIVERY_PARTNERS o|--o{ ORDERS : handles
    COUPONS o|--o{ ORDERS : applied_to

    ORDERS ||--o{ ORDER_ITEMS : contains
    MENU_ITEMS ||--o{ ORDER_ITEMS : included_in

    ORDERS ||--o{ PAYMENTS : has
    ORDERS ||--o{ REVIEWS : receives
    CUSTOMERS ||--o{ REVIEWS : writes
    RESTAURANTS ||--o{ REVIEWS : receives

    CITIES {
        int city_id PK
        varchar city_name
        varchar state
    }

    LOCALITIES {
        int locality_id PK
        int city_id FK
        varchar locality_name
        varchar pincode
    }

    CUSTOMERS {
        int customer_id PK
        int city_id FK
        varchar full_name
        date signup_date
        boolean is_gold_member
    }

    RESTAURANTS {
        int restaurant_id PK
        int locality_id FK
        varchar name
        varchar cuisines
        numeric avg_cost_for_two
        numeric rating
    }

    MENU_ITEMS {
        int item_id PK
        int restaurant_id FK
        varchar item_name
        varchar category
        numeric price
        boolean is_veg
    }

    DELIVERY_PARTNERS {
        int partner_id PK
        int city_id FK
        varchar full_name
        varchar vehicle_type
        numeric rating
    }

    COUPONS {
        varchar coupon_code PK
        numeric discount_pct
        numeric max_discount
        numeric min_order_value
    }

    ORDERS {
        int order_id PK
        int customer_id FK
        int restaurant_id FK
        int partner_id FK
        varchar coupon_code FK
        timestamptz placed_at
        numeric total_amount
        varchar status
    }

    ORDER_ITEMS {
        int order_id PK, FK
        int item_id PK, FK
        int quantity
        numeric unit_price
    }

    PAYMENTS {
        int payment_id PK
        int order_id FK
        numeric amount
        varchar method
        varchar payment_status
    }

    REVIEWS {
        int review_id PK
        int order_id FK
        int customer_id FK
        int restaurant_id FK
        int food_rating
        int delivery_rating
        text review_text
    }
```

### Key Relationships

- One city can have multiple customers, localities and delivery partners.
- One locality can contain multiple restaurants.
- One customer can place multiple orders.
- One restaurant can receive multiple orders.
- An order can contain multiple menu items through the `order_items` table.
- Orders can have associated payments, reviews, delivery partners and coupons.

*Note: The diagram represents the intended relational structure. Confirm each relationship against the actual PostgreSQL constraints before treating it as a verified schema export.*

## Data Preparation & Quality Checks

After importing the CSV files into PostgreSQL, data validation was performed to assess the reliability of the records.

The checks covered:

- Duplicate record identification.
- Primary key uniqueness.
- Foreign key orphan records.
- Missing values in important columns.
- Order-item and restaurant relationship consistency.
- Review and order relationship consistency.
- Order amount calculation consistency.

The validation results recorded during the project showed:

- No exact duplicate rows in the checked dataset.
- No orphan records in the checked foreign key relationships.
- No mismatches in the checked order-item and restaurant relationships.
- No mismatches in the checked review-order relationships.
- No discrepancies in the checked order amount calculations.

Some columns contain NULL values, including coupon codes, delivery timestamps, customer membership expiry dates and review text. These were considered during analysis rather than automatically treated as errors.

## SQL Business Analysis – 40 Queries

The analysis is organised into eight modules, with each module focusing on a different business area.

| Module | Analysis Area | Queries |
|---|---|---:|
| 01 | Business Overview & Basic Aggregations | 5 |
| 02 | Sales & Revenue Analysis | 5 |
| 03 | Customer Behaviour Analysis | 5 |
| 04 | Restaurant & Menu Performance | 5 |
| 05 | Delivery & Operational Analysis | 5 |
| 06 | Payment & Coupon Analysis | 4 |
| 07 | Customer Reviews & Satisfaction | 4 |
| 08 | Customer Value & Business Analysis | 7 |
| | **Total** | **40** |

### SQL Concepts Applied

- Filtering, sorting and aggregation
- INNER JOIN and LEFT JOIN
- CASE WHEN and conditional aggregation
- Subqueries and Common Table Expressions (CTEs)
- Date and timestamp functions
- Window functions: LAG(), NTILE() and DENSE_RANK()
- Customer spending segmentation
- Cohort retention analysis
- RFM customer segmentation
- Monthly revenue growth analysis

## Key Findings

The following findings are based on the query results obtained during the analysis.

### 1. Business & Order Performance

- Total orders in the dataset: **150,000**
- Delivered orders: **130,413**
- Cancelled orders: **19,437**
- Overall cancellation rate: **12.96%**
- Customer-initiated cancellations: **12,014**
- Restaurant-initiated cancellations: **7,423**

Customer-initiated cancellations were higher than restaurant-initiated cancellations, making cancellation behaviour an area worth investigating.

### 2. Restaurant & Menu Performance

- Main Course generated the highest category revenue at approximately **₹5.58 crore**.
- Starters ranked second, contributing approximately **₹3.54 crore**.
- Coastal Dhaba recorded the highest revenue among the top 10 restaurants, at **₹1,08,428**.
- Biryani Junction 16 recorded the highest order count among those ten restaurants, with **83 orders**.
- Royal Dhaba 9 recorded the highest food rating among the same group, at **4.08**.

### 3. Delivery Performance

- Delivery duration was analysed using order timestamps.
- Medium-distance orders averaged **37.84 minutes** from pickup to delivery.
- Short-distance orders averaged **25.03 minutes** from pickup to delivery.
- No delivered orders qualified for the long-distance category under the selected distance grouping.

This indicates that delivery duration increases across the short and medium distance groups in the analysed records.

### 4. Payment & Coupon Analysis

- Successful payment transactions accounted for **93.98%** of recorded payment attempts.
- Failed transactions accounted for **5.07%**.
- The 60% discount group recorded the highest delivered order count among coupon discount groups.
- The 20% discount group generated the highest revenue among those groups.
- The 40% discount group recorded the highest total discount amount.

Payment transaction amounts are not equivalent to recognised revenue, and coupon revenue figures do not establish profitability.

### 5. Customer Reviews

- Average food rating: **3.73**
- Average delivery rating: **3.62**
- Total food ratings: **39,186**
- Total delivery ratings: **31,445**
- Approximately **63.64%** of food reviews had a rating of 4 or 5.

Food ratings were slightly higher than delivery ratings, suggesting that delivery experience deserves further review.

### 6. Customer Value & Retention

- The highest-spending customer quartile contributed approximately **42.16%** of the revenue across the four spending segments.
- RFM analysis grouped customers into Champions, Loyal Customers, Potential Loyalists, At Risk Customers and Others.
- Cohort analysis was used to examine customer activity after the first delivered order.
- Recency and purchase frequency were used to understand customer activity and identify customers who may need retention attention.

## Business Recommendations

Based on the observed patterns, the following areas deserve further investigation:

| Area | Recommendation |
|---|---|
| Cancellations | Investigate reasons behind customer and restaurant cancellations. |
| Delivery Operations | Compare preparation time and pickup-to-delivery time separately. |
| Customer Experience | Review low food and delivery ratings to identify recurring issues. |
| Customer Retention | Study At Risk customers and evaluate suitable retention campaigns. |
| Restaurant Performance | Investigate restaurants with high revenue but relatively low food ratings. |
| Coupon Strategy | Compare discount-driven order activity with contribution margin before changing discount levels. |

These recommendations identify areas for further analysis. The dataset does not establish that any single factor caused the observed results.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| PostgreSQL | Relational database and SQL analysis |
| pgAdmin 4 | Database administration and query execution |
| SQL | Data exploration, validation and business analysis |
| GitHub | Source control and project documentation |

## Repository Structure

```text
zomato-food-delivery-sql-analysis/
│
├── Dataset/
│   ├── cities.csv
│   ├── customers.csv
│   ├── coupons.csv
│   ├── delivery_partners.csv
│   ├── localities.csv
│   ├── menu_items.csv
│   ├── orders.csv
│   ├── order_items.csv
│   ├── payments.csv
│   ├── restaurants.csv
│   └── reviews.csv
│
├── SQL/
│   └── zomato_food_delivery_analysis.sql
│
└── README.md
```

## Project Limitations

- The dataset represents a sample Zomato-style food delivery system and is not official company production data.
- Delivery time and distance categories use analyst-selected thresholds.
- The dataset does not provide a complete view of operating costs, profit margins, customer acquisition costs or delivery service-level agreements.
- RFM and customer segments use historical order activity and analyst-defined rules.
- Revenue figures represent the values available in the dataset and do not establish business profitability.
- Current customer membership and menu availability fields may not represent their historical status at the time of every order.

## Project Outcome

This project provided practical experience in working with a multi-table relational database and using PostgreSQL to answer business-focused analytical questions.

It brought together data preparation, relational joins, data quality checks, aggregations, window functions, customer segmentation and operational analysis in one end-to-end SQL project.

**GitHub Repository:** [zomato-food-delivery-sql-analysis](https://github.com/vansh-sql/zomato-food-delivery-sql-analysis)
