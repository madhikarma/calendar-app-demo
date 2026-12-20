# CalendarDemo

A month calendar component for iOS, built with MVVM: a UIKit `UICollectionView` hosting SwiftUI cells.

<img src="docs/images/calendar-iphone.png" alt="Calendar on iPhone showing December 2026 with the 17th selected" width="280">

## Features

- Swipe between months, or use the previous, next and Today buttons
- Single-date selection, with today highlighted
- First weekday, month names and weekday names follow the device's calendar settings
- iPhone and iPad, portrait and landscape, dark mode and right-to-left layouts
- No third-party dependencies

## Requirements

- iOS 26.2 or later
- Xcode 26.2 or later

## Getting started

```sh
git clone https://github.com/madhikarma/calendar-app-demo.git
cd calendar-app-demo
open CalendarDemo.xcodeproj
```

Choose an iOS 26.2 simulator and press ⌘R.

## Usage

Copy the `CalendarDemo/Calendar` folder into your project, then:

```swift
import SwiftUI

struct BookingView: View {
    @State private var calendar = CalendarViewModel()

    var body: some View {
        CalendarView(viewModel: calendar)

        if let date = calendar.selectedDate {
            Text(calendar.fullDescription(of: date))
        }
    }
}
```

The code expects the target's default actor isolation to be `MainActor`, as it is in this project.

By default you can browse 10 years either side of the current month. To change that or preselect a date:

```swift
CalendarViewModel(selectedDate: .now, monthsBefore: 0, monthsAfter: 12)
```

## Architecture

| Layer | Type | Role |
| --- | --- | --- |
| Model | `CalendarDay` | One slot in a month's grid |
| View model | `CalendarViewModel` | Selected date, visible month and date logic |
| View | `CalendarView` | Header, weekday row and grid |
| View | `CalendarGridViewController` | Collection view with one page per month |
| View | `CalendarDayView` | SwiftUI cell content |

## Tests

```sh
xcodebuild test -scheme CalendarDemo -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'
```

Unit tests also run on every pull request with [GitHub Actions](.github/workflows/unit-tests.yml).

## License

Available under the MIT License. See [LICENSE](LICENSE).
