-- Average number of check-ins per open day in each calendar week (Monday to Sunday),
-- split into members and co-shoppers.
-- Only open days with check-ins of the shopper type count, as in dbt_daily_checkin_count.
{{ config(
    post_hook="ALTER TABLE {{ this }} ADD PRIMARY KEY (id)"
) }}

SELECT
    week::TEXT || '_' || shopper_type AS id,
    week,
    shopper_type,
    ROUND(AVG(checkin_count), 1) AS average_checkin_count
FROM {{ ref('dbt_daily_checkin_count') }}
-- Current week and the last 11 complete weeks.
WHERE week >= DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '11 weeks'
GROUP BY week, shopper_type
