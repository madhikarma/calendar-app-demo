# Session notes: unit tests on GitHub Actions (20 December 2026)

Follows the [calendar component session](2026-12-20-calendar-session.md).

## Original prompt

> Add basics for running unit tests on Github Actions on PRs

## Follow-up prompts

> Show me the changes

> it looks like the changes were removed by another session. restore them. create a new session file

## Outcome

`.github/workflows/unit-tests.yml` runs the unit tests on every pull request. `README.md` and `CLAUDE.md` mention it.

The work is on the `ci-cd-github-actions` branch:

| Commit | Message |
| --- | --- |
| `28b8f90` | Add GitHub Actions workflow for unit tests |
| `6aadef4` | Mention CI in README |
| `b845419` | Document CI in project guidance |

## Decisions

| Decision | Why |
| --- | --- |
| `macos-26` runner, Xcode pinned to 26.2 | Matches the project, and the runner includes the iPhone 17 / iOS 26.2 simulator |
| Unit tests only | Keeps the check short; UI tests are run locally |
| Code signing turned off | Simulator tests need no certificates |
| New commits cancel the PR's older run | Only the latest code matters |
| Test results uploaded only on failure | They can be downloaded and opened in Xcode |

## Testing

The workflow's test command was run locally in a fresh clone of `a43ec29`, and all 7 unit tests passed. This also showed that no shared scheme needs to be checked in.

## Restoring the changes

The files disappeared from the working folder after the repository was switched to `main` and `main` was reset to `origin/main`, outside this session. The commits were still on `ci-cd-github-actions`, so switching back to that branch restored everything.

## Not done

- The workflow hasn't run on GitHub yet. Opening a pull request will trigger the first run.
- A failing check doesn't block merging until "Unit tests" is made a required check for `main`.
- GitHub removes old Xcode versions from its runners over time, so the pinned versions will need updating.
