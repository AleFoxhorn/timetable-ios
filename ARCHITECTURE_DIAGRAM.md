# Timetable Architecture Diagram

```mermaid
flowchart TD
    A["timetableApp<br/>应用入口"] --> B["MainScreen<br/>主入口与根流程切换"]

    B --> C{"根状态判断"}
    C -->|未配置学期| D["学期配置流程"]
    C -->|已配置学期但无课程| E["BlankScheduleView<br/>空白课表状态"]
    C -->|已有课程| F["ScheduleScreen<br/>正式课表状态"]

    D --> D1["SelectFirstWeekView"]
    D --> D2["SemesterPreviewView"]
    D --> D3["TimetableViewModel"]
    D3 --> D4["TimetableConfig"]

    E --> E1["顶部区域<br/>TopHeader + WeekDateBar"]
    E --> E2["空白课表区域"]
    E2 --> E3["WeekPager<br/>周分页容器"]
    E2 --> E4["BottomToggleBar"]
    E3 --> E5["WeekPage(上一周)"]
    E3 --> E6["WeekPage(当前周)"]
    E3 --> E7["WeekPage(下一周)"]
    E5 --> E8["ScheduleBoard"]
    E6 --> E9["ScheduleBoard"]
    E7 --> E10["ScheduleBoard"]
    E8 --> E11["TimeAxis"]
    E8 --> E12["EmptySlotGrid"]
    E9 --> E13["TimeAxis"]
    E9 --> E14["EmptySlotGrid"]
    E10 --> E15["TimeAxis"]
    E10 --> E16["EmptySlotGrid"]

    F --> G["顶部区域<br/>TopHeader + WeekDateBar"]
    F --> H["正式课表区域"]
    F --> I["课表内弹层与编辑流<br/>Popover / Sheet / TaskListOverlay / DeleteWarning"]

    H --> J["WeekPager<br/>周分页容器"]
    H --> K["BottomToggleBar<br/>课程/事项切换"]

    J --> L["WeekPage(上一周)"]
    J --> M["WeekPage(当前周)"]
    J --> N["WeekPage(下一周)"]

    L --> O["ScheduleBoard"]
    M --> P["ScheduleBoard"]
    N --> Q["ScheduleBoard"]

    O --> R["TimeAxis"]
    O --> S["EmptySlotGrid"]
    O --> T["CourseLayer"]
    O --> U["EventLayer"]

    P --> V["TimeAxis"]
    P --> W["EmptySlotGrid"]
    P --> X["CourseLayer"]
    P --> Y["EventLayer"]

    Q --> Z["TimeAxis"]
    Q --> AA["EmptySlotGrid"]
    Q --> AB["CourseLayer"]
    Q --> AC["EventLayer"]

    T --> AD["CourseCard"]
    U --> AE["EventCard"]
    X --> AF["CourseCard"]
    Y --> AG["EventCard"]
    AB --> AH["CourseCard"]
    AC --> AI["EventCard"]

    F --> AJ["ScheduleViewModel"]
    E --> AJ
    AJ --> AK["Course"]
    AJ --> AL["CourseCardInstance"]
    AJ --> AM["CourseTask"]
    AJ --> AN["ScheduleEvent"]
```

