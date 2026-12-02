-- sanity check for q10; zero rows = pass.
-- testing only events over $1billion are retained

WITH episode_totals AS (
    SELECT
        e.episode_id,
        SUM(COALESCE(e.damage_property_usd, 0) + COALESCE(e.damage_crops_usd, 0)) AS total_damage_usd
    FROM prancer.storm_events e
    JOIN prancer.states s
        ON e.state_fips = s.state_fips
    WHERE e.episode_id IS NOT NULL
      AND EXTRACT(YEAR FROM e.begin_ts) BETWEEN 1996 AND 2025
      AND s.state_abbr IN ('TX', 'LA', 'AL', 'GA', 'FL', 'SC', 'NC', 'VA')
    GROUP BY e.episode_id
    HAVING SUM(COALESCE(e.damage_property_usd, 0) + COALESCE(e.damage_crops_usd, 0)) >= 1000000000
)
SELECT *
FROM episode_totals
WHERE total_damage_usd < 1000000000;
