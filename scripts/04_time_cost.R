# scripts/04_time_cost.R
# Figure 2: from Rutherford to Midtown, which way of getting to work is fastest, and what does each cost a month?
#   Scatter plot: each point is one trip leaving between 6 and 9 AM on a Tuesday.
#   In:  data/time_cost_merged.csv (made by 02_merge.R)
#   Out: output/figures/time_cost.png
# Run 01_import.R and 02_merge.R first.


# Packages and Load the Data ---------------------------------------------------------------------

library(tidyverse)

time_cost_merged <- read_csv(
  "data/time_cost_merged.csv",
  col_types = cols(depart_time = col_character())   # a clock time like "06:14": keep it as text
)

# One row is one trip: one point each. Expect 28 rows and 4 columns.
dim(time_cost_merged)
names(time_cost_merged)
summary(time_cost_merged)


# The Typical Trip, in Numbers -------------------------------------------------------------------

# One row per mode: how many trips, the average minutes, and the monthly cost.
mode_summary <- time_cost_merged |>
  group_by(mode) |>
  summarize(
    trips = n(),
    average_minutes = round(mean(minutes)),
    monthly_cost = round(mean(monthly_cost))
  )

# Expect bus: 9 trips, 35 minutes, $150
#        car: 13, 44, $997
#        train: 6, 31, $260
mode_summary

# A label for each mode, placed at its average trip
labels <- mode_summary |>
  mutate(label = paste0(str_to_title(mode), ": about ", average_minutes, " min, $", monthly_cost, " a month"))


# The Figure -------------------------------------------------------------------------------------

fig2 <- ggplot(
  time_cost_merged,
  aes(
    x = minutes,
    y = monthly_cost,
    colour = mode
  )
) +
  geom_point(size = 2.5, alpha = 0.6) +                          # see-through, so overlapping trips look darker
  geom_text(
    data = labels,
    aes(x = average_minutes, y = monthly_cost, label = label),
    vjust = -1.2,
    size = 3
  ) +
  scale_colour_manual(
    values = c("train" = "#1f4e79", "bus" = "#2e8b57", "car" = "#b22222"),
    guide = "none"
  ) +
  scale_x_continuous(limits = c(25, 55)) +
  scale_y_continuous(limits = c(0, 1100), labels = scales::dollar) +
  labs(
    title    = "The bus costs $110 a month less than the train and takes about 4 minutes longer;\ndriving is the slowest and costs almost four times as much as the train",
    subtitle = "Each point is one trip from Rutherford to Midtown leaving between 6 and 9 AM on a Tuesday",
    x        = "Travel time (minutes)",
    y        = "Monthly cost",
    caption  = paste0(
      "Sources: NJ Transit Trip Planner (Tuesday, December 1, 2026) and fares (November 2026); Google Maps, typical\n",
      "traffic, every 15 minutes from 6 to 9 AM, the middle of its range (Tuesday, December 8, 2026); Port Authority and\n",
      "MTA tolls, AAA gas price, SpotHero parking (November 2026). Train to Penn Station; bus to Port Authority; car to Penn Station."
    ),
    # alt text does not show on the plot; a Shiny app can pass it to screen readers
    alt      = paste(
      "Scatterplot of 28 weekday morning trips from Rutherford to Midtown Manhattan. The x-axis is travel time",
      "in minutes; the y-axis is monthly cost. The 6 train trips take 29 to 34 minutes (about 31) and cost $260",
      "a month. The 9 bus trips take 29 to 36 minutes (about 35) and cost $150. The 13 drives take 31.5 to 47.5",
      "minutes (about 44) and cost about $997 a month in tolls, gas, and parking."
    )
  ) +
  theme(
    plot.title.position = "plot",                  # line the title up with the left edge of the figure
    plot.title = element_text(size = 10),
    plot.caption = element_text(size = 7),
    plot.subtitle = element_text(size = 9),
    axis.title = element_text(size = 8.5)
  )

fig2

# Git does not keep empty folders, so make output/figures if it is not there yet
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

ggsave(
  "output/figures/time_cost.png",
  fig2,
  width = 7,
  height = 4.6,
  dpi = 300,
  bg = "white"
)