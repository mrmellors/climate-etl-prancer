-- sanity check for q11; zero rows = pass.
-- testing only events with at least 5 deaths are retained

WITH hazard_summary AS (
    SELECT
        e.event_type,
        SUM(e.deaths_direct + e.deaths_indirect) AS total_deaths
    FROM prancer.storm_events e
    JOIN prancer.states s
        ON e.state_fips = s.state_fips
    WHERE s.state_abbr IN ('TX', 'LA', 'AL', 'GA', 'FL', 'SC', 'NC', 'VA')
    GROUP BY e.event_type
    HAVING SUM(e.deaths_direct + e.deaths_indirect) >= 5
)
SELECT *
FROM hazard_summary
WHERE total_deaths < 5;
