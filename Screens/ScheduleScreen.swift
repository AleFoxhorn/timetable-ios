import SwiftUI
import Observation

struct ScheduleScreen: View {
    private enum ActiveDeleteWarning: Identifiable {
        case singleEvent(ScheduleEvent)
        case pluralEvents(ScheduleEvent)
        case course(Course)

        var id: String {
            switch self {
            case .singleEvent(let event):
                return "single-event-\(event.id.uuidString)"
            case .pluralEvents(let event):
                return "plural-events-\(event.id.uuidString)"
            case .course(let course):
                return "course-\(course.id.uuidString)"
            }
        }
    }

    @Bindable var viewModel: ScheduleViewModel
    @Bindable var timetableViewModel: TimetableViewModel

    @State private var mode: DisplayMode = .courses
    @State private var activeSheet: ActiveSheet?
    @State private var detailsCourse: Course?
    @State private var detailsEvent: ScheduleEvent?
    @State private var activeDeleteWarning: ActiveDeleteWarning?
    @State private var suppressLayoutAnimations = false

    let onCreateSchedule: () -> Void

    private let colW: CGFloat = 45
    private let colGap: CGFloat = 1
    private let leftAxisW: CGFloat = 57
    private let gridW: CGFloat = 321
    private let scheduleAreaH: CGFloat = 603
    private let blockH: CGFloat = 191

    var body: some View {
        ZStack {
            MainViewShell(
                header: {
                    TopHeader(
                        variant: .weeknumber,
                        title: viewModel.selectedWeekTitle,
                        onLeftAction: {
                            viewModel.clearFlippedCourseCard()
                            onCreateSchedule()
                        },
                        onRightAction: {
                            viewModel.clearFlippedCourseCard()
                            activeSheet = .createCourse(defaultWeek: viewModel.selectedWeek)
                        }
                    )
                    .opacity(isOutsideSemesterRange ? 0 : 1)
                    .allowsHitTesting(!isOutsideSemesterRange)
                },
                bodyContent: {
                    timetableContent
                }
            )

            if let course = detailsCourse {
                overlayBackground {
                    detailsCourse = nil
                }

                CourseDetailsPopover(
                    course: course,
                    onEdit: {
                        detailsCourse = nil
                        activeSheet = .editCourse(course)
                    },
                    onReset: {
                        detailsCourse = nil
                        viewModel.clearFlippedCourseCard()
                        activeDeleteWarning = .course(course)
                    },
                    onDismiss: {
                        detailsCourse = nil
                    }
                )
            }

            if let event = detailsEvent {
                overlayBackground {
                    detailsEvent = nil
                }

                EventDetailsPopover(
                    event: event,
                    onEdit: {
                        detailsEvent = nil
                        activeSheet = .editEvent(event)
                    },
                    onReset: {
                        detailsEvent = nil
                        activeDeleteWarning = deleteWarning(for: event)
                    },
                    onDismiss: {
                        detailsEvent = nil
                    }
                )
            }

            if let activeDeleteWarning {
                deleteWarningOverlay(for: activeDeleteWarning)
            }

            TaskListOverlay(viewModel: viewModel)
        }
        .transaction { transaction in
            if suppressLayoutAnimations {
                transaction.animation = nil
                transaction.disablesAnimations = true
            }
        }
        .fullScreenCover(item: activeSheetBinding, onDismiss: handleSheetDismissed) { sheet in
            switch sheet {
            case .createCourse:
                CreateANewCourseView(
                    mode: .create,
                    currentWeek: viewModel.selectedWeek,
                    onSave: { course in
                        viewModel.addCourse(course)
                    },
                    onValidate: { course in
                        viewModel.validationMessage(for: course)
                    }
                )

            case .editCourse(let course):
                CreateANewCourseView(
                    mode: .edit,
                    currentWeek: viewModel.selectedWeek,
                    initialCourse: course,
                    onSave: { updatedCourse in
                        viewModel.updateCourse(updatedCourse)
                    },
                    onValidate: { updatedCourse in
                        viewModel.validationMessage(for: updatedCourse, excluding: course.id)
                    }
                )

            case .createEvent:
                CreateANewEventView(
                    currentWeek: viewModel.selectedWeek,
                    currentDate: viewModel.defaultEventDate,
                    onSave: { event in
                        viewModel.addEvent(event)
                    },
                    onValidate: { event in
                        viewModel.validationMessage(for: event)
                    }
                )

            case .editEvent(let event):
                EditEventView(
                    event: event,
                    currentWeek: viewModel.selectedWeek,
                    currentDate: event.date,
                    onSave: { updatedEvent in
                        viewModel.updateEvent(updatedEvent)
                    },
                    onValidate: { updatedEvent in
                        viewModel.validationMessage(for: updatedEvent, excluding: event.id)
                    }
                )
            }
        }
    }

