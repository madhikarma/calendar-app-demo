//
//  CalendarDependencies.swift
//  CalendarDemo
//

import Foundation

/// Decides which implementations the calendar uses.
enum CalendarDependencies {
    /// To use the backend, replace the repository with:
    ///
    ///     RemoteCalendarRepository(client: URLSessionAPIClient(baseURL: baseURL), calendar: calendar)
    static func makeService(calendar: Calendar) -> any CalendarService {
        DefaultCalendarService(
            repository: LocalCalendarRepository(calendar: calendar),
            calendar: calendar
        )
    }
}
