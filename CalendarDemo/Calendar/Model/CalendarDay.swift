//
//  CalendarDay.swift
//  CalendarDemo
//

import Foundation

/// A single slot in a month's grid.
nonisolated struct CalendarDay: Hashable, Sendable {
    /// Start of the day.
    let date: Date
    /// Day of the month, e.g. `20`.
    let number: Int
    /// `false` for the leading/trailing days that belong to an adjacent month.
    let isInDisplayedMonth: Bool
}
