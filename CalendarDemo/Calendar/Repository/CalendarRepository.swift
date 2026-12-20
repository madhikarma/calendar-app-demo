//
//  CalendarRepository.swift
//  CalendarDemo
//

import Foundation

/// Source of calendar data. Hides whether it is local or remote, and always returns app models.
nonisolated protocol CalendarRepository: Sendable {
    /// Returns every day on a month's page, including those of adjacent months.
    /// - Parameter month: The first day of the month.
    func days(forMonth month: Date) async throws -> [CalendarDay]
}
