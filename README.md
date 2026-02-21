# Event Calendar

A simple iOS calendar app that shows events in **daily**, **weekly**, and **monthly** views.

## Overview

- **Daily** – Time slots for a single day.
- **Weekly** – Week view with overlapping events.
- **Monthly** – Month grid; tap a day to switch to daily view.


## Project Structure

```
EventCalendar/
├── Jobs/
│   ├── EventsCalendarRootVC.swift    # Root: hosts calendar + daily/weekly/monthly
│   ├── EventsCalendarConfiguration.swift  # Shared config (mode, date, events, callbacks)
│   ├── CalendarEvent.swift          # Event model (bookingDate, startTime, endTime, etc.)
│   ├── dailyJobs/                   # Daily view + VM + cells
│   ├── weeklyJobs/                  # Weekly view + VM + cells
│   └── monthlyJobs/                 # Monthly view + VM + cells
├── Base/                             # BaseVC, BaseVM
└── Utilities/
```

## How It Works

1. **Configuration** – `EventsCalendarConfiguration` holds `mode`, `date`, `events`, and optional callbacks (`onViewModeChange`, `onDateChange`). The root builds this and passes it when showing a child VC.

2. **Loading events** – Each child (Daily, Weekly, Monthly) uses the same pattern:
   - **`loadFromConfiguration()`** (or, for weekly, `loadFromConfiguration(startDate:endDate:)`) gets events from `configuration.events` and filters by the current day/week/month.
   - **`applyEvents(_:)`** updates the view model and UI with the filtered list.

3. **Event data** – Sample events are provided by `addEventsToTable()` in `EventsCalendarRootVC`. Replace this with your own API or data source; as long as you pass `[CalendarEvent]` in the config, all three views will display them (filtered by their range).

## Requirements

- iOS (Swift)
- RxSwift / RxCocoa

## Build

Open the Xcode project and run on a simulator or device.
