//
//  CalendarViewModel.swift
//  CalendarDemo
//

import Foundation
import Observation

/// Owns the calendar's state and date logic. Knows nothing about UIKit or SwiftUI.
///
/// Months are addressed by index, from `0` to `monthCount - 1`, and their days are
/// computed on demand so that a wide range costs nothing up front.
@Observable
final class CalendarViewModel {
    static let daysPerWeek = 7
    /// Six weeks fit any month, which keeps every page the same height.
    static let weeksPerMonth = 6
    static let daysPerPage = daysPerWeek * weeksPerMonth

    let calendar: Calendar
    let monthCount: Int

    private(set) var today: Date
    private(set) var selectedDate: Date?
    private(set) var visibleMonthIndex: Int

    private let firstMonth: Date
    private let now: () -> Date

    /// - Parameters:
    ///   - monthsBefore: How many months can be browsed before the current one.
    ///   - monthsAfter: How many months can be browsed after the current one.
    init(
        calendar: Calendar = .current,
        selectedDate: Date? = nil,
        monthsBefore: Int = 120,
        monthsAfter: Int = 120,
        now: @escaping () -> Date = Date.init
    ) {
        precondition(monthsBefore >= 0 && monthsAfter >= 0, "Month range must not be negative")
        let today = calendar.startOfDay(for: now())
        let currentMonth = calendar.startOfMonth(for: today)

        self.calendar = calendar
        self.now = now
        self.today = today
        self.monthCount = monthsBefore + monthsAfter + 1
        self.firstMonth = calendar.date(byAdding: .month, value: -monthsBefore, to: currentMonth)!
        self.visibleMonthIndex = monthsBefore

        if let selectedDate {
            select(selectedDate)
        }
    }

    // MARK: - Display

    var monthTitle: String {
        month(at: visibleMonthIndex).formatted(dateStyle.month(.wide).year())
    }

    /// Weekday names, starting from the calendar's first weekday.
    var weekdays: [(short: String, full: String)] {
        let symbols = Array(zip(calendar.veryShortStandaloneWeekdaySymbols, calendar.standaloneWeekdaySymbols))
        let start = calendar.firstWeekday - 1
        return (symbols[start...] + symbols[..<start]).map { (short: $0.0, full: $0.1) }
    }

    func fullDescription(of date: Date) -> String {
        date.formatted(dateStyle.weekday(.wide).day().month(.wide).year())
    }

    func day(at slot: Int, inMonth monthIndex: Int) -> CalendarDay {
        let month = month(at: monthIndex)
        let weekday = calendar.component(.weekday, from: month)
        let leadingDays = (weekday - calendar.firstWeekday + Self.daysPerWeek) % Self.daysPerWeek
        let date = calendar.startOfDay(for: calendar.date(byAdding: .day, value: slot - leadingDays, to: month)!)
        return CalendarDay(
            date: date,
            number: calendar.component(.day, from: date),
            isInDisplayedMonth: calendar.isDate(date, equalTo: month, toGranularity: .month)
        )
    }

    func isToday(_ day: CalendarDay) -> Bool {
        day.date == today
    }

    func isSelected(_ day: CalendarDay) -> Bool {
        day.date == selectedDate
    }

    // MARK: - Intents

    var canShowPreviousMonth: Bool { visibleMonthIndex > 0 }
    var canShowNextMonth: Bool { visibleMonthIndex < monthCount - 1 }

    func showPreviousMonth() {
        showMonth(at: visibleMonthIndex - 1)
    }

    func showNextMonth() {
        showMonth(at: visibleMonthIndex + 1)
    }

    func showMonth(at index: Int) {
        guard (0..<monthCount).contains(index), index != visibleMonthIndex else { return }
        visibleMonthIndex = index
    }

    /// Selects a date and brings its month into view. Dates outside the browsable range are ignored.
    func select(_ date: Date) {
        guard let index = monthIndex(for: date) else { return }
        selectedDate = calendar.startOfDay(for: date)
        showMonth(at: index)
    }

    func selectToday() {
        refreshToday()
        select(today)
    }

    /// Call when the day may have changed, e.g. at midnight.
    func refreshToday() {
        today = calendar.startOfDay(for: now())
    }

    // MARK: - Helpers

    private func month(at index: Int) -> Date {
        calendar.date(byAdding: .month, value: index, to: firstMonth)!
    }

    private func monthIndex(for date: Date) -> Int? {
        let month = calendar.startOfMonth(for: date)
        guard let index = calendar.dateComponents([.month], from: firstMonth, to: month).month,
              (0..<monthCount).contains(index) else { return nil }
        return index
    }

    private var dateStyle: Date.FormatStyle {
        Date.FormatStyle(locale: calendar.locale ?? .current, calendar: calendar, timeZone: calendar.timeZone)
    }
}

private extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        dateInterval(of: .month, for: date)!.start
    }
}
