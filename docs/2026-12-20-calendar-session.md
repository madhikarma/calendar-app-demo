# Session notes: calendar component (20 December 2026)

## Original prompt

> Make a Calendar component. Use MVVM architecture. Use UIKit collection view with SwiftUI cells

## Outcome

A swipeable month calendar with single-date selection, shown in `ContentView`. All tests pass. See `CLAUDE.md` for the architecture and `calendar-report.html` for a visual version of these notes.

## What was built

- `CalendarDay`: model for one grid slot.
- `CalendarViewModel`: selected date, visible month, date logic and navigation.
- `CalendarGridViewController`: `UICollectionView` with a compositional layout, one page per month.
- `CalendarDayView`: SwiftUI cell hosted with `UIHostingConfiguration`.
- `CalendarView`: header, weekday row and grid.

`ContentView` was changed from the template to show the calendar and the selected date. The placeholder unit and UI tests were replaced.

## Decisions

| Decision | Why |
| --- | --- |
| Month and selection live in the view model | One source of truth, testable without UI |
| Cells observe the view model | Selecting a date needs no collection view reload |
| Always six weeks per month | Page height never changes |
| Plain data source, days computed on demand | The content is fixed, so a 20-year range has no up-front cost |
| Default range of 10 years either side | Adjustable with `monthsBefore` and `monthsAfter` |

## Testing

| Check | Result |
| --- | --- |
| 7 unit tests: grid, first weekday, clock changes, range limits, selection, day rollover | Pass |
| UI test: swipe, month buttons, Today, selection (iPhone 17 Pro, iPad Pro 11-inch) | Pass |
| UI test: rotation keeps the visible month (iPhone 17) | Pass |
| Template launch tests, portrait and landscape | Pass |
| Template launch performance, debug build on simulator | Pass, about 1.4 s |
| Right-to-left layout, iPad dark mode | Looked right in screenshots |

One build error came up along the way: `CalendarView.swift` was missing `import Combine`. It was fixed.

## Not done

- Untested: swiping in right-to-left, very large text sizes, VoiceOver.
- "Today", "No date selected" and the button accessibility labels are English only.
- No events, multiple selection or date ranges; these weren't requested.
