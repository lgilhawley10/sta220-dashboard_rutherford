# scripts/02_merge.R
# Puts my clean sources together for each figure:
#   Figure 1: how Rutherford & Bergen County get to work
#         In:  data/commute_clean.csv, data/commute_clean_bergen.csv, data/fares_clean.csv
#         Out: data/commute_merged.csv
#   Figure 2: each train, bus, and car trip, with that mode's monthly cost
#         In:  data/transit_times_clean.csv, data/drive_times_clean.csv, data/fares_clean.csv,
#                  data/car_cost_clean.csv
#         Out: data/time_cost_merged.csv
# Run 01_import.R first.

# Packages and Load the Data ---------------------------------------------------------------------

library(tidyverse)

# Source 1, made by 01_import.R. geo_id is a code, so it is read as text.
commute <- read_csv(
  "data/commute_clean.csv",
  col_types = cols(geo_id = col_character())
)

# One row is one NJ town. Expect 564 rows and 8 columns.
dim(commute)
names(commute)
summary(commute)

# The benchmark, made by 01_import.R. Expect 1 row and 8 columns.
commute_bergen <- read_csv(
  "data/commute_clean_bergen.csv",
  col_types = cols(geo_id = col_character())
)

dim(commute_bergen)

# Source 2, made by 01_import.R.
fares <- read_csv("data/fares_clean.csv")

# One row is one way of getting to work. Expect 3 rows and 5 columns.
dim(fares)
names(fares)
summary(fares)

# Rutherford and the benchmark, stacked into one table.
places <- commute |>
  filter(str_detect(name, "^Rutherford borough")) |>
  bind_rows(commute_bergen) |>
  mutate(place = str_remove_all(name, " borough|, Bergen County|, New Jersey"))

# Expect 2 rows: Rutherford, Bergen County
dim(places)
places$place

# One row becomes one place and one mode, and each count becomes a percent of commuters.
mode_share <- places |>
  pivot_longer(
    cols = c(car, bus, train),
    names_to = "mode",
    values_to = "riders"
  ) |>
  mutate(pct = round(riders / commuters * 100, 1)) |> 
  select(geo_id, place, mode, riders, commuters, pct)

# One row is one place and one mode. Expect 6 rows and 6 columns.
dim(mode_share)
names(mode_share)
summary(mode_share)


# Know Your Key (Step 2) -------------------------------------------------------------------------

# 0 rows: place and mode together are a key in mode_share
mode_share |>
  count(place, mode) |>
  filter(n > 1)

# 0 rows: mode is a key in fares
fares |>
  count(mode) |>
  filter(n > 1)

# Can These Be Merged? (Step 3) ------------------------------------------------------------------
# My answers to the five questions:
#
#   Unit of analysis  Not the same. A row of mode_share is one place and one way of getting to
#                     work; a row of fares is one way of getting to work. Every place gets the
#                     same price for a mode, which is fine as a monthly pass costs the same no
#                     matter how many people buy it.
#   Time              ACS: 2020-2024 (5-year). Fares: checked on November 6, 2026, so they are today's
#                     prices. Not the same.
#   Key               mode, spelled the same way in both ("car", "bus", "train").
#   Format            mode is lowercase text in both. monthly_pass is a number in dollars.
#   Coverage          All 3 modes are in both. Car has no monthly pass, so its price is NA on
#                     purpose while driving costs (tolls, gas, parking) come from other sources later.
#
#   Verdict           Merge as is. fares is the right table: many rows of mode_share match one
#                     row of fares.


# Predict, Then Check (Step 5) -------------------------------------------------------------------

# Before the merge, what I expect:
# 1) Rows: 6, the same as mode_share (mode_share is the left table)
# 2) Columns: 6 (mode_share) + 4 (5 in fares - the key) = 10
# 3) Drops: none

anti_join(mode_share, fares, by = "mode")   # expect 0 rows

anti_join(fares, mode_share, by = "mode")   # expect 0 rows


# The Merge (Step 6) -----------------------------------------------------------------------------

# Say: "Start with mode_share, add the columns of fares, matching rows by mode; save it as
# commute_merged."
commute_merged <- mode_share |>
  left_join(fares, by = "mode")

# Three checks after the merge: expect 6 rows and 10 columns, and NA in monthly_pass only for car
dim(commute_merged)
names(commute_merged)
summary(commute_merged)

commute_merged |>
  select(place, mode, pct, monthly_pass)

# Save (Step 6) ----------------------------------------------------------------------------------

write_csv(commute_merged, "data/commute_merged.csv")
write_csv(commute_merged, "app/data/commute_merged.csv")


