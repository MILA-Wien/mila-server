-- Relative frequencies of the 4-week shopping frequency histogram:
-- share of shoppers per check-in bucket within each shopper type.
{{ config(
    post_hook="ALTER TABLE {{ this }} ADD PRIMARY KEY (id)"
) }}

SELECT
    id,
    period_start,
    shopper_type,
    checkin_count,
    -- Percent of all shoppers of this type; buckets of one type sum to 100.
    ROUND(
        100.0 * shopper_count
        / NULLIF(SUM(shopper_count) OVER (PARTITION BY shopper_type), 0),
        1
    ) AS shopper_share
FROM {{ ref('dbt_monthly_checkin_freq_abs') }}
