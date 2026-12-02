-- Number of shop check-ins per open day, split into members and co-shoppers.
-- Only days with check-ins of a shopper type have a row for that type.
{{ config(
    post_hook="ALTER TABLE {{ this }} ADD PRIMARY KEY (id)"
) }}

SELECT
    date::TEXT || '_' || shopper_type AS id,
    date,
    week,
    month,
    shopper_type,
    -- defaults to BIGINT which is not supported by aggregations in directus insights
    -- setting aggregation is required for valid graphql query in line chart
    COUNT(*)::INTEGER AS checkin_count
FROM {{ ref('stg_directus__access_log') }}
GROUP BY date, week, month, shopper_type
