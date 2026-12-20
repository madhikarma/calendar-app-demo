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

```
View → CalendarViewModel → CalendarService → CalendarRepository → APIClient → backend
```

| Layer | Type | Role |
| --- | --- | --- |
| Model | `CalendarDay` | One slot in a month's grid |
| Networking | `APIClient` | Sends requests and decodes JSON |
| Repository | `CalendarRepository` | Provides days from a local or remote source |
| Service | `CalendarService` | Checks that each month's data is complete |
| View model | `CalendarViewModel` | Selected date, visible month and loading state |
| View | `CalendarView` | Header, weekday row and grid |
| View | `CalendarGridViewController` | Collection view with one page per month |
| View | `CalendarDayView` | SwiftUI cell content |

### Connecting a backend

The app currently uses `LocalCalendarRepository`, which computes days on the device. To load them from an API, return this repository in `CalendarDependencies`:

```swift
RemoteCalendarRepository(client: URLSessionAPIClient(baseURL: baseURL), calendar: calendar)
```

The endpoint and JSON format in `RemoteCalendarRepository` are placeholders, so update them to match your API.

## Tests

```sh
xcodebuild test -scheme CalendarDemo -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'
```

## License

Available under the MIT License. See [LICENSE](LICENSE).
