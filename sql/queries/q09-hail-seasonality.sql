-- this just returns the number of hail events and large hail events (bigger than 2 inches)
-- for each month in the Southeast states from 1996 to 2025
-- this also includes the land area of each state to normalize by area
-- we will hanlde normalization of days in the report

-- also is just looking at started events

-- should return 96 rows 12 per state for each month

WITH state_areas AS (
    SELECT
        state,
        SUM(land_sq_mi) AS land_sq_mi
    FROM course.counties
    GROUP BY state
)

SELECT
    s.state_abbr,
    EXTRACT(MONTH FROM e.begin_ts AT TIME ZONE 'UTC')::INT AS month,
    COUNT(*) AS hail_events,
    a.land_sq_mi
FROM prancer.storm_events e
JOIN prancer.states s
    ON e.state_fips = s.state_fips
JOIN state_areas a
    ON s.state_abbr = a.state
WHERE e.event_type = 'Hail'
    AND e.begin_ts >= '1996-01-01'
    AND e.begin_ts < '2026-01-01'
    AND s.state_abbr IN (
        'TX', 'LA', 'AL', 'GA',
        'FL', 'SC', 'NC', 'VA'
    )
GROUP BY
    s.state_abbr,
    month,
    a.land_sq_mi
ORDER BY
    s.state_abbr,
    month;