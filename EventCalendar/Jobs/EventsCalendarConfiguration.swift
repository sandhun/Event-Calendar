//
//  EventsCalendarConfiguration.swift
//  EventCalendar
//
//  Common configuration for daily, weekly, and monthly calendar views.
//

import Foundation

/// View mode for the calendar (daily / weekly / monthly).
public enum ViewMode {
    case daily
    case weekly
    case monthly
}

/// Single configuration used for daily, weekly, and monthly calendar child VCs.
/// Pass to setVC(with:) to show the correct view with shared callbacks.
public struct EventsCalendarConfiguration {
    public let mode: ViewMode
    public let date: Date
    public let events: [CalendarEvent]
    public var onViewModeChange: ((ViewMode) -> Void)?
    public var onDateChange: ((Date) -> Void)?

    public init(
        mode: ViewMode,
        date: Date = Date(),
        events: [CalendarEvent] = [],
        onViewModeChange: ((ViewMode) -> Void)? = nil,
        onDateChange: ((Date) -> Void)? = nil
    ) {
        self.mode = mode
        self.date = date
        self.events = events
        self.onViewModeChange = onViewModeChange
        self.onDateChange = onDateChange
    }
}
