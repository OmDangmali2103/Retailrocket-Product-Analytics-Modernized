with cohort_month as (
    select
        visitor_id,
        min(date_trunc('month', event_timestamp)) as cohort_month
    from {{ ref('stg_events') }}
    group by visitor_id
),

activity_month as (
    select
        visitor_id,
        date_trunc('month', event_timestamp) as activity_month
    from {{ ref('stg_events') }}
    group by visitor_id, DATE_TRUNC('month', event_timestamp)
),

cohort_age as (
    select
        c.cohort_month,
        a.activity_month,
        count(distinct a.visitor_id) as active_users,
        datediff(month, c.cohort_month, a.activity_month) as age
    from cohort_month c
    join activity_month a on c.visitor_id = a.visitor_id
    where datediff(month, c.cohort_month, a.activity_month) >= 0
    group by 1, 2, 4
),

cohort_size as (
    select
        cohort_month,
        count(distinct visitor_id) as cohort_users
    from cohort_month
    group by 1
),

active_visitors as (
    select
        c.cohort_month,
        c.activity_month,
        c.age,
        c.active_users,
        cs.cohort_users,
        (round((c.active_users * 100.0 / NULLIF(cs.cohort_users, 0)), 2)) as retention_pct
    from cohort_age c
    join cohort_size cs on c.cohort_month = cs.cohort_month
)



SELECT
    cohort_month,
    activity_month,
    age,
    cohort_users,
    active_users,
    retention_pct
FROM active_visitors
ORDER BY cohort_month, age