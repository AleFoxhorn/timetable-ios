# Timetable State Ownership

| State | Owner | Readers | Update timing |
| --- | --- | --- | --- |
| Root flow and semester setup route | `MainScreen` | Root navigation | When setup flow changes |
| Active semester configuration | `TimetableViewModel` | `MainScreen`, `ScheduleViewModel` | When semester setup is confirmed |
| Official selected week | `ScheduleViewModel.selectedWeek` | Header, `WeekDateBar`, editors, pager | After the pager finishes settling |
| Drag translation and settling offset | `WeekPager` | `WeekPager` only | During a drag or settling animation |
| Previous/current/next rendered weeks | `WeekPager` | Its three `WeekPage` children | Derived from the official selected week |
| Course/event display mode | `ScheduleScreen` or `BlankScheduleView` | `ScheduleBoard`, `BottomToggleBar` | When the bottom toggle is tapped |
| Course card flip and task editor state | `ScheduleViewModel` | `CourseCard`, `TaskListOverlay` | From card interactions |
| Details, delete warning and editor presentation | `ScheduleScreen` | Timetable feature overlays | From timetable interactions |
| Card flip motion | `CourseCard` | `CourseCard` only | When `isFlipped` changes |
| Week paging motion | `WeekPager` | The complete week page | During horizontal paging |

## Boundaries

- `MainScreen` coordinates app-level flow. It does not own week paging animation.
- `ScheduleScreen` coordinates timetable feature interactions and presentation.
- `WeekPager` owns only temporary gesture and paging animation state.
- `WeekPage` receives an explicit week number and never reads the globally selected week.
- `ScheduleBoard` renders one complete week board, including the time axis, empty grid, course layer and event layer.
- `WeekDateBar` reads the official selected week, so it updates only after paging completes.

