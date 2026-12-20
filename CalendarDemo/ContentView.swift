//
//  ContentView.swift
//  CalendarDemo
//
//  Created by Shagun Madhikarmi on 20/12/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var calendar = CalendarViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                CalendarView(viewModel: calendar)

                Group {
                    if let date = calendar.selectedDate {
                        Text(calendar.fullDescription(of: date))
                    } else {
                        Text("No date selected")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.headline)
                .accessibilityIdentifier("selectedDate")
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
