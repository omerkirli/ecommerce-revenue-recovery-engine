# E-commerce Revenue Recovery Engine

SQL + Power BI project that turns e-commerce event data into a prioritized abandoned cart recovery action queue for CRM and retargeting campaigns.

## Project Overview

This project analyzes e-commerce event-level data to identify users who added products to cart but did not complete a purchase afterwards. Instead of only reporting historical behavior, the project transforms raw event data into a business-ready action queue that marketing teams can use for abandoned cart recovery campaigns.

The main output is a SQL-generated fact table connected to a Power BI dashboard.

## Business Problem

E-commerce teams often know that abandoned carts exist, but they still need to answer operational questions such as:

* Which users should be targeted first?
* Which abandoned carts have the highest recoverable value?
* Which campaigns should be handled by email, retargeting, or combined channels?
* Which product categories contain the biggest revenue recovery opportunities?
* How should marketing actions be prioritized by value, intent, and recency?

This project answers those questions by converting raw event logs into a prioritized recovery action queue.

## Dataset

Source dataset:

[Kaggle - eCommerce events history in electronics store](https://www.kaggle.com/datasets/mkechinov/ecommerce-events-history-in-electronics-store)

The dataset contains e-commerce user events such as:

* `view`
* `cart`
* `purchase`

Dataset summary:

| Metric          |                    Value |
| --------------- | -----------------------: |
| Total rows      |                  885,129 |
| View events     |                  793,748 |
| Cart events     |                   54,035 |
| Purchase events |                   37,346 |
| Unique users    |                  407,283 |
| Unique sessions |                  490,398 |
| Unique products |                   53,453 |
| Date range      | 2020-09-24 to 2021-02-28 |

## Tools Used

* SQL Server
* T-SQL
* Power BI
* Power Query
* Basic DAX
* GitHub

## Database Structure

Database name:

```sql
ecommerce_recovery_engine
```

Main tables:

| Table                            | Description                                                 |
| -------------------------------- | ----------------------------------------------------------- |
| `dbo.raw_events`                 | Raw imported event data                                     |
| `dbo.events_clean`               | Cleaned working event table                                 |
| `dbo.fact_recovery_action_queue` | Final abandoned cart recovery action queue used in Power BI |

## SQL Pipeline

The SQL workflow is organized into four scripts:

```text
sql/
├── 01_create_database_and_raw_table.sql
├── 02_create_events_clean.sql
├── 03_recovery_action_queue.sql
└── 04_validation_queries.sql
```

### 1. Raw Data Setup

`01_create_database_and_raw_table.sql`

Creates the database and raw event table used for importing the CSV file.

The raw table keeps the original imported data unchanged.

### 2. Data Cleaning

`02_create_events_clean.sql`

Creates a cleaned physical table from the raw event data.

Cleaning logic:

* Removes the `"UTC"` suffix from `event_time`
* Converts `event_time` to `datetime2`
* Creates `event_date`
* Corrects imported price values by dividing by `100.0`
* Replaces missing `category_code` and `brand` values with `"unknown"`

### 3. Recovery Action Queue

`03_recovery_action_queue.sql`

Creates the final abandoned cart recovery action queue.

Core logic:

* Works at `user_id + product_id` level instead of session level
* Finds the latest cart event for each user-product pair
* Finds the latest purchase event for each user-product pair
* Classifies a cart as abandoned when:

  * there is no purchase after the latest cart event, or
  * the latest purchase happened before the latest cart event
* Applies a minimum 2-hour delay after cart activity
* Uses dataset-based `analysis_time` instead of the current system date
* Uses `MAX(price)` as cart value to avoid inflated values from repeated cart events
* Uses `NTILE(3)` to classify cart value dynamically
* Generates priority, channel, message, and campaign action recommendations

Final output table:

```sql
dbo.fact_recovery_action_queue
```

### 4. Validation Queries

`04_validation_queries.sql`

Validates the dataset and final action queue using:

* Raw row count
* Event type distribution
* Date range
* Unique users, sessions, and products
* Action queue row count
* Priority segment summary
* Campaign action summary
* Recency summary
* Top categories by recoverable value

## Final Action Queue Fields

| Column                 | Description                                     |
| ---------------------- | ----------------------------------------------- |
| `user_id`              | User selected for potential recovery action     |
| `product_id`           | Product abandoned in cart                       |
| `category_code`        | Product category                                |
| `brand`                | Product brand                                   |
| `last_cart_time`       | Latest cart event time                          |
| `hours_since_cart`     | Hours since the latest cart event               |
| `cart_count`           | Number of cart events for the user-product pair |
| `cart_value`           | Estimated recoverable cart value                |
| `recency_bucket`       | Hot, Warm, or Cold                              |
| `priority_segment`     | P1, P2, or P3 recovery priority                 |
| `suggested_offer_type` | Suggested incentive or reminder type            |
| `message_angle`        | Suggested campaign messaging angle              |
| `recommended_channel`  | Recommended marketing channel                   |
| `campaign_action`      | Final recommended recovery action               |

## Key Results

Final action queue size:

| Metric                       |  Value |
| ---------------------------- | -----: |
| Action queue items           | 23,159 |
| Total recoverable cart value | $4.13M |
| Average cart value           |   $178 |
| P1 priority actions          |  7,720 |

### Priority Segment Summary

| Priority Segment                  | Action Count | Recoverable Cart Value |
| --------------------------------- | -----------: | ---------------------: |
| P1 - High value abandoned cart    |        7,077 |                 $2.82M |
| P2 - Medium value abandoned cart  |        6,909 |                 $0.78M |
| P1 - High value + repeated intent |          643 |                 $0.25M |
| P3 - Low value reminder           |        7,141 |                 $0.18M |
| P2 - Repeated cart intent         |        1,389 |                 $0.11M |

### Campaign Action Summary

| Recommended Action               | Recoverable Cart Value |
| -------------------------------- | ---------------------: |
| Free shipping / limited discount |                 $3.03M |
| Small incentive / bundle         |                 $0.78M |
| Soft product reminder            |                 $0.18M |
| Urgency-based reminder           |                 $0.11M |
| Urgent recovery campaign         |                 $0.04M |

### Recency Summary

| Recency Bucket | Action Count | Recoverable Cart Value |
| -------------- | -----------: | ---------------------: |
| Cold           |       22,628 |                 $4.00M |
| Warm           |          360 |                 $0.09M |
| Hot            |          171 |                 $0.04M |

### Top Recovery Category

The largest recoverable value opportunity comes from:

```text
computers.components.videocards
```

This category contains approximately:

```text
$2.45M recoverable cart value
```

## Power BI Dashboard

The Power BI dashboard summarizes the recovery action queue for business users.

Dashboard sections:

* Recoverable cart value KPI
* Action queue item count
* Average cart value
* P1 action count
* Recoverable value by priority segment
* Recoverable value by campaign action
* Recoverable value by recency bucket
* Top categories by recoverable value
* User-product level action queue table
* Campaign logic box

Public dashboard:

[View Power BI Dashboard](https://app.powerbi.com/view?r=eyJrIjoiOTgyODIxM2EtZDgxNy00MWQ3LTg3OTUtYzU4OGUwYjczNTBhIiwidCI6IjgxYWMzZmNiLTBlMzQtNDJmNS1iZThlLTdiOGQyMjg2MGUxYiIsImMiOjl9)

Dashboard screenshot:

![E-commerce Revenue Recovery Engine Dashboard](assets/dashboard_screenshot.png)

## Project Structure

```text
ecommerce-revenue-recovery-engine/
├── README.md
├── sql/
│   ├── 01_create_database_and_raw_table.sql
│   ├── 02_create_events_clean.sql
│   ├── 03_recovery_action_queue.sql
│   └── 04_validation_queries.sql
├── powerbi/
│   └── ecommerce-revenue-recovery-engine.pbix
├── assets/
│   └── dashboard_screenshot.png
└── docs/
    └── powerbi_link.txt
```

## How to Reproduce

1. Download the dataset from Kaggle.
2. Create the SQL Server database and raw table using:

```text
sql/01_create_database_and_raw_table.sql
```

3. Import the CSV file into:

```sql
dbo.raw_events
```

4. Create the cleaned event table using:

```text
sql/02_create_events_clean.sql
```

5. Create the recovery action queue using:

```text
sql/03_recovery_action_queue.sql
```

6. Run validation queries using:

```text
sql/04_validation_queries.sql
```

7. Open the Power BI file:

```text
powerbi/ecommerce-revenue-recovery-engine.pbix
```

## Business Interpretation

The analysis shows that abandoned cart recovery should not treat all users equally.

The highest recoverable value is concentrated in high-value carts, especially products in electronics and computer component categories. These users should be prioritized first with stronger recovery actions such as free shipping, limited-time discounts, or combined email and retargeting campaigns.

Lower-value carts can be handled with lower-cost email reminders, while repeated cart behavior should be treated as a stronger purchase intent signal.

## Portfolio Message

This project demonstrates the ability to:

* Clean and structure raw event-level e-commerce data
* Build SQL logic that identifies abandoned cart opportunities
* Convert behavioral event data into business actions
* Prioritize users by value, intent, and recency
* Create a Power BI dashboard for marketing and CRM decision-making

Main message:

```text
I do not only report e-commerce event data.
I turn it into a SQL-based commercial action queue.
```
