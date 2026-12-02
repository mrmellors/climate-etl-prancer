-- Question: Which storm types are consistently under-counted in property damage relative to the deaths they cause?
-- Client use: Identifying high-mortality, low-property-loss perils across the 8-state Southeast scope where standard P&C property loss models understate human casualty exposure.
-- Row unit: One NOAA storm event_type.
-- Exclusions: Events outside TX, LA, AL, GA, FL, SC, NC, VA, and event types with fewer than 5 total deaths across the loaded scope to avoid single-event ratio distortion.
-- Test: sql/tests/test_q08-under-counted-damage-vs-deaths.sql

WITH hazard_summary AS (
    SELECT
        e.event_type,
        COUNT(*) AS event_count,
        SUM(e.deaths_direct + e.deaths_indirect) AS total_deaths,
        SUM(COALESCE(e.damage_property_usd, 0)) AS total_property_damage_usd,
        MAX(e.begin_ts)::DATE AS newest_event_date
    FROM prancer.storm_events e
    JOIN prancer.states s
        ON e.state_fips = s.state_fips
    WHERE s.state_abbr IN ('TX', 'LA', 'AL', 'GA', 'FL', 'SC', 'NC', 'VA')
    GROUP BY e.event_type
    HAVING SUM(e.deaths_direct + e.deaths_indirect) >= 5
)
SELECT
    event_type,
    event_count,
    total_deaths,
    ROUND(total_property_damage_usd / 1e6, 2) AS total_property_damage_millions,
    ROUND(total_property_damage_usd / NULLIF(total_deaths, 0), 0) AS damage_per_death_usd,
    RANK() OVER (ORDER BY total_deaths DESC) AS death_rank,
    RANK() OVER (ORDER BY total_property_damage_usd DESC) AS damage_rank,
    (RANK() OVER (ORDER BY total_property_damage_usd DESC) - RANK() OVER (ORDER BY total_deaths DESC)) AS rank_gap,
    newest_event_date
FROM hazard_summary
ORDER BY damage_per_death_usd ASC, total_deaths DESC;
