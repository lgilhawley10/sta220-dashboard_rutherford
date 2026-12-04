# scripts/01_import.R
# Reads four sources from the files in data/ and writes clean CSVs for each.
#
#   Source 1: U.S. Census Bureau, American Community Survey 2020-2024 (5-year), table B08301, Means
#             of Transportation to Work, for New Jersey, Bergen County, and every New Jersey town
#             . Downloaded from data.census.gov on November 6, 2026.
#             https://data.census.gov/table/ACSDT5Y2024.B08301?g=040XX00US34_050XX00US34003_040XX00US34$0600000
#             In:  data/ACSDT5Y2024.B08301-Data.csv (from the download's zip, unchanged)
#             Out: data/commute_clean.csv, one row per town
#                  data/commute_clean_bergen.csv, one row: Bergen County
#                  data/commute_clean_nj.csv, one row: New Jersey
#
#   Source 2: NJ Transit, Tickets and Fares, monthly pass prices (rail: Rutherford to New York Penn
#             Station; bus: Rutherford to the Port Authority Bus Terminal). Checked on njtransit.com
#             on Nov 6, 2026. There is no file to download, so I typed the prices into a small CSV
#             (the README lists every step).
#             In:  data/njt_fares.csv (typed by hand)
#             Out: data/fares_clean.csv, one row per mode
#   
#   Sources 3-4 (NJ Transit travel times and driving, typed by hand) are described in their own sections below.
# Packages ---------------------------------------------------------------------------------------

library(tidyverse)


# Source 1: ACS, Means of Transportation to Work -------------------------------------------------

# Column codes:
#   B08301_001E: Total workers 16 and over
#   B08301_002E: Car, truck, or van
#   B08301_011E: Bus
#   B08301_013E: Long-distance train or commuter rail (NJ Transit trains)
#   B08301_021E: Worked from home
commute_raw <- read_csv(
  "data/ACSDT5Y2024.B08301-Data.csv",
  col_select = c(
    geo_id  = GEO_ID,
    name    = NAME,
    workers = B08301_001E,
    car     = B08301_002E,
    bus     = B08301_011E,
    train   = B08301_013E,
    wfh     = B08301_021E
  ),                                                      
  col_types = cols(.default = col_character()),                  
  na = c("", "-", "**", "***")                                   
)

# The second row repeats the label so drop it
commute_raw <- filter(commute_raw, geo_id != "Geography")

# New Jersey and Bergen County are benchmarks, not towns, so they get their own files
commute_raw_nj <- filter(commute_raw, name == "New Jersey")

commute_raw_bergen <- filter(commute_raw, name == "Bergen County, New Jersey")

commute_raw <- filter(commute_raw, !name %in% c("New Jersey", "Bergen County, New Jersey"))

# One row is one place: every county subdivision. Expect 569 rows and 7 columns.
# all variable types should be character
dim(commute_raw)
names(commute_raw)
summary(commute_raw)

# New Jersey and Bergen County are intact: expect 1 row and 7 columns each, all characters
dim(commute_raw_nj)
dim(commute_raw_bergen)


# Clean geo_id and turn the counts into numbers
commute_clean <- commute_raw |>
  filter(!str_detect(name, "not defined")) |>                    
  mutate(
    geo_id = str_remove(geo_id, "0600000US"),                    
    workers = as.numeric(workers),
    car = as.numeric(car),
    bus = as.numeric(bus),
    train = as.numeric(train),
    wfh = as.numeric(wfh),
    commuters = workers - wfh
  )

# Clean for Bergen County (different geo id)
commute_clean_bergen <- commute_raw_bergen |>
  mutate(
    geo_id = str_remove(geo_id, "0500000US"),
    workers = as.numeric(workers),
    car = as.numeric(car),
    bus = as.numeric(bus),
    train = as.numeric(train),
    wfh = as.numeric(wfh),
    commuters = workers - wfh
  )

# Clean for nj (different geo id)
commute_clean_nj <- commute_raw_nj |>
  mutate(
    geo_id = str_remove(geo_id, "0400000US"),
    workers = as.numeric(workers),
    car = as.numeric(car),
    bus = as.numeric(bus),
    train = as.numeric(train),
    wfh = as.numeric(wfh),
    commuters = workers - wfh
  )

# One row is one town (expect 564). 8 variables (commuters is new!)
dim(commute_clean)
names(commute_clean)
summary(commute_clean)

# expect 1 row and 8 columns each
dim(commute_clean_bergen)
summary(commute_clean_bergen)

dim(commute_clean_nj)
summary(commute_clean_nj)

# the key check: 0 rows means geo_id is a key
commute_clean |>
  count(geo_id) |>
  filter(n > 1)

commute_clean |>
  filter(str_detect(name, "^Rutherford borough"))


# Source 2: NJ Transit, monthly pass prices ------------------------------------------------------

