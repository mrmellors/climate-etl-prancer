-- Test: q12-flood-damage-frequency-severity-state.sql
-- Purpose: Validate episode-level flood and hurricane damage data
-- across the eight target states and three complete decades.
-- Expected result: Zero rows returned.

WITH validation AS (
    SELECT
        state_fips,
        episode_id,
        CASE
            WHEN event_type IN (
                'Hurricane',
                'Hurricane (Typhoon)'
            ) THEN 'Hurricane'
            ELSE 'Flood'
        END AS peril,
        CASE
            WHEN EXTRACT(YEAR FROM begin_ts) <= 2005 THEN 1
            WHEN EXTRACT(YEAR FROM begin_ts) <= 2015 THEN 2
            ELSE 3
        END AS period_order,
        COUNT(*) AS event_count,
        SUM(damage_property_usd) AS episode_damage_usd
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
    GROUP BY
        state_fips,
        episode_id,
        peril,
        period_order
)

-- Test 1: No invalid episode summaries
SELECT
    'Invalid episode summary' AS failure,
    COUNT(*) AS failure_count
FROM validation
WHERE episode_damage_usd IS NULL
   OR episode_damage_usd < 0
   OR event_count <= 0
HAVING COUNT(*) > 0

UNION ALL

-- Test 2: All eight target states are represented
SELECT
    'Missing target states',
    8 - COUNT(DISTINCT state_fips)
FROM validation
HAVING COUNT(DISTINCT state_fips) <> 8

UNION ALL

-- Test 3: Each state has flood data for all three decades
SELECT
    'Incomplete state-level flood coverage',
    COUNT(*)
FROM (
    SELECT state_fips
    FROM validation
    WHERE peril = 'Flood'
    GROUP BY state_fips
    HAVING COUNT(DISTINCT period_order) = 3
) AS complete_states
HAVING COUNT(*) <> 8

UNION ALL

-- Test 4: Both peril categories are represented
SELECT
    'Missing peril category',
    2 - COUNT(DISTINCT peril)
FROM validation
HAVING COUNT(DISTINCT peril) <> 2

UNION ALL

-- Test 5: Positive total property damage for loss concentration
SELECT
    'Invalid total property damage',
    1::bigint
FROM validation
HAVING COALESCE(SUM(episode_damage_usd), 0) <= 0;