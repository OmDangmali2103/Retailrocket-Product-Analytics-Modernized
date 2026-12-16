# Retailrocket Product Analytics

**Modernizing E-commerce Product Analytics with Snowflake, dbt Core, SQL and Power BI**

A data analytics and engineering project that transforms raw e-commerce behavioral events into validated analytical datasets and interactive Power BI dashboards.

## Project Overview

This project analyzes the Retailrocket e-commerce event dataset to understand product engagement, visitor-item conversion behavior, cohort retention and product-level opportunities.

The original project has been modernized by introducing a cloud data warehouse and a modular transformation architecture using Snowflake and dbt Core, while preserving the original analytical work and reporting assets.

The modernized implementation separates data preparation, business logic and reporting into structured layers, improving maintainability, validation and analytical consistency.

## Technology Stack

| Technology | Purpose |
|---|---|
| Snowflake | Cloud data warehouse |
| dbt Core | SQL transformation, model orchestration and testing |
| dbt-snowflake | Snowflake integration for dbt |
| SQL | Data cleaning, transformations and analytical calculations |
| Power BI | Interactive dashboards and visualization |

## Architecture

The modernized workflow follows a layered analytical architecture:

1. **Landing — Snowflake:** Raw event data is stored in `RETAILROCKET_ANALYTICS.LANDING.EVENTS_RAW`.
2. **Staging — dbt:** Source columns are standardized, timestamps are converted and exact duplicate records are removed.
3. **Intermediate — dbt:** First qualifying view, cart and transaction events are identified at visitor-item grain.
4. **Marts — dbt:** Business-ready analytical datasets are generated for reporting.
5. **Visualization — Power BI:** Exported analytical marts are imported into Power BI to build the modernized dashboard.

### dbt Model Structure

| Layer | Model | Purpose |
|---|---|---|
| Staging | `stg_events` | Standardization and deduplication |
| Intermediate | `int_visitor_item_first_view` | First observed product view |
| Intermediate | `int_visitor_item_first_cart` | First qualifying cart after view |
| Intermediate | `int_visitor_item_first_transaction` | First qualifying transaction after cart |
| Mart | `mart_product_funnel` | Product funnel metrics |
| Mart | `mart_conversion_time` | Conversion within time windows |
| Mart | `mart_cohort_retention` | Monthly cohort retention |
| Mart | `mart_product_performance` | Product-level performance |
| Mart | `mart_product_opportunity` | Eligible product rankings |

## Dataset

The project uses the Retailrocket e-commerce dataset, containing behavioral events:

- `view`
- `addtocart`
- `transaction`

### Source Data Summary

| Metric | Records |
|---|---:|
| Raw event records | 2,756,101 |
| View events | 2,664,218 |
| Add-to-cart events | 68,966 |
| Transaction events | 22,457 |
| Exact duplicate records removed | 460 |
| Deduplicated staging records | 2,755,641 |

Repeated visitor-item events are preserved unless they are exact duplicate source records.

## Key Analytical Results

### 1. Product Conversion Funnel

The funnel measures progression through distinct qualifying visitor-item pairs.

| Metric | Result |
|---|---:|
| Viewed pairs | 2,132,127 |
| Cart pairs | 45,804 |
| Purchased pairs | 16,695 |
| View-to-cart conversion | 2.15% |
| Cart-to-purchase conversion | 36.45% |
| View-to-purchase conversion | 0.78% |

### 2. Conversion Time Analysis

Cumulative purchase conversion after the first qualifying product view:

| Time window | Converted pairs | Conversion rate |
|---|---:|---:|
| Within 1 hour | 12,897 | 0.60% |
| Within 24 hours | 15,064 | 0.71% |
| Within 7 days | 16,066 | 0.75% |

The denominator is all viewed visitor-item pairs.

### 3. Cohort Retention

Visitors are assigned to cohorts based on their first observed activity month, not signup date.

| Cohort | Cohort users |
|---|---:|
| May 2015 | 307,574 |
| June 2015 | 299,189 |
| July 2015 | 355,765 |
| August 2015 | 288,328 |
| September 2015 | 156,724 |

The model produces 15 observed cohort-month combinations.

### 4. Product Performance

The product performance mart contains 234,838 products with at least one qualifying view.

