-- Testing to see if the TX hail events for May match up 
-- with the results from the main query
-- just a sanity check

SELECT COUNT(*)
FROM prancer.storm_events e
JOIN prancer.states s
    ON e.state_fips = s.state_fips
WHERE s.state_abbr = 'TX'
  AND e.event_type = 'Hail'
  AND EXTRACT(MONTH FROM e.begin_ts) = 5
  AND e.begin_ts >= '1996-01-01'
  AND e.begin_ts < '2026-01-01';