-- Average number of check-ins per weekday and shopper type over the last 4 weeks.
-- Only open days with check-ins of the shopper type count.
{{ config(
    post_hook="ALTER TABLE {{ this }} ADD PRIMARY KEY (id)"
) }}

WITH daily AS (
    SELECT
        date,
        shopper_type,
        COUNT(*) AS checkin_count
    FROM {{ ref('stg_directus__access_log') }}
    WHERE date > CURRENT_DATE - 28
    GROUP BY date, shopper_type
),

weekdaily AS (
    SELECT
        -- Prefixed with the ISO weekday number ("1 Monday") so Directus charts sort Monday first.
        TO_CHAR(date, 'ID FMDay') AS weekday_name,
        -- ISO weekday number (1 = Monday … 7 = Sunday) as numeric x-axis for Directus charts.
        EXTRACT(ISODOW FROM date)::INTEGER AS weekday,
        shopper_type,
        ROUND(AVG(checkin_count), 1) AS average_checkin_count
    FROM daily
    GROUP BY weekday_name, weekday, shopper_type
)

SELECT
    weekday_name || '_' || shopper_type AS id,
    weekday,
    weekday_name,
    shopper_type,
    average_checkin_count
FROM weekdaily
