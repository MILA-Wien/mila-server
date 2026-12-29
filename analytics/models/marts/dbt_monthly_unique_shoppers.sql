-- Number of distinct members and co-shoppers who checked in per calendar month.
{{ config(
    post_hook="ALTER TABLE {{ this }} ADD PRIMARY KEY (id)"
) }}

SELECT
    month::TEXT || '_' || shopper_type AS id,
    month,
    shopper_type,
    -- defaults to BIGINT which is not supported by aggregations in directus insights
    -- setting aggregation is required for valid graphql query in line chart
    COUNT(DISTINCT shopper)::INTEGER AS unique_shopper_count
FROM {{ ref('stg_directus__access_log') }}
-- Complete months only; the current month would show too few shoppers.
WHERE month < DATE_TRUNC('month', CURRENT_DATE)
GROUP BY month, shopper_type
