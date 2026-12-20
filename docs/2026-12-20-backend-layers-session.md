# Session notes: backend-ready data layers (20 December 2026)

Follows the [calendar component session](2026-12-20-calendar-session.md).

## Original prompt

> Update the architecture to prepare for a backend API powering the data to render. Use Service and repository and APIClient / Network client pattern. Use existing local model objects and data for now.

## Outcome

The calendar's days now load asynchronously through a service, repository and API client. `LocalCalendarRepository` still computes them on the device, so the app makes no network requests. `CLAUDE.md` describes the layers.

## Decisions

| Decision | Why |
| --- | --- |
| `CalendarDependencies` selects the repository | Switching to the backend is a change in one place |
| The service checks that each page is complete | Bad backend data shows an error instead of crashing the grid |
| The visible month and its neighbours load together | Swiping shows days straight away |
| JSON types are private to the remote repository | The API can change without affecting the app's models |
| Cancelled loads aren't failures | Moving quickly between months shouldn't show errors |

## Testing

All 14 unit tests pass, covering the API client, both repositories, the service, and loading, retry and cancellation. The UI tests for swiping, selection, rotation and launch also pass.

## Not done

- The endpoint and JSON format are placeholders that mirror `CalendarDay`.
- There is no authentication.
- The loading spinner and error message haven't been checked on screen.
- `CalendarDay` only holds dates, which the app can compute itself. Events or availability would need new model fields.
