SELECT
    id,
    date,
    DATE_TRUNC('week', date)::DATE AS week,
    DATE_TRUNC('month', date)::DATE AS month,
    membership,
    coshopper,
    -- whether the shopper is a member or coshopper
    CASE
        WHEN coshopper IS NULL THEN 'Mitglied'
        ELSE 'MiteinkäuferIn'
    END AS shopper_type,
    -- The person who checked in: the member themselves, or the co-shopper.
    CASE
        WHEN coshopper IS NULL THEN membership::TEXT
        ELSE coshopper::TEXT
    END AS shopper
FROM {{ source('directus', 'milaccess_log') }}
-- Last 12 complete months plus the current month, starting on the first of a month.
WHERE date >= DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '12 months'
    -- Fewer than 10 check-ins means the shop was closed (e.g. test scans).
    AND date IN (
        SELECT date
        FROM {{ source('directus', 'milaccess_log') }}
        GROUP BY date
        HAVING COUNT(*) >= 10
    )
