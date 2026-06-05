WITH cleaned_users AS (
    SELECT
        user_id,
        promo_signup_flag,
        CASE
            WHEN signup_datetime ~ '^[0-9]{1,2}[./-][0-9]{1,2}[./-][0-9]{2,4}'
            THEN TO_TIMESTAMP(REGEXP_REPLACE(TRIM(signup_datetime), '[./-]', '-', 'g'), 'DD-MM-YY HH24:MI')::DATE
        END AS signup_date
    FROM cohort_users_raw
),
cleaned_events AS (
    SELECT
        user_id,
        event_type,
        --revenue,
        CASE
            WHEN event_datetime ~ '^[0-9]{1,2}[./-][0-9]{1,2}[./-][0-9]{2,4}'
            THEN TO_TIMESTAMP(REGEXP_REPLACE(TRIM(event_datetime), '[./-]', '-', 'g'), 'DD-MM-YY HH24:MI')::DATE
        END AS event_date
    FROM cohort_events_raw
),
joined_data AS (
    SELECT
        u.user_id,
        u.promo_signup_flag,
        u.signup_date,
        DATE_TRUNC('month', u.signup_date)::DATE AS cohort_month,
        e.event_date,
        DATE_TRUNC('month', e.event_date)::DATE AS activity_month
    FROM cleaned_users u
    JOIN cleaned_events e ON u.user_id = e.user_id
    WHERE u.signup_date IS NOT NULL
      AND e.event_date IS NOT NULL
      AND e.event_type IS NOT NULL
      AND e.event_type != 'test_event'
)
SELECT
    promo_signup_flag,
    cohort_month,
    (DATE_PART('year', activity_month) * 12 + DATE_PART('month', activity_month))
    - (DATE_PART('year', cohort_month) * 12 + DATE_PART('month', cohort_month)) AS month_offset,
    COUNT(DISTINCT user_id) AS users_total
FROM joined_data
WHERE activity_month BETWEEN '2025-01-01' AND '2025-06-01'
GROUP BY promo_signup_flag, cohort_month, month_offset
ORDER BY promo_signup_flag, cohort_month, month_offset;
