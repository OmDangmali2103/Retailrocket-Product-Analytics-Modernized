# Retailrocket Product Analytics — Modernization Reconciliation Report

**Project:** Retailrocket Product Analytics  
**Modernized stack:** Snowflake, dbt Core, SQL  
**Environment:** Development (`DBT_DEV`)  
**Status:** Analytical layer built and validated  
**Date:** 12 December 2026

---

## 1. Modernization objective

The objective was to modernize the existing Retailrocket Product Analytics project without rebuilding it from scratch or discarding its original analytical work.

The modernization introduces a cloud data warehouse and a modular transformation workflow while preserving the original dataset, business questions, analytical outputs and Power BI dashboard assets.

The original notebooks, SQL scripts, CSV outputs and Power BI report are retained as reference assets.

## 2. Modernized architecture

The new architecture follows a layered analytical data pipeline:

1. **Landing layer — Snowflake:** Original event data is loaded into `RETAILROCKET_ANALYTICS.LANDING.EVENTS_RAW`.
2. **Staging layer — dbt:** Source columns are standardized, exact duplicate records are removed, and event timestamps are converted.
3. **Intermediate layer — dbt:** First qualifying view, cart and transaction timestamps are calculated at visitor-item grain.
4. **Marts layer — dbt:** Business-ready analytical tables are generated for reporting and analysis.
5. **Consumption layer:** Existing Power BI dashboard integration is the next implementation phase.

### Technology responsibilities

| Technology | Responsibility |
|---|---|
| Snowflake | Cloud data warehouse and analytical storage |
| dbt Core | SQL transformation, model dependencies and testing |
| dbt-snowflake | Connection between dbt and Snowflake |
| SQL | Data transformation, aggregation and metric calculations |
| Power BI | Dashboard and analytical visualization |

## 3. Source data and staging validation

The source dataset contains ecommerce behavioral events.

| Event | Original records |
|---|---:|
| View | 2,664,218 |
| Add to cart | 68,966 |
| Transaction | 22,457 |
| Total raw records | 2,756,101 |

### Deduplication

Exact duplicate records were identified using all five original source columns.

| Validation | Result |
|---|---:|
| Raw records | 2,756,101 |
| Exact duplicate records removed | 460 |
| Staging records | 2,755,641 |
| Null converted timestamps | 0 |
| Distinct visitors across all events | 1,407,580 |

The staging model preserves repeated visitor-item events when they are not exact duplicates.

Transaction IDs are allowed to be NULL for non-transaction events.

### Timestamp handling

The original timestamp is stored as Unix epoch milliseconds.

Snowflake conversion:

`TO_TIMESTAMP_NTZ(event_timestamp_ms, 3)`

The original numeric timestamp is retained for lineage and precision reconciliation.

## 4. dbt model architecture

The project contains nine dbt models.

### 4.1 Staging model

| Model | Purpose | Materialization |
|---|---|---|
| `stg_events` | Standardization, timestamp conversion and exact deduplication | View |

### 4.2 Intermediate models

| Model | Business purpose | Grain |
|---|---|---|
| `int_visitor_item_first_view` | First observed view timestamp | One row per visitor-item pair |
| `int_visitor_item_first_cart` | First cart strictly after the first view | One row per qualifying visitor-item pair |
| `int_visitor_item_first_transaction` | First transaction strictly after the qualifying cart | One row per qualifying visitor-item pair |

All three intermediate models are materialized as views.

### 4.3 Analytical marts

| Model | Business purpose | Output rows | Materialization |
|---|---|---:|---|
| `mart_product_funnel` | Measure progression through the ecommerce funnel | 1 | Table |
| `mart_conversion_time` | Measure purchase conversion within defined time windows | 1 | Table |
| `mart_cohort_retention` | Measure monthly user retention | 15 | Table |
| `mart_product_performance` | Compare product-level engagement and conversion | 234,838 | Table |
| `mart_product_opportunity` | Rank eligible products by purchase volume and conversion | 1,418 | Table |

## 5. Analytical definitions and results

### 5.1 Product funnel

The funnel uses distinct qualifying visitor-item pairs.

| Metric | Result |
|---|---:|
| Viewed pairs | 2,132,127 |
| Cart pairs | 45,804 |
| Purchased pairs | 16,695 |
| View-to-cart conversion | 2.15% |
| Cart-to-purchase conversion | 36.45% |
| View-to-purchase conversion | 0.78% |

The funnel uses first qualifying events in sequence. A cart must occur strictly after the first view, and a transaction must occur strictly after the qualifying cart.

### 5.2 Conversion time

Conversion time measures elapsed time between the first qualifying view and first qualifying transaction.

