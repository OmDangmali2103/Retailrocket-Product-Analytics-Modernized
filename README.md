# Retailrocket Product Analytics — Modernized

An end-to-end e-commerce analytics project modernized with **Snowflake, dbt Core, SQL, and Power BI**. The project transforms event-level retail interaction data into validated analytical models covering product funnel progression, conversion time, customer cohort retention, and product performance.

The modernized implementation builds on the original Retailrocket Product Analytics project while preserving the original work separately.

---

## Project Lineage

**Original project:** [Retailrocket Product Analytics](https://github.com/OmDangmali2103/Retailrocket-Product-Analytics)

**Modernized project:** [Retailrocket Product Analytics — Modernized](https://github.com/OmDangmali2103/Retailrocket-Product-Analytics-Modernized)

The original repository contains the initial analytical implementation. This repository presents the modernization using Snowflake as the data warehouse, dbt Core for transformation and testing, and Power BI for reporting.

The original repository is preserved separately and has not been replaced by this implementation.

## 1. Project Overview

E-commerce businesses need to understand how visitors interact with products, where purchasing journeys lose momentum, how long conversions take, and how visitor activity changes over time.

This project modernizes the analytical workflow by introducing a structured transformation layer and independently validated analytical outputs.

The modernized workflow covers:

- Loading event data into Snowflake.
- Staging and deduplicating event records.
- Building intermediate visitor–product event models with dbt.
- Developing analytical marts for funnel, conversion-time, retention, and product-performance analysis.
- Validating transformation outputs and analytical results.
- Exporting analytical marts for Power BI.
- Developing a four-page interactive dashboard.

**Primary objective:** Build a reliable and maintainable analytical pipeline that converts raw e-commerce events into business-oriented product analytics.

## 2. Technology Stack

| Technology | Application |
|---|---|
| Snowflake | Cloud data warehouse and analytical storage |
| SQL | Data transformation and analytical logic |
| dbt Core | Model development, dependency management, and testing |
| dbt Snowflake adapter | Snowflake connectivity from dbt |
| Power BI | Interactive dashboard and reporting |
| Python | Supporting data inspection, validation, and export workflows |
| Pandas and NumPy | Data manipulation and numerical analysis |
| Jupyter Notebook | Exploratory analysis and supporting workflows |
| Git and GitHub | Version control and project documentation |

**Architecture:** Snowflake stores the source events and transformed analytical data. dbt manages the staging, intermediate, and mart layers. The five exported marts are imported into Power BI for reporting.

## 3. Dataset

**Source:** [Retailrocket E-commerce Dataset on Kaggle](https://www.kaggle.com/datasets/retailrocket/ecommerce-dataset)

The dataset contains anonymised e-commerce interaction events, product-property records, and product category information.

### Source event fields

| Field | Description |
|---|---|
| `timestamp` | Event timestamp stored as Unix milliseconds |
| `visitorid` | Anonymised visitor identifier |
| `event` | Interaction type: `view`, `addtocart`, or `transaction` |
| `itemid` | Product identifier |
| `transactionid` | Transaction identifier, where available |

The raw event table used for the modernized pipeline is:

`RETAILROCKET_ANALYTICS.LANDING.EVENTS_RAW`

Raw dataset files are not included in this repository. Refer to the original dataset source for access.

## 4. Modernized Data Architecture

The project follows a layered analytical architecture.

```text
Retailrocket Source Dataset
            |
            v
      Snowflake
         LANDING
            |
            v
       dbt Staging
        STG_EVENTS
            |
            v
    dbt Intermediate
  Visitor–Product Events
            |
            v
       dbt Marts
    -------------------
    |        |        |
  Funnel  Conversion  Cohort
    |        |        |
    |   Product Performance
    |        |
    -------------------
            |
            v
     Exported CSV Marts
            |
            v
        Power BI
     Four Dashboard Pages
```

### Layer responsibilities

**Landing layer**

Stores the source event data in Snowflake.

**Staging layer**

Standardises the source event structure and removes exact duplicate records.

**Intermediate layer**

Identifies the first qualifying product view, first cart event after the view, and first transaction after the qualifying cart event for each visitor–product pair.

**Marts layer**

Produces business-oriented analytical datasets for Power BI and further analysis.

## 5. dbt Models

The dbt project is located at:

`dbt/retailrocket_dbt/`

It contains nine transformation models.

### Staging model

| Model | Purpose |
|---|---|
| `stg_events` | Standardises event records and removes exact duplicates |

### Intermediate models

| Model | Purpose |
|---|---|
| `int_visitor_item_first_view` | First recorded view for each visitor–product pair |
| `int_visitor_item_first_cart` | First qualifying cart event after the first view |
| `int_visitor_item_first_transaction` | First qualifying transaction after the first cart event |

### Analytical marts

| Mart | Purpose |
|---|---|
| `mart_product_funnel` | Product interaction and sequential conversion metrics |
| `mart_conversion_time` | Time between qualifying conversion stages and cumulative conversion windows |
| `mart_cohort_retention` | Monthly visitor cohort retention |
| `mart_product_performance` | Product-level views, carts, purchases, and conversion rates |
| `mart_product_opportunity` | Ranking of products meeting the opportunity eligibility criteria |

## 6. Analytical Methodology

### Product funnel

The funnel is calculated at the **visitor–product pair** level rather than the unique visitor level.

The qualifying sequence is:

1. First recorded product view.
2. First add-to-cart event occurring after that view.
3. First transaction occurring after the qualifying cart event.

A cart or purchase is included only when the required preceding event exists for the same visitor and product.

### Conversion-time analysis

The project measures elapsed time between:

- Product view and qualifying add-to-cart event.
- Qualifying add-to-cart event and subsequent transaction.

The mart includes average, median, P90, P95, and maximum conversion times.

It also evaluates cumulative conversion windows of one hour, 24 hours, and seven days.

### Cohort retention

- Cohort month is based on the visitor's first observed activity month.
- Any recorded event qualifies as activity.
- Retention is calculated as active visitors in an activity month divided by the original cohort size.
- The `AGE` field represents the number of months since the cohort's initial activity month.

This is an observed-activity cohort, not a registration or signup cohort.

### Product performance and opportunity

Product-level performance is evaluated using:

- Viewed visitor–product pairs.
- Carted visitor–product pairs.
- Purchased visitor–product pairs.
- View-to-cart conversion.
- Cart-to-purchase conversion.
- View-to-purchase conversion.

The opportunity analysis considers products with at least 100 viewed visitor–product pairs and at least one purchased pair. Eligible products are ranked by purchase volume and view-to-purchase conversion.

## 7. Key Analytical Results

The following results are based on the validated modernized analytical marts.

### Product funnel

| Metric | Result |
|---|---:|
| Viewed visitor–product pairs | 2,132,127 |
| Carted visitor–product pairs | 45,804 |
| Purchased visitor–product pairs | 16,695 |
| View-to-cart conversion | 2.15% |
| Cart-to-purchase conversion | 36.45% |
| View-to-purchase conversion | 0.78% |

**Interpretation:** The largest proportional drop-off occurs between product views and qualifying cart additions. This identifies an area for further investigation, but the available data does not establish the cause of the drop-off.

### Conversion-time results

| Conversion stage | Average | Median | P90 | P95 |
|---|---:|---:|---:|---:|
| View to Cart | 14.82 hours | 0.02 hours | 1.88 hours | 34.56 hours |
| Cart to Purchase | 5.83 hours | 0.07 hours | 0.84 hours | 4.45 hours |

The difference between average and median conversion time indicates a right-skewed distribution, where some long conversion intervals increase the average.

### Cumulative conversion windows

| Window | Purchased pairs | Conversion of viewed pairs |
|---|---:|---:|
| Within 1 hour | 12,897 | 0.60% |
| Within 24 hours | 15,064 | 0.71% |
| Within 7 days | 16,066 | 0.75% |

These windows are cumulative, not mutually exclusive.

### Cohort retention

The May 2015 first-observed activity cohort contains 307,574 visitors.

Its Month 1 retention rate is **4.76%**.

Retention represents continued observed activity, not necessarily repeat purchasing or confirmed customer loyalty.

### Product analysis

The product-performance mart contains 234,838 product records. The opportunity mart contains 1,418 eligible products after applying the minimum view and purchase criteria.

## 8. Data Quality and Validation

Data quality and reconciliation were important parts of the modernization process.

### Source and staging checks

| Check | Result |
|---|---:|
| Raw event rows | 2,756,101 |
| Exact duplicate rows identified | 460 |
| Staged event rows after deduplication | 2,755,641 |

Deduplication removes exact full-row duplicates. It does not collapse legitimate repeated interactions by the same visitor and product.

### dbt validation

The complete dbt build completed successfully:

| Status | Result |
|---|---:|
| Models built | 9 |
| Data tests passed | 7 |
| Warnings | 0 |
| Errors | 0 |
| Skipped nodes | 0 |

Independent reconciliation was also performed on the analytical outputs, including funnel metrics, cohort retention, product performance, and product opportunity rankings.

The detailed validation evidence is available in:

`reports/modernization_reconciliation.md`

## 9. Power BI Dashboard

The modernized dashboard is available at:

`Dashboard/Retailrocket_Modernized_Analytics.pbix`

It contains four analytical pages.

### Page 1 — Executive Overview

Provides a high-level summary of product views, cart additions, purchases, conversion rates, the product funnel, cumulative conversion windows, and most-viewed products.

### Page 2 — Product Performance Analysis

Examines product engagement, best-selling products, conversion efficiency, and purchase-versus-conversion rankings.

### Page 3 — Customer Cohort & Retention Analysis

Explores monthly cohort retention patterns, retention trends by cohort age, and cohort sizes.

### Page 4 — Product Conversion & Opportunity Analysis

Identifies products with views but no purchases, products added to carts but not purchased, and patterns between product engagement and conversion.

### Dashboard data sources

The five CSV files imported into Power BI are stored in:

`Dashboard/Retailrocket Modernized Analytics Data/`

| File |
|---|
| `mart_cohort_retention.csv` |
| `mart_conversion_time.csv` |
| `mart_product_funnel.csv` |
| `mart_product_opportunity.csv` |
| `mart_product_performance.csv` |

**Connection detail:** The current Power BI report uses exported CSV files from the Snowflake/dbt analytical marts. It does not use a live direct Snowflake connection.

## 10. Repository Structure

```text
Retailrocket-Product-Analytics-Modernized/
│
├── Dashboard/
│   ├── Retailrocket_Modernized_Analytics.pbix
│   └── Retailrocket Modernized Analytics Data/
│       ├── mart_cohort_retention.csv
│       ├── mart_conversion_time.csv
│       ├── mart_product_funnel.csv
│       ├── mart_product_opportunity.csv
│       └── mart_product_performance.csv
│
├── data/
│   ├── raw/
│   │   └── README.md
│   └── processed/
│       └── README.md
│
├── dbt/
│   └── retailrocket_dbt/
│       ├── dbt_project.yml
│       ├── models/
│       │   ├── staging/
│       │   ├── intermediate/
│       │   └── marts/
│       └── tests/
│
├── docs/
│   ├── metric_dictionary.md
│   └── project_charter.md
│
├── notebooks/
│   ├── 01_dataset_inspection.ipynb
│   ├── 02_data_cleaning.ipynb
│   └── 06_export_dashboard_data.ipynb
│
├── reports/
│   ├── README.md
│   └── modernization_reconciliation.md
│
├── sql/
│   ├── 02_product_funnel.sql
│   ├── 03_conversion_time.sql
│   ├── 04_customer_retention.sql
│   ├── 05_product_performance.sql
│   └── 06_product_opportunity_analysis.sql
│
├── .gitignore
└── README.md
```

The notebooks and standalone SQL scripts are retained as supporting analytical materials. The modernized transformation pipeline is maintained in the dbt project.

Raw source files, local credentials, generated dbt artifacts, and the Python virtual environment are excluded from version control.

## 11. Running the Modernized Pipeline

### Prerequisites

- Python, where required for supporting notebooks and export workflows.
- Snowflake account and an accessible warehouse.
- dbt Core.
- dbt Snowflake adapter.
- Power BI Desktop.

### Snowflake setup

Load the Retailrocket event dataset into the expected Snowflake source table:

`RETAILROCKET_ANALYTICS.LANDING.EVENTS_RAW`

The source configuration is defined in the dbt project.

### dbt setup

Configure your local dbt profile with Snowflake credentials. Keep credentials in the local dbt profiles configuration and do not commit them to GitHub.

Navigate to the dbt project directory:

```powershell
cd dbt/retailrocket_dbt
```

Check the Snowflake connection:

```powershell
dbt debug
```

Build the analytical models and execute their configured tests:

```powershell
dbt build
```

The Snowflake database, schema, warehouse, and profile settings must match your local environment.

### Power BI

Open:

`Dashboard/Retailrocket_Modernized_Analytics.pbix`

The report uses the five exported mart CSVs. When reproducing the dashboard with newly generated data, update the file paths to the corresponding exported mart files.

**Cost consideration:** Suspend the Snowflake warehouse when it is no longer required.

## 12. Methodological Limitations

1. **Visitor–product pair grain:** Funnel rates use visitor–product pairs, not distinct visitors.
2. **Observed event sequence:** The funnel requires view → add-to-cart → transaction events for the same visitor–product pair.
3. **No maximum conversion window:** The sequential funnel does not impose a maximum elapsed time between qualifying events. Long intervals may be included.
4. **Cohort definition:** First observed activity is used because actual signup dates are unavailable.
5. **Retention interpretation:** Any recorded event qualifies as activity; retention does not necessarily mean repeat purchasing.
6. **Incomplete follow-up:** The latest observed cohorts may not have complete future retention periods.
7. **Missing business context:** The event analysis does not establish acquisition channel, device, customer demographics, revenue, profit, average order value, or customer lifetime value.
8. **No causal inference:** The analysis identifies observed behavioural patterns, not proven causes of customer behaviour.

## 13. Dataset Attribution and License

This project uses the [Retailrocket E-commerce Dataset](https://www.kaggle.com/datasets/retailrocket/ecommerce-dataset).

The dataset is licensed under **Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)**. Attribution, non-commercial use, and applicable share-alike requirements must be respected when using or distributing the dataset and derivatives.

Raw dataset files are not redistributed in this repository. Refer to the original dataset page for the source and license information.

---

*This project is intended for educational and analytical purposes. All findings represent patterns observed in the available dataset and should be interpreted within the stated methodological limitations.*
