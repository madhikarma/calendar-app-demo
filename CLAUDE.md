# CalendarDemo

iOS app demonstrating a month calendar component: MVVM, with a UIKit `UICollectionView` hosting SwiftUI cells.
Minimum iOS 26.2, built with Xcode 26.2. No third-party dependencies.

## Commands

```sh
# Build and run all tests (unit and UI)
xcodebuild test -scheme CalendarDemo -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'

# Unit tests only (fast)
xcodebuild test -scheme CalendarDemo -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2' -only-testing:CalendarDemoTests
```

## Architecture

Everything is in `CalendarDemo/Calendar/`:

```
View → CalendarViewModel → CalendarService → CalendarRepository → APIClient → backend
```

There is no backend yet: `CalendarDependencies` selects `LocalCalendarRepository`, which computes days on the device and makes no requests.

| File | Role |
| --- | --- |
| `Model/CalendarDay.swift` | One slot in a month's grid |
| `Model/CalendarPageLayout.swift` | Page dimensions (7 days, 6 weeks) |
| `CalendarDependencies.swift` | The one place that selects the local or remote repository |
| `Networking/APIClient.swift` | `APIClient` protocol, `Endpoint`, `APIError` and `URLSessionAPIClient` |
| `Repository/CalendarRepository.swift` | Data source protocol, returns app models |
| `Repository/LocalCalendarRepository.swift` | On-device data, used now |
| `Repository/RemoteCalendarRepository.swift` | Backend data: endpoint, JSON response and mapping. The contract is a placeholder |
| `Service/CalendarService.swift` | Checks that a page is complete before it reaches the view model |
| `ViewModel/CalendarViewModel.swift` | `@Observable` state, month loading and intents |
| `View/CalendarView.swift` | Public SwiftUI entry point: header, weekday row, grid |
| `View/CalendarGridViewController.swift` | Paged collection view, plus the `CalendarGrid` SwiftUI bridge |
| `View/CalendarDayView.swift` | SwiftUI cell content, hosted with `UIHostingConfiguration` |

## Rules to keep

- The view model must not import UIKit or SwiftUI. It owns selection and the visible month; the collection view owns neither.
- Cells read selection and "today" from the view model through Observation. Don't reload the collection view for those changes.
- Each section is a month and always has 42 items (6 weeks), so every page has the same size.
- Days load asynchronously for the visible month and its neighbours. `day(at:inMonth:)` returns `nil` until then, so views must handle missing days.
- Keep layers separate: the view model only knows `CalendarService`, and JSON types stay private to the remote repository.
- `displayedMonthIndex` in the grid controller prevents a feedback loop between user scrolling and view model updates. `scrollViewDidScroll` must ignore programmatic scrolls.
- Derive page offsets from laid-out frames, not `index * width`, or right-to-left breaks.
- Use the view model's injected `calendar` and `now` for all date work. Don't use `Date()` or `Calendar.current` in the logic. Some time zones skip midnight, so normalise with `startOfDay`.

## Project notes

- Folders are synchronized with Xcode: new files are picked up without editing `project.pbxproj`.
- Data layer types are `nonisolated` and `Sendable`.
- The app target defaults to `MainActor` isolation; the test targets don't, so view model tests are marked `@MainActor`.
- Member import visibility is on: import the defining module explicitly (e.g. `Combine` for `receive(on:)`).
- UI tests use the identifiers `calendar.title`, `calendar.grid` and `selectedDate`.
