//
//  CalendarPageLayout.swift
//  CalendarDemo
//

/// Dimensions of a month page, shared by the data and view layers.
nonisolated enum CalendarPageLayout {
    static let daysPerWeek = 7
    /// Six weeks fit any month, which keeps every page the same height.
    static let weeksPerMonth = 6
    static let daysPerPage = daysPerWeek * weeksPerMonth
}