    private func handleSheetDismissed() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            suppressLayoutAnimations = false
        }
    }

    private var isOutsideSemesterRange: Bool {
        viewModel.selectedWeek < 1 || viewModel.selectedWeek > viewModel.totalWeeks
    }

    @ViewBuilder
    private var timetableContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            WeekDateBar(month: viewModel.selectedWeekMonthLabel, days: viewModel.selectedWeekDayInfos)
                .frame(width: 378, height: 40)
                .padding(.top, 15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(isOutsideSemesterRange ? 0 : 1)

            ScheduleFeatureBody(
                leftAxisWidth: leftAxisW,
                scheduleAreaHeight: scheduleAreaH,
                showsControls: !isOutsideSemesterRange,
                pagerContent: {
                    WeekPager(
                        selectedWeek: viewModel.selectedWeek,
                        allowedWeeks: 0...(viewModel.totalWeeks + 1),
                        pageWidth: 378,
                        pageHeight: scheduleAreaH,
                        onSelectedWeekChange: { week in
                            viewModel.selectWeek(week)
                        },
                        pageContent: { week in
                            weekPage(for: week)
                        }
                    )
                },
                toggleMode: mode,
                onToggle: {
                    viewModel.clearFlippedCourseCard()
                    mode = (mode == .courses) ? .events : .courses
                },
                onAdd: {
                    viewModel.clearFlippedCourseCard()
                    activeSheet = .createEvent
                }
            )
            .padding(.top, 15)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var activeSheetBinding: Binding<ActiveSheet?> {
        Binding(
            get: { activeSheet },
            set: { newValue in
                if newValue == nil {
                    suppressLayoutAnimations = true
                }
                activeSheet = newValue
            }
        )
    }

    private func overlayBackground(onTap: @escaping () -> Void) -> some View {
        Color.black.opacity(0.35)
            .ignoresSafeArea()
            .onTapGesture(perform: onTap)
    }

    private func deleteWarning(for event: ScheduleEvent) -> ActiveDeleteWarning {
        event.repeatRule == .none ? .singleEvent(event) : .pluralEvents(event)
    }

    @ViewBuilder
    private func deleteWarningOverlay(for warning: ActiveDeleteWarning) -> some View {
        WarningPopoverOverlay(
            onDismiss: { activeDeleteWarning = nil }
        ) {
            switch warning {
            case .singleEvent(let event):
                DeleteWarningForSingleEventPopover(
                    onCancel: { activeDeleteWarning = nil },
                    onConfirmDelete: {
                        viewModel.deleteEvent(event)
                        activeDeleteWarning = nil
                    }
                )
            case .pluralEvents(let event):
                DeleteWarningForPluralEventsPopover(
                    onDeleteThisWeek: {
                        viewModel.deleteEventFromSelectedWeek(
                            id: event.id,
                            week: viewModel.selectedWeek
                        )
                        activeDeleteWarning = nil
                    },
                    onDeleteAll: {
                        viewModel.deleteEvent(event)
                        activeDeleteWarning = nil
                    }
                )
            case .course(let course):
                DeleteWarningForCoursePopover(
                    onDeleteThisWeek: {
                        viewModel.deleteCourseFromSelectedWeek(
                            courseID: course.id,
                            week: viewModel.selectedWeek
                        )
                        activeDeleteWarning = nil
                    },
                    onDeleteAll: {
                        viewModel.deleteCourse(course)
                        activeDeleteWarning = nil
                    }
                )
            }
        }
    }

    private func weekPage(for week: Int) -> some View {
        WeekPage(
            week: week,
            totalWeeks: viewModel.totalWeeks,
            leftAxisWidth: leftAxisW,
            scheduleAreaHeight: scheduleAreaH,
            boardWidth: gridW,
            boardContent: {
                ZStack(alignment: .topLeading) {
                    EmptyScheduleGrid(
                        columnWidth: colW,
                        columnGap: colGap,
                        boardWidth: gridW,
                        scheduleAreaHeight: scheduleAreaH,
                        blockHeight: blockH
                    )
                    courseLayer(for: week)
                    eventLayer(for: week)
                }
                .allowsHitTesting(week == viewModel.selectedWeek)
            }
        )
    }

    @ViewBuilder
    private func courseLayer(for week: Int) -> some View {
        ForEach(viewModel.courseCards(for: week)) { card in
            let pos = TimeMapper.slotToYAndHeight(
                startSlot: card.instance.startSlot,
                endSlot: card.instance.endSlot,
                config: MockData.defaultTimetableConfig
            )
            CourseCard(
                course: card.course,
                taskTexts: card.tasks.map(\.text),
                hasTasks: !card.tasks.isEmpty,
                isFlipped: viewModel.flippedCourseCardInstanceID == card.instance.id,
                onFlip: {
                    viewModel.flipCourseCard(card.instance.id)
                },
                onLongPress: {
                    viewModel.clearFlippedCourseCard()
                    detailsCourse = card.course
                },
                onLongPressBackFace: {
                    viewModel.openTaskPopover(for: card.instance.id)
                }
            )
            .frame(width: colW, height: pos.height)
            .offset(x: CGFloat(card.instance.weekday - 1) * (colW + colGap), y: pos.y)
            .allowsHitTesting(mode == .courses)
        }
    }

    @ViewBuilder
    private func eventLayer(for week: Int) -> some View {
        ForEach(viewModel.events(for: week)) { event in
            let startY = TimeMapper.timeToY(event.startTime, config: MockData.defaultTimetableConfig)
            let endY = TimeMapper.timeToY(event.endTime, config: MockData.defaultTimetableConfig)
            EventCard(
                startTime: event.startTime,
                endTime: event.endTime,
                content: event.title,
                mode: mode,
                onLongPress: {
                    viewModel.clearFlippedCourseCard()
                    detailsCourse = nil
                    detailsEvent = event
                }
            )
            .frame(width: colW, height: max(endY - startY, 0))
            .offset(x: CGFloat(event.weekday - 1) * (colW + colGap), y: startY)
        }
    }
}

private enum ActiveSheet: Identifiable {
    case createCourse(defaultWeek: Int)
    case editCourse(Course)
    case createEvent
    case editEvent(ScheduleEvent)

    var id: String {
        switch self {
        case .createCourse(let week):
            return "course-create-\(week)"
        case .editCourse(let course):
            return "course-edit-\(course.id.uuidString)"
        case .createEvent:
            return "event-create"
        case .editEvent(let event):
            return "event-edit-\(event.id.uuidString)"
        }
    }
}

#Preview {
    ScheduleScreen(
        viewModel: ScheduleViewModel(),
        timetableViewModel: TimetableViewModel(),
        onCreateSchedule: {}
    )
}
