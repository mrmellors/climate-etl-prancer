-- Client question: Which states saw the biggest rise in flood
-- property damage, and is that rise driven by frequency or severity?
-- Additional objective: Identify the concentration of property
-- damage among extreme hurricane and flood episodes.
-- Row unit: One state, episode, peril, and 10-year period.
-- Damage is expressed in nominal USD.

WITH relevant_events AS (
    SELECT
        CASE state_fips
            WHEN '01' THEN 'Alabama'
            WHEN '12' THEN 'Florida'
            WHEN '13' THEN 'Georgia'
            WHEN '22' THEN 'Louisiana'
            WHEN '37' THEN 'North Carolina'
            WHEN '45' THEN 'South Carolina'
            WHEN '48' THEN 'Texas'
            WHEN '51' THEN 'Virginia'
        END AS state_abbr,
        episode_id,
        event_type,
        begin_ts,
        damage_property_usd,
        EXTRACT(YEAR FROM begin_ts)::integer AS event_year
    FROM prancer.storm_events
    WHERE state_fips IN (
        '01', '12', '13', '22',
        '37', '45', '48', '51'
    )
      AND event_type IN (
          'Flood',
          'Flash Flood',
          'Coastal Flood',
          'Lakeshore Flood',
          'Hurricane',
          'Hurricane (Typhoon)'
      )
      AND begin_ts >= '1996-01-01'
      AND begin_ts < '2026-01-01'
      AND episode_id IS NOT NULL
      AND damage_property_usd IS NOT NULL
      AND damage_property_usd >= 0
),
classified_events AS (
    SELECT
        *,
        CASE
            WHEN event_type IN (
                'Hurricane',
                'Hurricane (Typhoon)'
            ) THEN 'Hurricane'
            ELSE 'Flood'
        END AS peril,
        CASE
            WHEN event_year <= 2005 THEN '1996-2005'
            WHEN event_year <= 2015 THEN '2006-2015'
            ELSE '2016-2025'
        END AS decade_period,
        CASE
            WHEN event_year <= 2005 THEN 1
            WHEN event_year <= 2015 THEN 2
            ELSE 3
        END AS period_order
    FROM relevant_events
)
SELECT
    state_abbr,
    episode_id,
    peril,
    decade_period,
    period_order,
    COUNT(*) AS event_count,
    SUM(damage_property_usd) AS episode_damage_usd,
    MIN(begin_ts)::date AS episode_date,
    MAX(begin_ts)::date AS newest_event_date
FROM classified_events
GROUP BY
    state_abbr,
    episode_id,
    peril,
    decade_period,
    period_order
ORDER BY
    state_abbr,
    period_order,
    episode_damage_usd DESC;