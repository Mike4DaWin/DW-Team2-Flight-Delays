# Airport Flight Delays and Weather Conditions

Team 2 · CSCI 7435 Data Warehousing, Fall 2026 · Michael Ford, Seonghyeon Kim

This is a MySQL 8 star-schema warehouse of every scheduled flight departing Atlanta (ATL) in January 2026 (BTS on-time data). Each flight is joined to the hourly ATL weather report (NOAA LCD) in effect at its scheduled departure.

## Files

| File | What it does |
|---|---|
| `Team2_Final_schema_load.sql` | Builds and loads the whole warehouse on a clean MySQL 8 server. It is `etl/01`–`08` in run order. |
| `Team2_Final_olap_queries.sql` | The four business-question queries, each labeled with its OLAP operation and C-steps |
| `Team2_Final_performance.sql` | Before/after `EXPLAIN ANALYZE` for the summary table |
| `etl/01`–`08` | The same build as separate scripts: staging, crosswalk, star schema DDL, cleaning, dimensions, fact, summary table |
| `Team2_Final_make_schema_load.sh` | Regenerates `Team2_Final_schema_load.sql` after an `etl/` script changes |
| `data/` | NOAA CSV, and the BTS CSV zipped (GitHub rejects files over 100 MB) |

## How to run

Requirements: MySQL Server 8.0.14 or later, and the root password. `Team2_Final_schema_load.sql` turns on `local_infile` itself, so the account must be allowed to set it.

1. Unzip the BTS file into `data/`, keeping its name:
   - Mac: `unzip "data/On_Time_Reporting_Carrier_On_Time_Performance_(1987_present)_2026_1.zip" -d data`
   - Windows: right-click the zip, choose Extract All, and pick the `data` folder.

   Don't open and save the CSVs in Excel or Numbers. Saving changes the line endings, and the load checks then fail.
2. From the repository root, build the warehouse (about 30 seconds to 2 minutes). On Windows, use Command Prompt, not PowerShell.
   ```
   mysql --local-infile=1 -u root -p --table < Team2_Final_schema_load.sql
   ```
3. Run the queries and the performance comparison:
   ```
   mysql -u root -p --table < Team2_Final_olap_queries.sql
   mysql -u root -p --table < Team2_Final_performance.sql
   ```

Every check prints `PASS` or `FAIL`. The build is deterministic: a rerun gives the same counts and results.

## Expected results

**Load reconciliation**

| Stage | BTS flights | NOAA reports |
|---|---|---|
| Source file → staging | 544,003 | 14,923 |
| In scope | 24,595 ATL departures | 736 January FM-15 hourly reports |
| Cleaned + rejected | 24,595 + 0 | 736 + 0 |
| Warehouse | 24,595 fact rows | 736 `dim_weather` rows + Unknown |

- **Dimensions** (each includes the Unknown row, key 0):
  - `dim_date` 366
  - `dim_time` 1,441
  - `dim_airline` 14 (SCD Type 2)
  - `dim_dest_airport` 142
  - `dim_weather` 737
  - `dim_cancel_reason` 6
- **Fact checks:** the grain check finds 0 duplicates, and the orphan check finds 0 for all six dimensions. 46 flights use weather key 0: no ATL report falls within 120 minutes, because of a gap on Jan 6.
- **Summary table** `agg_carrier_hour_weather`: 659 rows, and its totals equal the fact table's.

**Queries**

- **Q1 (slice + drill-down):** the worst hour is 05:00 (26.7 min average departure delay, 116 flights), then 17:00 (18.2 min).
- **Q2 (roll-up):** cancellation rate is 25.7% in inclement hours vs 2.7% in clear hours, 9.6 times higher.
- **Q3 (slice + roll-up):** shares of delay-cause minutes are Carrier 48.3%, Late aircraft 26.4%, NAS 19.7%, Weather 5.4%, Security 0.3%.
- **Q4 (dice + pivot):**
  - In clear weather, Delta has 35,835 late-aircraft minutes (49.3%) and Frontier 18,305 (25.2%).
  - All carriers combined: Morning 15,788 → Afternoon 30,363 → Evening 26,242 minutes.

**Performance**

Q4 is identical on both tables (0 differences).

| | Reads | Time |
|---|---|---|
| Fact table | 23,365 rows, plus 3 dimension lookups each | about 70 ms |
| Summary table | 398 rows | about 0.6 ms |

Times vary by machine.

## Data sources

- Bureau of Transportation Statistics. (2026). *Reporting carrier on-time performance (1987–present), January 2026* [Data set]. U.S. Department of Transportation. https://transtats.bts.gov/Fields.asp?gnoyr_VQ=FGJ
- National Centers for Environmental Information. (2026). *Local climatological data (LCD) version 2, station USW00013874, Hartsfield-Jackson Atlanta International Airport* [Data set]. NOAA. https://www.ncei.noaa.gov/access/search/data-search/local-climatological-data-v2

Both are U.S. government works.

## Troubleshooting

- **Error 2068 or 3948:** `--local-infile=1` was left off, or the load was run from Workbench. Run step 2 in Terminal or Command Prompt.
- **Error 29 (file not found):** the command wasn't run from the repository root, or the BTS zip wasn't extracted into `data/`.
- **`unknown variable 'login-path'`:** `--login-path` must be the first option.
