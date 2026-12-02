-- Average number of check-ins per open day in each calendar month,
-- split into members and co-shoppers.
-- Only open days with check-ins of the shopper type count, as in dbt_daily_checkin_count.
{{ config(
    post_hook="ALTER TABLE {{ this }} ADD PRIMARY KEY (id)"
) }}

SELECT
    month::TEXT || '_' || shopper_type AS id,
    month,
    shopper_type,
    ROUND(AVG(checkin_count), 1) AS average_checkin_count
FROM {{ ref('dbt_daily_checkin_count') }}
-- Complete months only
WHERE month < DATE_TRUNC('month', CURRENT_DATE)
GROUP BY month, shopper_type
