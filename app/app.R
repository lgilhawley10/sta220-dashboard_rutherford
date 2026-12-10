# app/app.R
# The dashboard: Train, Bus, or Car? Commuting from Rutherford to Midtown Manhattan.
#   In:  app/data/commute_merged.csv and app/data/time_cost_merged.csv (made by 02_merge.R)
# Built from the class dashboard template, based on "Hello Shiny!"
# https://shiny.posit.co/r/gallery/start-simple/faithful/

library(shiny)
library(tidyverse)
library(ggiraph)       # points show a label when you hover over them


# The Data ---------------------------------------------------------------------------------------

# Figure 1. Made by scripts/02_merge.R. One row is one place (Rutherford or Bergen County) and one mode (bus, car, or train): 6 rows.
commute_merged <- read_csv(
  "data/commute_merged.csv",
  col_types = cols(geo_id = col_character())
)

# Figure 2. Made by scripts/02_merge.R. One row is one trip (train, bus, or car): 28 rows.
time_cost_merged <- read_csv(
  "data/time_cost_merged.csv",
  col_types = cols(depart_time = col_character())
)

# Some trips take the same time, so their points sit on top of each other.
# For the hover box, list every departure time that shares a point.
time_cost_merged <- time_cost_merged |>
  group_by(mode, minutes) |>
  mutate(times = paste(depart_time, collapse = ", ")) |>
  ungroup()

# The typical trip for each mode, for the labels on Figure 2.
labels <- time_cost_merged |>
  group_by(mode) |>
  summarize(
    average_minutes = round(mean(minutes)),
    monthly_cost = round(mean(monthly_cost))
  ) |>
  mutate(label = paste0(str_to_title(mode), ": about ", average_minutes, " min, $", monthly_cost, " a month"))

# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(
  
  titlePanel("Train, Bus or Car? Commuting from Rutherford to Midtown Manhattan"),
  p("For: those who work in New York City but live in Rutherford and have to commute to and from Manhattan each workday."),
  p("The decision: should you take the NJ Transit Bus, NJ Transit Train or drive yourself?"),
  
  selectInput(inputId = "pick", label = "Which way are you thinking of getting to work?", choices = unique(commute_merged$mode)),
  
  h3("Figure 1. How Rutherford gets to work, compared with Bergen County"),
  plotOutput(outputId = "fig_1", height = "500px"),
  p("Most Rutherford commuters drive (71%), but fewer than in Bergen County (81%). Rutherford commuters take the bus (13%) and train (6%) more often than Bergen County (9% and 2%)."),
  
  h3("Figure 2. Travel time and monthly cost"),
  girafeOutput(outputId = "fig_2", height = "600px"),  
  p("The train is the fastest (about 31 minutes to Penn Station) at $260 a month. The bus takes about 4 minutes longer (about 35 minutes to Port Authority) but costs $110 less, at $150. Driving is the slowest (about 44 minutes) and costs about $997 a month in tolls, gas, and parking: almost four times the train."),
  
  h3("What this dashboard cannot tell you"),
  p("The times are what the schedule and Google Maps expect, not delays on a bad day. They also leave out getting to the station and the walk or subway after you arrive in Manhattan. Google Maps gives each drive as a range, so each car point is the middle of that range. Driving costs are estimates based on one car (31 miles per gallon) and the average price of 5 garages near Penn Station. The Census numbers come from a survey of a small town, so they are not exact."),
  
  p("This dashboard uses data from the U.S. Census Bureau, NJ Transit, the Port Authority of New York and New Jersey, and the MTA, but it is not endorsed or certified by any of them. Conclusions drawn from these data are my own.")
)


# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  
  output$fig_1 <- renderPlot({
    
    ggplot(
      commute_merged,
      aes(
        x = pct,
        y = place,       # Rutherford on top, Bergen County on the bottom
        fill = place
      )
    ) +
      geom_col(aes(alpha = mode == input$pick)) +
      geom_text(aes(label = paste0(pct, "%")), hjust = -0.2, size = 5) +   # the percent at the end of each bar
      facet_wrap(~ mode) +                                                 # one panel per mode: bus, car, train
      scale_fill_manual(
        values = c("Rutherford" = "#1f4e79", "Bergen County" = "grey60"),
        guide = "none") +
      scale_alpha_manual(
        values = c(`TRUE` = 1, `FALSE` = 0.3), 
        guide = "none"
        ) +   
      scale_x_continuous(limits = c(0, 100)) +                             # every panel runs from 0 to 100 percent
    labs(
      title    = "Rutherford commuters take the train almost 3 times\nas often as Bergen County commuters",
      subtitle = "Percent of commuters who get to work each way, Rutherford and Bergen County\n(commuters = all workers minus those who work from home)",
      x        = "Percent of commuters, 2020-2024",
      y        = NULL,
      caption  = "Source: U.S. Census Bureau, American Community Survey 2020-2024 (5-year), table B08301."
  ) +
  theme_minimal(base_size = 14) +                                      # bigger text for a web page
  theme(plot.title.position = "plot")
    
  })
  
  output$fig_2 <- renderGirafe({
    
    fig2 <- ggplot(
      time_cost_merged,
      aes(
        x = minutes,
        y = monthly_cost,
        colour = mode
      )
    ) +
      geom_point_interactive(
        aes(
          alpha = mode == input$pick,
          tooltip = paste0(
            mode, ": ", minutes, " minutes, $", round(monthly_cost), " a month",
            "<br>Leaves at: ", times
          )
        ),
        size = 4
      ) +
      geom_text(
        data = labels,
        aes(x = average_minutes, y = monthly_cost, label = label),
        vjust = -1.2,
        size = 5
      ) +
      scale_colour_manual(
        values = c("train" = "#1f4e79", "bus" = "#2e8b57", "car" = "#b22222"),
        guide = "none"
      ) +
      scale_alpha_manual(values = c(`TRUE` = 0.8, `FALSE` = 0.2), guide = "none") +   # the other modes fade
      scale_x_continuous(limits = c(25, 55)) +
      scale_y_continuous(limits = c(0, 1100), labels = scales::dollar) +
      labs(
        title    = "The bus costs $110 a month less than the train and takes about 4 minutes longer;\ndriving is the slowest and costs almost four times as much as the train",
        subtitle = "Each point is one trip from Rutherford to Midtown leaving between 6 and 9 AM on a Tuesday.",
        x        = "Travel time (minutes)",
        y        = "Monthly cost",
        caption  = paste0(
          "Sources: NJ Transit Trip Planner (Tuesday, December 1, 2026) and fares (November 2026); Google Maps, typical\n",
          "traffic, every 15 minutes from 6 to 9 AM, the middle of its range (Tuesday, December 8, 2026); Port Authority and\n",
          "MTA tolls, AAA gas price, SpotHero parking (November 2026). Train to Penn Station; bus to Port Authority; car to Penn Station."
        )
      ) +
      theme(
        plot.title.position = "plot",                                     # line the title up with the left edge
        text = element_text(size = 14)                                    # bigger text for a web page
      )
    girafe(ggobj = fig2, width_svg = 11, height_svg = 7)
    
  })
}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)