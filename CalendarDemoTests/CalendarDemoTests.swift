//
//  CalendarDemoTests.swift
//  CalendarDemoTests
//
//  Created by Shagun Madhikarmi on 20/12/2026.
//

import Foundation
import Testing
@testable import CalendarDemo

@MainActor
struct CalendarViewModelTests {

    private func makeCalendar(firstWeekday: Int = 2, timeZone: String = "Europe/London") -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_GB")
        calendar.timeZone = TimeZone(identifier: timeZone)!
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12, in calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    private func makeViewModel(_ calendar: Calendar, range: Int = 12) -> CalendarViewModel {
        let now = date(2026, 12, 20, in: calendar)
        return CalendarViewModel(calendar: calendar, monthsBefore: range, monthsAfter: range, now: { now })
    }

    @Test func startsOnCurrentMonthWithNoSelection() {
        let viewModel = makeViewModel(makeCalendar())
        #expect(viewModel.monthTitle == "December 2026")
        #expect(viewModel.selectedDate == nil)
    }

    // 1 December 2026 is a Tuesday.
    @Test(arguments: [(1, 2, "Sunday"), (2, 1, "Monday"), (7, 3, "Saturday")])
    func gridRespectsFirstWeekday(firstWeekday: Int, leadingDays: Int, firstName: String) {
        let viewModel = makeViewModel(makeCalendar(firstWeekday: firstWeekday))
        let days = (0..<CalendarViewModel.daysPerPage).map {
            viewModel.day(at: $0, inMonth: viewModel.visibleMonthIndex)
        }
        #expect(viewModel.weekdays.first?.full == firstName)
        #expect(days.prefix { !$0.isInDisplayedMonth }.count == leadingDays)
        #expect(days.filter(\.isInDisplayedMonth).map(\.number) == Array(1...31))
    }

    // Santiago skips midnight when its clocks go forward in September.
    @Test(arguments: ["Europe/London", "America/Santiago"])
    func everyPageHasDistinctConsecutiveDays(timeZone: String) {
        let calendar = makeCalendar(timeZone: timeZone)
        let viewModel = makeViewModel(calendar)
        for month in 0..<viewModel.monthCount {
            let days = (0..<CalendarViewModel.daysPerPage).map { viewModel.day(at: $0, inMonth: month).date }
            for (day, next) in zip(days, days.dropFirst()) {
                #expect(calendar.dateComponents([.day], from: day, to: next.addingTimeInterval(7200)).day == 1)
            }
        }
    }

    @Test func selectingAdjacentMonthDayNavigatesToIt() {
        let calendar = makeCalendar()
        let viewModel = makeViewModel(calendar)
        viewModel.select(date(2027, 1, 2, in: calendar))
        #expect(viewModel.monthTitle == "January 2027")
        #expect(viewModel.selectedDate == calendar.startOfDay(for: date(2027, 1, 2, in: calendar)))
    }

    @Test func ignoresDatesOutsideRange() {
        let calendar = makeCalendar()
        let viewModel = makeViewModel(calendar, range: 1)
        viewModel.select(date(2026, 10, 31, in: calendar))
        viewModel.select(date(2027, 2, 1, in: calendar))
        #expect(viewModel.selectedDate == nil)
        #expect(viewModel.monthTitle == "December 2026")
    }

    @Test func navigationStopsAtRangeEnds() {
        let viewModel = makeViewModel(makeCalendar(), range: 1)
        viewModel.showNextMonth()
        viewModel.showNextMonth()
        #expect(viewModel.monthTitle == "January 2027")
        #expect(!viewModel.canShowNextMonth)
        for _ in 0..<5 { viewModel.showPreviousMonth() }
        #expect(viewModel.monthTitle == "November 2026")
        #expect(!viewModel.canShowPreviousMonth)
    }

    @Test func refreshingTodayFollowsTheClock() {
        let calendar = makeCalendar()
        var now = date(2026, 12, 31, hour: 23, in: calendar)
        let viewModel = CalendarViewModel(calendar: calendar, now: { now })
        now = date(2027, 1, 1, hour: 0, in: calendar)
        viewModel.selectToday()
        #expect(viewModel.today == now)
        #expect(viewModel.monthTitle == "January 2027")
    }
}
