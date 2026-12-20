//
//  CalendarDayView.swift
//  CalendarDemo
//

import SwiftUI

/// SwiftUI content of a collection view cell. Empty until the cell's month has loaded.
struct CalendarSlotView: View {
    let slot: Int
    let monthIndex: Int
    let viewModel: CalendarViewModel

    var body: some View {
        if let day = viewModel.day(at: slot, inMonth: monthIndex) {
            CalendarDayView(day: day, viewModel: viewModel)
        } else {
            Color.clear.accessibilityHidden(true)
        }
    }
}

/// A day in the grid.
///
/// Reads selection and "today" from the observable view model, so visible cells
/// update themselves without the collection view being reloaded.
struct CalendarDayView: View {
    let day: CalendarDay
    let viewModel: CalendarViewModel

    var body: some View {
        let isSelected = viewModel.isSelected(day)
        let isToday = viewModel.isToday(day)

        Text(day.number, format: .number.grouping(.never))
            .font(.body.weight(isSelected || isToday ? .semibold : .regular))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(foregroundStyle(isSelected: isSelected, isToday: isToday))
            .padding(4)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                if isSelected {
                    Circle().fill(.tint)
                } else if isToday {
                    Circle().strokeBorder(.tint, lineWidth: 1.5)
                }
            }
            .opacity(day.isInDisplayedMonth ? 1 : 0.35)
            .padding(2)
            .contentShape(.rect)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(viewModel.fullDescription(of: day.date))
            .accessibilityValue(isToday ? Text("Today") : Text(verbatim: ""))
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private func foregroundStyle(isSelected: Bool, isToday: Bool) -> AnyShapeStyle {
        if isSelected { return AnyShapeStyle(.white) }
        if isToday { return AnyShapeStyle(.tint) }
        return AnyShapeStyle(.primary)
    }
}
