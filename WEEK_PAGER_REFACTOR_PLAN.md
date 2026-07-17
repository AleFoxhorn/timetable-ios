# Week Pager Refactor Plan

## Goal

Replace selected-week view replacement transitions with a three-page pager. The previous, current and next week pages must exist before the swipe begins, and the complete board must move as one unit.

## Changes

1. Add a reusable `WeekPager` that renders three adjacent week pages.
2. Add `WeekPage` and `ScheduleBoard` containers so one page owns its complete visual board.
3. Move empty-grid rendering out of `ScheduleScreen` and `BlankScheduleView`.
4. Add week-parameter data queries to `ScheduleViewModel`.
5. Keep `WeekDateBar` outside temporary drag state and commit `selectedWeek` after settling.
6. Reuse the pager and board structure in both populated and blank timetable states.
7. Keep card flip animation inside `CourseCard`; keep paging animation inside `WeekPager`.

## Verification

- Slow dragging reveals an already-rendered adjacent board.
- Course cards, event cards, empty cells and time axis move together.
- Cancelling a short drag returns the current page without changing the week label.
- Completing a swipe updates the header and `WeekDateBar` only after settling.
- Previous and next paging stop at the existing semester boundary states.
- Course/event interactions still target the official selected week after paging.

