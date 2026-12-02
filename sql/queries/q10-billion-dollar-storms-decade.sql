-- Question: Is there a trend in billion-dollar storm events per decade?
-- Client use: Long-term catastrophe trend modeling and avoiding underwriting bias from multi-year hurricane landfall droughts across the 8-state Southeast scope.
-- Row unit: One 10-year period (1996-2005, 2006-2015, or 2016-2025).
-- Exclusions: Events outside 1996-2025 (1995 pre-standardization records and partial-year 2026 records), events with NULL episode_id, and events outside TX, LA, AL, GA, FL, SC, NC, VA.
-- Test: sql/tests/test_q07-billion-dollar-storms-by-decade.sql

WITH binned_events AS (
    SELECT
        e.episode_id,
        COALESCE(e.damage_property_usd, 0) + COALESCE(e.damage_crops_usd, 0) AS damage_usd,
        CASE
            WHEN EXTRACT(YEAR FROM e.begin_ts) BETWEEN 1996 AND 2005 THEN 1
            WHEN EXTRACT(YEAR FROM e.begin_ts) BETWEEN 2006 AND 2015 THEN 2
            WHEN EXTRACT(YEAR FROM e.begin_ts) BETWEEN 2016 AND 2025 THEN 3
        END AS period_order
    FROM prancer.storm_events e
    JOIN prancer.states s
        ON e.state_fips = s.state_fips
    WHERE e.episode_id IS NOT NULL
      AND EXTRACT(YEAR FROM e.begin_ts) BETWEEN 1996 AND 2025
      AND s.state_abbr IN ('TX', 'LA', 'AL', 'GA', 'FL', 'SC', 'NC', 'VA')
),
episode_totals AS (
    SELECT
        period_order,
        episode_id,
        SUM(damage_usd) AS total_damage_usd
    FROM binned_events
    GROUP BY period_order, episode_id
    HAVING SUM(damage_usd) >= 1000000000
),
period_spine AS (
    SELECT 1 AS period_order, '1996–2005' AS decade_period
    UNION ALL SELECT 2, '2006–2015'
    UNION ALL SELECT 3, '2016–2025'
)
SELECT
    ps.period_order,
    ps.decade_period,
    COUNT(et.episode_id) AS billion_dollar_episodes,
    ROUND(COUNT(et.episode_id)::NUMERIC / 10.0, 2) AS episodes_per_year,
    ROUND(COALESCE(SUM(et.total_damage_usd), 0) / 1e9, 2) AS total_damage_billions,
    (
        SELECT MAX(e2.begin_ts)::DATE
        FROM prancer.storm_events e2
        JOIN prancer.states s2 ON e2.state_fips = s2.state_fips
        WHERE s2.state_abbr IN ('TX', 'LA', 'AL', 'GA', 'FL', 'SC', 'NC', 'VA')
    ) AS newest_event_date
FROM period_spine ps
LEFT JOIN episode_totals et
    ON ps.period_order = et.period_order
GROUP BY ps.period_order, ps.decade_period
ORDER BY ps.period_order;
