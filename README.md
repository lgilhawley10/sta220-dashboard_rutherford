# sta220-dashboard_rutherford

**Train, Bus, or Car? Commuting from Rutherford to Midtown Manhattan.** My final project for STA 220.

## What is this?

A dashboard for young professionals who live in Rutherford, New Jersey (Bergen County), and work in
Midtown Manhattan, deciding how to get to work: the NJ Transit train (Rutherford to New York Penn
Station), the NJ Transit bus (Rutherford to the Port Authority Bus Terminal), or driving. Figure 1
shows how Rutherford commuters get to work next to the benchmark, Bergen County. Figure 2 puts each
trip's travel time next to its monthly cost. A dropdown highlights the way the reader is leaning
toward in both figures, and hovering over a point in Figure 2 shows that trip's details.

Dashboard: https://lgilhawley.shinyapps.io/rutherford-commute/

## Where did the data come from?

**Source 1. American Community Survey (ACS) 2020-2024 5-year estimates, U.S. Census Bureau, table
B08301, Means of Transportation to Work.**
- To see the numbers I use (Rutherford and Bergen County only):
  https://data.census.gov/table/ACSDT5Y2024.B08301?g=050XX00US34003_060XX00US3400365280
- Downloaded November 6, 2026, for New Jersey, Bergen County, and every New Jersey town:
  https://data.census.gov/table/ACSDT5Y2024.B08301?g=040XX00US34_050XX00US34003_040XX00US34$0600000
  (**Download Table Data**, then **Download .ZIP**). The three files from the zip are in `data/`,
  unchanged.
- Columns used: `_001E` all workers, `_002E` car, truck, or van, `_011E` bus, `_013E` long-distance
  train or commuter rail (where NJ Transit trains are counted), `_021E` worked from home.
- Citation: U.S. Census Bureau, "Means of Transportation to Work," American Community Survey 5-Year
  Estimates Detailed Tables, Table B08301, 2024,
  https://data.census.gov/table/ACSDT5Y2024.B08301?g=050XX00US34003_060XX00US3400365280, accessed on
  November 6, 2026.

**Source 2. NJ Transit, monthly pass prices.** Fare Finder on https://www.njtransit.com, checked
November 6, 2026.
- Train $260 (Rutherford to New York Penn Station), bus $150 (Rutherford to Port Authority).
- Typed by hand into `data/njt_fares.csv`.

**Source 3. NJ Transit Trip Planner, travel times.** https://www.njtransit.com/trip-planner-to,
checked November 24, 2026.
- Every train (6) and bus (9) leaving Rutherford between 6:00 and 9:00 AM on Tuesday, December 1,
  2026: scheduled minutes from departure to arrival. To check: enter Rutherford to New York Penn
  Station (train) or Port Authority Bus Terminal (bus), any Tuesday, 6:00 to 9:00 AM.
- Typed by hand into `data/transit_times.csv`.

**Source 4. Driving time and monthly cost.** Typed by hand; each row has its source and date.
- `data/drive_times.csv`: Google Maps, Rutherford to New York Penn Station, **Depart at** every 15
  minutes from 6:00 to 9:00 AM on Tuesday, December 8, 2026 (13 drives), checked December 4, 2026.
  The 6:00 AM search: https://www.google.com/maps/dir/Rutherford,+New+Jersey/Penn+Station,+New+York,+NY+10119/@40.7889894,-74.2159013,11z/data=!3m2!4b1!5s0x89c257298d491215:0x18eedea375c1f52c!4m17!4m16!1m5!1m1!1s0x89c2f8a3d5ad4a91:0xcc06685dd9371d00!2m2!1d-74.1070537!2d40.8262504!1m5!1m1!1s0x89c259ae15b2adcb:0x7955420634fd7eba!2m2!1d-73.993519!2d40.750568!2m3!6e0!7e2!8j1796709600
  (change the time to see the others). Google gives a typical range (for example, 18 to 45 minutes
  at 6:00 AM), so I typed both ends and the script uses the middle.