It includes:
- Viewed visitor-item pairs
- Cart visitor-item pairs
- Purchased visitor-item pairs
- View-to-cart conversion
- Cart-to-purchase conversion
- View-to-purchase conversion

### 5. Product Opportunity

The opportunity mart identifies products meeting both criteria:

- At least 100 viewed visitor-item pairs.
- At least one purchased visitor-item pair.

Eligible products are ranked independently by purchase volume and view-to-purchase conversion.

**Eligible products: 1,418**

These rankings support product prioritization but do not establish causal relationships.

## Power BI Dashboard

The modernized report contains four analytical pages:

1. **Executive Overview** — Funnel KPIs, conversion rates, conversion time windows and most-viewed products.
2. **Product Performance Analysis** — Best-selling products, conversion efficiency and purchase-versus-conversion rankings.
3. **Customer Cohort & Retention Analysis** — Monthly cohort retention, retention trends and cohort sizes.
4. **Product Conversion & Opportunity Analysis** — Products with engagement but no purchases, product engagement and conversion diagnostics.

The dashboard is built using the validated analytical marts exported from Snowflake.

## Data Quality and Validation

The dbt project includes seven data tests:

- Five `not_null` tests.
- One `accepted_values` test.
- One duplicate-event test.

### Full dbt Build Results

| Validation | Result |
|---|---:|
| Models | 9 |
| Data tests | 7 |
| Total executed resources | 16 |
| Passed | 16 |
| Warnings | 0 |
| Errors | 0 |
| Skipped | 0 |

Independent Snowflake queries were also used to reconcile funnel metrics, conversion calculations, cohort retention, product performance and product opportunity rankings.

The documented reconciliation checks reported zero mismatches.

## Important Methodological Decisions

- Funnel calculations use visitor-item pairs, not unique visitors.
- Cart events must occur strictly after the first qualifying view.
- Transaction events must occur strictly after the qualifying cart.
- Cohorts represent first observed activity, not registration.
- Missing future cohort periods are not treated as zero retention.
- Products with zero cart pairs have undefined cart-to-purchase conversion, represented as NULL.
- Product opportunity rankings use `RANK()` to preserve tied ranks.

## Limitations

The dataset supports behavioral and product-level analysis. It does not provide sufficient information to calculate or claim:

- Revenue
- Profit or margins
- Average order value
- Customer lifetime value
- Signup-based retention
- Marketing channel performance
- Device-based performance

These metrics are intentionally excluded.

## Repository Structure

The repository preserves the original project assets alongside the modernization work.

- `Dashboard/` — Power BI report assets
- `data/` — Dataset-related files and exports
- `dbt/` — Modernized dbt transformation project
- `docs/` — Project documentation and reconciliation
- `notebooks/` — Original analytical notebooks
- `reports/` — Analytical outputs
- `sql/` — Original SQL analysis

## Running the Modernized dbt Project

Prerequisites:

- Python
- dbt Core
- dbt-snowflake adapter
- Snowflake account and appropriate access

General workflow:

1. Configure the Snowflake connection in the dbt profile.
2. Navigate to the dbt project directory.
3. Install the required dbt packages, if configured.
4. Execute `dbt debug` to verify the connection.
5. Execute `dbt build` to build the models and run the configured tests.

Snowflake credentials should be configured locally and must not be committed to GitHub.

## Dataset Attribution and License

Dataset: Retailrocket e-commerce dataset.

License: Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0).

The dataset must be attributed to its original source. Redistribution and derivative use must comply with the license terms, including non-commercial use and ShareAlike requirements.

## Project Status

| Component | Status |
|---|---|
| Snowflake landing layer | Completed |
| dbt staging and intermediate models | Completed |
| Five analytical marts | Completed |
| dbt tests and full build | Passed |
| Independent analytical reconciliation | Completed for documented checks |
| Four-page Power BI dashboard | Completed |
| Dashboard visual corrections | Completed |
| Final repository review | In progress |

## Conclusion

This project demonstrates the modernization of an existing e-commerce analytics workflow using Snowflake, dbt Core, SQL and Power BI.

It combines data preparation, modular transformation, analytical modeling, data quality testing, independent reconciliation and business-focused visualization into a single project.

The result is a structured and validated analytical solution for understanding product engagement, conversion behavior, cohort retention and product-level opportunities.