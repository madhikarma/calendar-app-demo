//
//  CalendarView.swift
//  CalendarDemo
//

import Combine
import SwiftUI

/// Month calendar with swipeable pages and single-date selection.
///
///     @State private var calendar = CalendarViewModel()
///
///     CalendarView(viewModel: calendar)
///
/// Read `calendar.selectedDate` to react to the selection.
struct CalendarView: View {
    let viewModel: CalendarViewModel

    @ScaledMetric(relativeTo: .body) private var weekHeight: CGFloat = 48

    var body: some View {
        VStack(spacing: 12) {
            header
            weekdayRow
            CalendarGrid(viewModel: viewModel, visibleMonthIndex: viewModel.visibleMonthIndex)
                // The controller keeps the view model it was created with.
                .id(ObjectIdentifier(viewModel))
                .frame(height: weekHeight * CGFloat(CalendarPageLayout.weeksPerMonth))
                .overlay { loadingStatus }
        }
        // Runs on appear and whenever the month changes, cancelling loads for the previous month.
        .task(id: viewModel.visibleMonthIndex) {
            await viewModel.loadVisibleMonths()
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)
        ) { _ in
            viewModel.refreshToday()
        }
    }

    /// Covers the grid while the visible month has no days to show.
    @ViewBuilder
    private var loadingStatus: some View {
        if viewModel.didFailToLoadVisibleMonth {
            ContentUnavailableView {
                Label("Couldn't load this month", systemImage: "exclamationmark.triangle")
            } actions: {
                Button("Try Again") {
                    Task { await viewModel.loadVisibleMonths() }
                }
            }
        } else if viewModel.isLoadingVisibleMonth {
            ProgressView()
                // Let swipes through, so the user can move on while a month loads.
                .allowsHitTesting(false)
        }
    }

    private var header: some View {
        HStack(spacing: 4) {
            Text(viewModel.monthTitle)
                .font(.title2.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("calendar.title")

            Spacer()

            Button("Today", action: viewModel.selectToday)
                .fixedSize()

            Button("Previous month", systemImage: "chevron.backward", action: viewModel.showPreviousMonth)
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
                .disabled(!viewModel.canShowPreviousMonth)

            Button("Next month", systemImage: "chevron.forward", action: viewModel.showNextMonth)
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
                .disabled(!viewModel.canShowNextMonth)
        }
    }

    private var weekdayRow: some View {
        HStack(spacing: 0) {
            ForEach(Array(viewModel.weekdays.enumerated()), id: \.offset) { _, weekday in
                Text(weekday.short)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel(weekday.full)
            }
        }
    }
}

#Preview {
    CalendarView(viewModel: CalendarViewModel(selectedDate: .now))
        .padding()
}