| Metric | Result |
|---|---:|
| Total viewed pairs | 2,132,127 |
| Converted within 1 hour | 12,897 |
| 1-hour conversion rate | 0.60% |
| Converted within 24 hours | 15,064 |
| 24-hour conversion rate | 0.71% |
| Converted within 7 days | 16,066 |
| 7-day conversion rate | 0.75% |

The denominator is all viewed visitor-item pairs, including those that did not purchase.

**Rounding correction:** An earlier project result reported a 1-hour conversion rate of 0.61%. Independent calculation gives:

12,897 / 2,132,127 × 100 = 0.6048889%

Rounded to two decimal places, the correct result is **0.60%**. The modernized calculation is retained.

### 5.3 Cohort retention

Cohorts are based on each visitor's first observed event month, not signup date.

| Cohort month | Cohort users |
|---|---:|
| May 2015 | 307,574 |
| June 2015 | 299,189 |
| July 2015 | 355,765 |
| August 2015 | 288,328 |
| September 2015 | 156,724 |

The model produces 15 observed cohort-month combinations.

Retention is calculated as:

Active users in cohort activity month / Original cohort users × 100

Month 0 represents the first observed activity month and has 100% retention.

Missing future cohort periods are not treated as zero retention.

### 5.4 Product performance

The mart contains 234,838 products with at least one qualifying view.

It reports:

- Viewed visitor-item pairs
- Cart visitor-item pairs
- Purchased visitor-item pairs
- View-to-cart conversion
- Cart-to-purchase conversion
- View-to-purchase conversion

Products with zero cart pairs have NULL cart-to-purchase conversion because the denominator is zero and the rate is undefined.

### 5.5 Product opportunity

The eligibility criteria preserve the original project threshold:

- At least 100 viewed pairs.
- At least one purchased pair.

Eligible products are ranked independently by:

1. Purchase volume, descending.
2. View-to-purchase conversion, descending.

`RANK()` is used so equal values receive equal ranks.

The model contains 1,418 eligible products.

The rankings are prioritization indicators, not proof of causal product performance. Conversion rates should be interpreted alongside purchase volume.

## 6. Data quality and testing

The project contains seven dbt data tests:

- Five `not_null` tests on required staging fields.
- One `accepted_values` test for event types.
- One singular test for duplicate events.

The accepted event values are `view`, `addtocart` and `transaction`.

### Full dbt build

Command executed:

`dbt build`

| Resource | Result |
|---|---:|
| Models | 9 |
| Data tests | 7 |
| Total executed resources | 16 |
| Passed | 16 |
| Warnings | 0 |
| Errors | 0 |
| Skipped | 0 |
| Execution time | 16.64 seconds |

## 7. Independent reconciliation results

The following checks were performed using independent Snowflake queries.

| Validation | Compared records | Mismatches |
|---|---:|---:|
| Funnel counts and rates | 6 metrics | 0 |
| Conversion-time counts | 4 counts | 0 |
| Cohort retention | 15 rows | 0 |
| Product performance counts | 234,838 products | 0 |
| Product performance conversion rates | 234,838 products × 3 rates | 0 |
| Product opportunity metrics and eligibility | 1,418 products | 0 |
| Product opportunity purchase rankings | 1,418 products | 0 |
| Product opportunity conversion rankings | 1,418 products | 0 |

The conversion-time counts and rate arithmetic were verified. A separate independent reconstruction of all timestamp-window counts directly from raw events remains a recommended additional QA step.

## 8. Known limitations

The available dataset supports behavioral event and product-level analysis. It does not provide sufficient information to make claims about:

- Revenue
- Profit or margin
- Average order value
- Customer lifetime value
- Signup-based retention
- Marketing channels
- Device categories

The project therefore avoids presenting these unsupported metrics.

The dataset's original license is Creative Commons Attribution-NonCommercial-ShareAlike 4.0 (CC BY-NC-SA 4.0).

## 9. Current completion status

| Component | Status |
|---|---|
| Snowflake landing layer | Completed |
| dbt source configuration | Completed |
| Staging transformation | Completed |
| Intermediate transformations | Completed |
| Five analytical marts | Completed |
| Seven dbt tests | Passed |
| Full dbt build | Passed |
| Independent analytical reconciliation | Completed for the checks listed above |
| Power BI reconnection to Snowflake | Pending |
| Dashboard regression testing | Pending |
| Final documentation and repository review | Pending |

## 10. Conclusion

The modernization has successfully introduced a Snowflake and dbt-based analytical architecture into the existing Retailrocket Product Analytics project.

The original dataset and analytical objectives have been retained, while transformations have been separated into staging, intermediate and mart layers.

The complete dbt build passed all 16 executed resources, and independent validations confirmed the correctness of the principal analytical outputs and product-level metrics.

The next phase is to integrate the validated marts with the existing Power BI dashboard, preserve its original reporting experience where possible, and complete dashboard-level quality assurance.




