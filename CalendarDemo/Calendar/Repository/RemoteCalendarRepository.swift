//
//  RemoteCalendarRepository.swift
//  CalendarDemo
//

import Foundation

/// Fetches calendar data from the backend and maps it to app models.
///
/// The endpoint and JSON are placeholders that mirror `CalendarDay`, as there is no
/// backend yet. Changing them should only affect this file:
///
///     GET calendar/days?month=2026-12-01&firstWeekday=2
///     { "days": [{ "date": "2026-11-30", "number": 30, "isInDisplayedMonth": false }, ...] }
///
/// `firstWeekday` is `1` for Sunday to `7` for Saturday.
nonisolated struct RemoteCalendarRepository: CalendarRepository {
    let client: any APIClient
    let calendar: Calendar

    func days(forMonth month: Date) async throws -> [CalendarDay] {
        let response: CalendarDaysResponse = try await client.get(Endpoint(
            path: "calendar/days",
            queryItems: [
                URLQueryItem(
                    name: "month",
                    value: month.formatted(Date.ISO8601FormatStyle(timeZone: calendar.timeZone).year().month().day())
                ),
                URLQueryItem(name: "firstWeekday", value: String(calendar.firstWeekday))
            ]
        ))
        return try response.days.map { day in
            CalendarDay(
                date: try startOfDay(from: day.date),
                number: day.number,
                isInDisplayedMonth: day.isInDisplayedMonth
            )
        }
    }

    /// Reads `yyyy-MM-dd` as a day in the user's time zone.
    ///
    /// API dates are always Gregorian, whichever calendar the user has chosen. They are parsed
    /// by hand because a date formatter can fail on days that have no midnight.
    private func startOfDay(from string: String) throws -> Date {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone

        let parts = string.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3,
              let date = gregorian.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) else {
            throw CalendarRepositoryError.invalidDate(string)
        }
        return gregorian.startOfDay(for: date)
    }
}

nonisolated enum CalendarRepositoryError: Error, Equatable {
    /// The backend sent a date that isn't in `yyyy-MM-dd` format.
    case invalidDate(String)
}

// MARK: - Response

/// Kept separate from `CalendarDay` so that the JSON can change without affecting the app.
nonisolated private struct CalendarDaysResponse: Decodable, Sendable {
    struct Day: Decodable, Sendable {
        let date: String
        let number: Int
        let isInDisplayedMonth: Bool
    }

    let days: [Day]
}