- `data/car_costs.csv`: Lincoln Tunnel E-ZPass peak toll, $16.79 (Port Authority of NY and NJ,
  https://www.panynj.gov/tolls); Congestion Relief Zone toll after the $3 Lincoln Tunnel crossing
  credit, $6.00 (MTA, https://www.mta.info/fares-tolls/tolls/congestion-relief-zone/about); gas,
  $3.8759 a gallon (AAA New Jersey average, November 19, 2026, https://gasprices.aaa.com/?state=NJ);
  31 mpg (2018 Nissan Altima); 22 miles round trip (Google Maps); parking; 21 workdays a month.
- `data/parking_garages.csv`: 5 garages near Penn Station on SpotHero
  (https://spothero.com/destination/nyc/new-york-penn-station-parking, monthly, total price with
  fees, November 24, 2026); their average, $460.20, is the parking price.
- Gas prices, parking prices, and Google's ranges change daily, so these links show today's values;
  the CSVs record what I saw and the date I checked it.

**Requested: Borough of Rutherford, commuter parking permit records (OPRA).** Requested from the
Borough Clerk on October 30, 2026: the number of monthly commuter parking permits issued for each
Borough lot near Rutherford station, by month, January 2022 to September 2026, and any waiting
list (names, addresses, and plates redacted).
The request and every response are in the research log.

**Disclaimer.** This project uses data from the U.S. Census Bureau, NJ Transit, the Port Authority
of New York and New Jersey, and the MTA, but it is not endorsed or certified by any of them.
Conclusions drawn from these data are my own.

## Manually curating data for import into R

NJ Transit, Google Maps, AAA, and SpotHero have no files to download for these numbers, so five
files in `data/` were typed by hand: `njt_fares.csv`, `transit_times.csv`, `drive_times.csv`,
`car_costs.csv`, and `parking_garages.csv`. For each:

1. Look up: I looked each number up on the source named above, on the date named above.
2. Type: I typed one row per item into a new CSV, with numbers only (no `$` or "min").
3. Source: each row has its source and the date I checked it.
4. Missing on purpose: car has no monthly pass, so its price in `njt_fares.csv` is left blank (it
   reads as NA). The car's monthly cost comes from `car_costs.csv` instead.
5. Check: `transit_times.csv` has 15 rows (6 trains, 9 buses), `drive_times.csv` 13, and
   `car_costs.csv` 7.

## How do I run it?

Open `sta220-dashboard_rutherford.Rproj`, then run the scripts in order: `scripts/01_import.R`,
`scripts/02_merge.R`, `scripts/03_mode_transport.R`, `scripts/04_time_cost.R`. Each one reads files
from `data/` and writes a file, so each can be run on its own once the scripts before it have been
run once. To open the dashboard, open `app/app.R` and click **Run App**.

Made with R version 4.6.1, tidyverse version 2.0.0, shiny, and ggiraph (for the hover labels in the
app). Install ggiraph once with `install.packages("ggiraph")`.

## What does each script do?

- `01_import.R` reads each source and writes a clean CSV to `data/`:
  `commute_clean.csv` (one row per New Jersey town), `commute_clean_bergen.csv` (one row: Bergen
  County), `fares_clean.csv` (one row per mode), `transit_times_clean.csv` (one row per train or bus
  trip), `drive_times_clean.csv` (one row per drive, the middle of Google's range), and
  `car_cost_clean.csv` (one row: the monthly cost of driving = tolls + gas + parking).
- `02_merge.R` makes the data for each figure and saves a copy of each in `app/data/`:
  - Figure 1: stacks Rutherford with Bergen County, turns each count into a percent of commuters, and
    adds the monthly pass price: `commute_merged.csv`.
  - Figure 2: stacks the train, bus, and car trips and adds each mode's monthly cost:
    `time_cost_merged.csv`.
- `03_mode_transport.R` draws Figure 1, the percent of commuters who drive, take the bus, or take the
  train, in Rutherford and Bergen County: `output/figures/mode_transport.png`.
- `04_time_cost.R` draws Figure 2, travel time against monthly cost, one point per trip:
  `output/figures/time_cost.png`.
- `app/app.R` is the dashboard. It reads only the files in `app/data/`.

## What is in each folder?

```
data/
  ACSDT5Y2024.B08301-Data.csv              # Source 1, exactly as downloaded (with its two
  ACSDT5Y2024.B08301-Column-Metadata.csv   #   companion files from the same zip)
  ACSDT5Y2024.B08301-Table-Notes.txt
  njt_fares.csv                            # Source 2, typed by hand
  transit_times.csv                        # Source 3, typed by hand
  drive_times.csv, car_costs.csv,          # Source 4, typed by hand
    parking_garages.csv
  commute_clean.csv, commute_clean_bergen.csv                   # made by 01_import.R
  fares_clean.csv, transit_times_clean.csv,                     # made by 01_import.R
    drive_times_clean.csv, car_cost_clean.csv
  commute_merged.csv, time_cost_merged.csv # made by 02_merge.R
scripts/                                   # run in order by number
output/
  figures/mode_transport.png               # made by 03_mode_transport.R
  figures/time_cost.png                    # made by 04_time_cost.R
app/
  app.R                                    # the dashboard
  data/                                    # copies of the two merged files, made by 02_merge.R
research_log.docx                          # research log: timeline, OPRA, coding decisions, AI use
gilhawley_luke_final_project.docx          # 1-page executive summary
```

Never edit the downloaded files; the scripts make everything else, so rerun them instead of editing
their output.

## How the sources were merged

From `02_merge.R`, Figure 1:

- **Rows before:** Rutherford and Bergen County, 1 row each, turned into 6 (one row is a place and a
  mode: bus, car, or train); `fares_clean` 3 (one row is a mode).
- **The key:** `mode`, spelled the same in both (`bus`, `car`, `train`).
- **Rows after:** 6 (Rutherford and Bergen County is the left table); all 6 matched.
- **Not matched:** none.
- **Missing inside:** `monthly_pass` is NA for car on purpose, because a car has no monthly pass.

From `02_merge.R`, Figure 2:

- **Rows before:** the trips, 28 (one row is a trip: 6 trains, 9 buses, 13 drives); the monthly
  costs, 3 (one row is a mode: train $260, bus $150, car $996.55).
- **The key:** `mode`.
- **Rows after:** 28 (the trips are the left table); all 28 matched.
- **Not matched:** none.
- **Missing inside:** none.

## Who made it, and when was it last updated?

Luke Gilhawley, The College of New Jersey. Last updated December 10, 2026.