fares_raw <- read_csv(
  "data/njt_fares.csv",
  col_types = cols(.default = col_character())                   # every column as text first
)

# One row is one way of getting to work. Expect 3 rows (train, bus, car) and 5 columns.
dim(fares_raw)
names(fares_raw)
summary(fares_raw)

# Turn the price into a number
fares_clean <- fares_raw |>
  mutate(monthly_pass = as.numeric(monthly_pass))

# Expect 3 rows and 5 columns
dim(fares_clean)
names(fares_clean)
summary(fares_clean)

# the key check: 0 rows means mode is a key
fares_clean |>
  count(mode) |>
  filter(n > 1)


# Source 3: NJ Transit travel times (typed by hand) ----------------------------------------------
#
#   NJ Transit Trip Planner (njtransit.com), checked November 24, 2026, for departures from
#   Rutherford between 6:00 and 9:00 AM on Tuesday, December 1, 2026. There is no file to
#   download, so I typed each trip into a small CSV (the README lists every step).
#   Train: Rutherford station to New York Penn Station (changing at Secaucus Junction)
#   Bus: Rutherford to the Port Authority Bus Terminal
#   In:  data/transit_times.csv (typed by hand)
#   Out: data/transit_times_clean.csv, one row per trip

transit_raw <- read_csv(
  "data/transit_times.csv",
  col_types = cols(.default = col_character())                   # Set default column to character
)

# One row is one morning trip. Expect 15 rows (6 trains, 9 buses) and 7 columns, all character.
dim(transit_raw)
names(transit_raw)
summary(transit_raw)

# Turn the minutes into a number and keep the columns the figure needs
transit_clean <- transit_raw |>
  mutate(minutes = as.numeric(minutes)) |>
  select(mode, depart_time, minutes)

# Expect 15 rows and 3 columns; minutes from 29 to 36
dim(transit_clean)
summary(transit_clean)

# 6 trains and 9 buses
transit_clean |>
  count(mode)


# Source 4: Driving (typed by hand) --------------------------------------------------------------
#
#   No file to download, so I typed these into small CSVs (the README lists every step):
#   #   data/drive_times.csv: Google Maps, Rutherford station to New York Penn Station, every 15
#     minutes from 6:00 to 9:00 AM on Tuesday, December 8, 2026; Google gives a range, so I use
#     the middle (checked December 4, 2026)
#   data/car_costs.csv: one row per cost item, each with its source: Lincoln Tunnel toll (Port
#     Authority), congestion toll (MTA), gas price (AAA), miles per gallon, round-trip miles
#     (Google Maps), parking (average of the 5 garages in data/parking_garages.csv), workdays
#   Out: data/drive_times_clean.csv, one row per drive
#        data/car_cost_clean.csv, one row: the monthly cost of driving

drive_raw <- read_csv(
  "data/drive_times.csv",
  col_types = cols(.default = col_character())
)

car_costs_raw <- read_csv(
  "data/car_costs.csv",
  col_types = cols(.default = col_character())
)

# One row is one drive. Expect 13 rows and 9 columns.
dim(drive_raw)
names(drive_raw)

# One row is one cost item. Expect 7 rows and 5 columns.
dim(car_costs_raw)
car_costs_raw


# The drives, in the same columns as the train and bus trips
drive_clean <- drive_raw |>
  mutate(
    mode = "car",
    minutes = (as.numeric(minutes_low) + as.numeric(minutes_high))/2
  ) |>
  select(mode, depart_time, minutes)

# Expect 13 rows and 3 columns; minutes from 31.5 to 47.5
dim(drive_clean)
summary(drive_clean)


# One row with a column for each cost item, then add them up for a month:
#   tolls:   (Lincoln Tunnel + congestion toll) x workdays
#   gas:     round-trip miles x workdays / miles per gallon x price per gallon
#   parking: monthly price
car_cost_clean <- car_costs_raw |>
  mutate(amount = as.numeric(amount)) |>
  select(item, amount) |>
  pivot_wider(names_from = item, values_from = amount) |>
  mutate(
    mode = "car",
    monthly_cost = (lincoln_tunnel_toll + congestion_toll) * workdays +
      round_trip_miles * workdays / mpg * gas_price +
      parking
  )

# Expect 1 row and 9 columns; monthly_cost about 996.55
dim(car_cost_clean)
car_cost_clean$monthly_cost


# Save -------------------------------------------------------------------------------------------

write_csv(commute_clean, "data/commute_clean.csv")

write_csv(commute_clean_bergen, "data/commute_clean_bergen.csv")

write_csv(commute_clean_nj, "data/commute_clean_nj.csv")

write_csv(fares_clean, "data/fares_clean.csv")

write_csv(transit_clean, "data/transit_times_clean.csv")

write_csv(drive_clean, "data/drive_times_clean.csv")

write_csv(car_cost_clean, "data/car_cost_clean.csv")