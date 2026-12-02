
# Seasonal Hail Exposure Aggregation

**Tool:** ChatGPT (GPT-6)
**Phase:** Writing
**Date:** December 1, 2026

## Request

Help develop a SQL query and Python analysis for our climate ETL report that examines how hail exposure changes throughout the year across TX, LA, AL, GA, FL, SC, NC, and VA.

Use prancer.storm_events, prancer.states, and course.counties to aggregate reported hail events by state and month from 1996 through the last complete calendar year.

Because the states differ substantially in geographic size, we will normalize the number of hail events by the number of days in each month and the state's land area, reporting the average number of events per day per 10,000 square miles.

Also help calculate comparisons between states and between spring and winter for the report.

## What was used

- SQL aggregation of hail events by state and month.
- County land-area aggregation to get state land areas.
- Python calculations for days per month and normalized hail frequency.
- Inclusion of months with zero reported events.
- Comparisons of May hail frequency and spring versus winter.
- Interpretation of the results for the climate report.

## Verification

Reviewed the query structure and resulting monthly and state-level summaries. Compared raw event counts with normalized frequencies to understand the effect of accounting for land area.

Implementation:
[Climate report](../../reports/report.qmd)
