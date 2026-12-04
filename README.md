# sta220-dashboard_rutherford

**Train, Bus, or Car? Commuting from Rutherford to Midtown Manhattan.** My final project for STA 220.

## What is this?

A dashboard for people who live in Rutherford, New Jersey (Bergen County), and work
in Midtown Manhattan, deciding how to get to work: the NJ Transit train (Rutherford to New York Penn
Station), the NJ Transit bus (Rutherford to the Port Authority Bus Terminal), or driving. Figure 1
shows how Rutherford commuters get to work next to the benchmark, Bergen County. Figure 2 puts each
way's travel time next to its monthly cost. A dropdown highlights the way the reader is leaning
toward in both figures.

Dashboard: https://lgilhawley.shinyapps.io/rutherford-commute/

## Where did the data come from?

**Source 1. American Community Survey (ACS) 2020-2024 5-year estimates, U.S. Census Bureau, table
B08301, Means of Transportation to Work.** New Jersey, Bergen County, and every New Jersey town.
- Downloaded November 6, 2026: https://data.census.gov/table/ACSDT5Y2024.B08301?g=040XX00US34_050XX00US34003_040XX00US34$0600000
  (**Download Table Data**, then **Download .ZIP**).
- The three files from the zip are in `data/`, unchanged.
- Columns used: `_001E` all workers, `_002E` car, `_011E` bus, `_013E` commuter rail (NJ Transit
  trains), `_021E` worked from home.

**Source 2. NJ Transit, monthly pass prices.** Fare Finder, https://www.njtransit.com, checked
November 6, 2026.
- Train $260 (Rutherford to New York Penn Station), bus $150 (Rutherford to Port Authority).
- Typed by hand into `data/njt_fares.csv`.

**Source 3. NJ Transit Trip Planner, travel times.** https://www.njtransit.com, checked November
24, 2026.
- 6 trains and 9 buses leaving Rutherford 6:00 to 9:00 AM on Tuesday, December 1, 2026.
- Typed by hand into `data/transit_times.csv`.

**Source 4. Driving time and monthly cost.** Typed by hand; each row has its source and date.
- `data/drive_times.csv`: Google Maps, every 15 minutes from 6:00 to 9:00 AM on Tuesday, December 8, 2026 (the middle of Google's typical range), checked December 4, 2026.
- `data/car_costs.csv`: Lincoln Tunnel toll (Port Authority), congestion toll (MTA), gas price
  (AAA New Jersey), 31 mpg (2018 Nissan Altima), 22 miles round trip (Google Maps), and parking.
- `data/parking_garages.csv`: 5 garages near Penn Station (SpotHero, November 24, 2026); their
  average is the parking price.


## Manually curating data for import into R

NJ Transit and Google Maps have no files to download for these numbers, so five files in `data/` were
typed by hand: `njt_fares.csv`, `transit_times.csv`, `drive_times.csv`, `car_costs.csv`, and
`parking_garages.csv`. For each:

1. Look up: I looked each number up on the source named above, on the date named above, and saved a
   screenshot (in the research log).
2. Type: I typed one row per item into a new CSV, with numbers only (no `$` or "min").
3. Source: where the file has the columns, each row has its source and the date I checked it.
4. Missing on purpose: car has no monthly pass, so its price in `njt_fares.csv` is left blank (it
   reads as NA). The car's monthly cost comes from `car_costs.csv` instead.
5. Check: `transit_times.csv` has 15 rows (6 trains, 9 buses), `drive_times.csv` 5, and
   `car_costs.csv` 7.

## How do I run it?

Open `sta220-dashboard_rutherford.Rproj`, then run the scripts in order: `scripts/01_import.R`,
`scripts/02_merge.R`, `scripts/03_mode_transport.R`, `scripts/04_time_cost.R`. Each one reads files
from `data/` and writes a file, so each can be run on its own once the scripts before it have been
run once. To open the dashboard, open `app/app.R` and click Run App.

Made with R version 4.6.1, tidyverse version 2.0.0, shiny, and ggiraph (for the hover labels in the app).

## What does each script do?

- `01_import.R` reads each source and writes a clean CSV to `data/`:
  `commute_clean.csv` (one row per town), `commute_clean_bergen.csv` and `commute_clean_nj.csv` (one
  row each), `fares_clean.csv` (one row per mode), `transit_times_clean.csv` (one row per train or bus
  trip), `drive_times_clean.csv` (one row per drive), and `car_cost_clean.csv` (one row: the monthly
  cost of driving = tolls + gas + parking).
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
  commute_clean.csv, commute_clean_bergen.csv, commute_clean_nj.csv   # made by 01_import.R
  fares_clean.csv, transit_times_clean.csv,                           # made by 01_import.R
    drive_times_clean.csv, car_cost_clean.csv
  commute_merged.csv, time_cost_merged.csv # made by 02_merge.R
scripts/                                   # run in order by number
output/
  figures/mode_transport.png               # made by 03_mode_transport.R
  figures/time_cost.png                    # made by 04_time_cost.R
app/
  app.R                                    # the dashboard
  data/                                    # copies of the two merged files, made by 02_merge.R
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

- **Rows before:** the trips, 20 (one row is a trip: 6 trains, 9 buses, 5 drives); the monthly
  costs, 3 (one row is a mode: train $260, bus $150, car $996.55).
- **The key:** `mode`.
- **Rows after:** 20 (the trips are the left table); all 20 matched.
- **Not matched:** none.
- **Missing inside:** none.

## Who made it, and when was it last updated?

Luke Gilhawley, The College of New Jersey, December 2026
