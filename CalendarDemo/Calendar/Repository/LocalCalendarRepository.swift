//
//  LocalCalendarRepository.swift
//  CalendarDemo
//

import Foundation

/// Computes calendar data on the device. Used until the backend is available.
nonisolated struct LocalCalendarRepository: CalendarRepository {
    let calendar: Calendar

    func days(forMonth month: Date) async throws -> [CalendarDay] {
        let daysPerWeek = CalendarPageLayout.daysPerWeek
        let weekday = calendar.component(.weekday, from: month)
        let leadingDays = (weekday - calendar.firstWeekday + daysPerWeek) % daysPerWeek

        return (0..<CalendarPageLayout.daysPerPage).map { slot in
            let date = calendar.startOfDay(
                for: calendar.date(byAdding: .day, value: slot - leadingDays, to: month)!
            )
            return CalendarDay(
                date: date,
                number: calendar.component(.day, from: date),
                isInDisplayedMonth: calendar.isDate(date, equalTo: month, toGranularity: .month)
            )
        }
    }
}