# Figure 2: Load the Data ------------------------------------------------------------------------
# Puts the travel times (one row per trip) next to what each way of getting to work costs a month.

# Source 3, made by 01_import.R: NJ Transit Trip Planner times
transit_times <- read_csv(
  "data/transit_times_clean.csv",
  col_types = cols(depart_time = col_character())
)

# One row is one morning train or bus. Expect 15 rows and 3 columns.
dim(transit_times)
names(transit_times)
summary(transit_times)

# Source 4, made by 01_import.R: Google Maps drive times
drive_times <- read_csv(
  "data/drive_times_clean.csv",
  col_types = cols(depart_time = col_character())
)
# One row is one weekday drive. Expect 13 rows and 3 columns.
dim(drive_times)
names(drive_times)
summary(drive_times)

# Source 2, made by 01_import.R: monthly pass prices
fares <- read_csv("data/fares_clean.csv")

# One row is one way of getting to work. Expect 3 rows and 5 columns (car's price is NA).
dim(fares)
names(fares)
summary(fares)

# Source 4, made by 01_import.R: the monthly cost of driving
car_cost <- read_csv("data/car_cost_clean.csv")

# One row: the car. Expect 1 row and 9 columns, monthly_cost about 996.55.
dim(car_cost)
names(car_cost)
summary(car_cost)


# Figure 2: Know Your Key (Step 2) ---------------------------------------------------------------

# 0 rows: mode is a key in fares
fares |>
  count(mode) |>
  filter(n > 1)

# mode is the key in car_cost too (it has one row). The trip files do not need a key: many trips
# share a mode, and that is what this merge is for.


# Figure 2: Can These Be Merged? (Step 3) --------------------------------------------------------
# My answers to the five questions:
#
#   Unit of analysis  Not the same. A row of the trip files is one trip; a row of fares is one
#                     mode; car_cost is one row for the car. Every trip by the same mode gets the
#                     same monthly cost, which is right: a monthly pass (or the car's monthly cost)
#                     does not depend on which train or bus you take.
#   Time              Trips: Tuesday mornings in December 2026 (trains and buses December 1, / drives December 8). 
#                     Costs: checked in November 2026. Close enough; the caption says both.
#   Key               mode, spelled the same everywhere ("train", "bus", "car").
#   Format            mode is lowercase text everywhere; minutes, monthly_pass, and monthly_cost are
#                     numbers.
#   Coverage          Train and bus are in transit_times and fares; car is in drive_times and
#                     car_cost. The times and the costs are each split across two files.
#
#   Verdict           Merge after a fix.
#   The fix           Stack the two trip files into one table of trips, and the two cost files into
#                     one table of costs (one row per mode). Then merge trips and costs by mode.


# Figure 2: The Fix (Step 4) ---------------------------------------------------------------------

# The trip files have the same three columns, so bind_rows() puts the drives under the trains and
# buses
trips <- bind_rows(transit_times, drive_times)

# One row is one trip. Expect 28 rows (6 trains, 9 buses, 13 drives) and 3 columns.
dim(trips)

trips |>
  count(mode)

# One monthly cost per mode: the pass price for train and bus (car's NA row is dropped), and the
# car's total from car_cost
costs <- fares |>
  filter(mode != "car") |>
  select(mode, monthly_cost = monthly_pass) |>
  bind_rows(select(car_cost, mode, monthly_cost))

# One row is one mode. Expect 3 rows and 2 columns (train 260, bus 150, car 996.55), and 0 rows
# from the key check
dim(costs)
costs

costs |>
  count(mode) |>
  filter(n > 1)


# Figure 2: Predict, Then Check (Step 5) ---------------------------------------------------------

# Before the merge, what I expect:
# 1) Rows: 28, the same as trips (trips is the left table)
# 2) Columns: 3 (trips) + 1 (2 in costs - key) = 4
# 3) Drops: none

anti_join(trips, costs, by = "mode")   # expect 0 rows

anti_join(costs, trips, by = "mode")   # expect 0 rows


# Figure 2: The Merge (Step 6) -------------------------------------------------------------------

# Say: "Start with trips, add the columns of costs, matching rows by mode; save it as
# time_cost_merged."
time_cost_merged <- trips |>
  left_join(costs, by = "mode")

# Three checks after the merge: expect 28 rows and 4 columns, and no NA in minutes or monthly_cost.
dim(time_cost_merged)
names(time_cost_merged)
summary(time_cost_merged)


# Figure 2: Save (Step 6) ------------------------------------------------------------------------

write_csv(time_cost_merged, "data/time_cost_merged.csv")
write_csv(time_cost_merged, "app/data/time_cost_merged.csv")