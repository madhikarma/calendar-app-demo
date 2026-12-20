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

| File | Role |
| --- | --- |
| `Model/CalendarDay.swift` | One slot in a month's grid |
| `ViewModel/CalendarViewModel.swift` | `@Observable` state, date logic and intents |
| `View/CalendarView.swift` | Public SwiftUI entry point: header, weekday row, grid |
| `View/CalendarGridViewController.swift` | Paged collection view, plus the `CalendarGrid` SwiftUI bridge |
| `View/CalendarDayView.swift` | SwiftUI cell content, hosted with `UIHostingConfiguration` |

## Rules to keep

- The view model must not import UIKit or SwiftUI. It owns selection and the visible month; the collection view owns neither.
- Cells read selection and "today" from the view model through Observation. Don't reload the collection view for those changes.
- Each section is a month and always has 42 items (6 weeks), so every page has the same size. Days are computed on demand.
- `displayedMonthIndex` in the grid controller prevents a feedback loop between user scrolling and view model updates. `scrollViewDidScroll` must ignore programmatic scrolls.
- Derive page offsets from laid-out frames, not `index * width`, or right-to-left breaks.
- Use the view model's injected `calendar` and `now` for all date work. Don't use `Date()` or `Calendar.current` in the logic. Some time zones skip midnight, so normalise with `startOfDay`.

## Project notes

- Folders are synchronized with Xcode: new files are picked up without editing `project.pbxproj`.
- The app target defaults to `MainActor` isolation; the test targets don't, so view model tests are marked `@MainActor`.
- Member import visibility is on: import the defining module explicitly (e.g. `Combine` for `receive(on:)`).
- UI tests use the identifiers `calendar.title`, `calendar.grid` and `selectedDate`.
- CI (`.github/workflows/unit-tests.yml`) runs only the unit tests, on every pull request. Run UI tests locally.
- The workflow pins Xcode 26.2 and the iPhone 17 / iOS 26.2 simulator. When changing versions, update it together with the commands above and `README.md`.
