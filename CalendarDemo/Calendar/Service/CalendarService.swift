//
//  CalendarService.swift
//  CalendarDemo
//

import Foundation

/// Calendar use cases for view models.
nonisolated protocol CalendarService: Sendable {
    /// Returns a complete page of days, ready to show in the grid.
    /// - Parameter month: The first day of the month.
    func days(forMonth month: Date) async throws -> [CalendarDay]
}

nonisolated enum CalendarServiceError: Error, Equatable {
    /// The days don't fill the month's grid exactly, e.g. some are missing or out of order.
    case incompletePage
}

/// Checks that data fits the grid, whichever repository it came from.
nonisolated struct DefaultCalendarService: CalendarService {
    let repository: any CalendarRepository
    let calendar: Calendar

    func days(forMonth month: Date) async throws -> [CalendarDay] {
        let days = try await repository.days(forMonth: month)
        // The grid looks days up by position, so a short page would crash and a gap would
        // put dates under the wrong weekday.
        guard isCompletePage(days, forMonth: month) else {
            throw CalendarServiceError.incompletePage
        }
        return days
    }

    /// A page starts on the first weekday, in the week containing the 1st, and has no gaps.
    private func isCompletePage(_ days: [CalendarDay], forMonth month: Date) -> Bool {
        guard days.count == CalendarPageLayout.daysPerPage,
              let first = days.first,
              calendar.component(.weekday, from: first.date) == calendar.firstWeekday,
              days.prefix(CalendarPageLayout.daysPerWeek).contains(where: {
                  calendar.isDate($0.date, inSameDayAs: month)
              }) else { return false }

        return zip(days, days.dropFirst()).allSatisfy { day, next in
            guard let expected = calendar.date(byAdding: .day, value: 1, to: day.date) else { return false }
            return calendar.isDate(next.date, inSameDayAs: expected)
        }
    }
}
