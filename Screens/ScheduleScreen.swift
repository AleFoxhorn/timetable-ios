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

    var body: some View {
        GeometryReader { geometry in
            let layout = TimetableLayoutMetrics(availableWidth: geometry.size.width)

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
                                activeSheet = .createCourse(defaultWeek: courseEditorWeek)
                            }
                        )
                    },
                    bodyContent: {
                        timetableContent(layout: layout)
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

                if let storageErrorMessage = viewModel.storageErrorMessage {
                    InputReminderOverlay(message: storageErrorMessage)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                viewModel.dismissStorageError()
                            }
                        }
                }
            }
            .transaction { transaction in
                if suppressLayoutAnimations {
                    transaction.animation = nil
                    transaction.disablesAnimations = true
                }
            }
        }
        .fullScreenCover(item: activeSheetBinding, onDismiss: handleSheetDismissed) { sheet in
            switch sheet {
            case .createCourse(let defaultWeek):
                CreateANewCourseView(
                    mode: .create,
                    currentWeek: defaultWeek,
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

    private var courseEditorWeek: Int {
        min(viewModel.totalWeeks, max(1, viewModel.selectedWeek))
    }

    @ViewBuilder
    private func timetableContent(layout: TimetableLayoutMetrics) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            WeekDateBar(
                month: viewModel.selectedWeekMonthLabel,
                days: viewModel.selectedWeekDayInfos,
                leftAxisWidth: layout.leftAxisWidth,
                boardWidth: layout.boardWidth,
                columnWidth: layout.columnWidth,
                columnGap: layout.columnGap
            )
            .frame(width: layout.pageWidth, height: 40)
            .padding(.top, 15)
            .frame(maxWidth: .infinity, alignment: .leading)

            ScheduleFeatureBody(
                contentWidth: layout.pageWidth,
                leftAxisWidth: layout.leftAxisWidth,
                scheduleAreaHeight: layout.scheduleAreaHeight,
                showsControls: !isOutsideSemesterRange,
                pagerContent: {
                    WeekPager(
                        selectedWeek: viewModel.selectedWeek,
                        allowedWeeks: 0...(viewModel.totalWeeks + 1),
                        pageWidth: layout.pageWidth,
                        pageHeight: layout.scheduleAreaHeight,
                        onSelectedWeekChange: { week in
                            viewModel.selectWeek(week)
                        },
                        pageContent: { week in
                            weekPage(for: week, layout: layout)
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

    private func weekPage(for week: Int, layout: TimetableLayoutMetrics) -> some View {
        WeekPage(
            week: week,
            totalWeeks: viewModel.totalWeeks,
            leftAxisWidth: layout.leftAxisWidth,
            scheduleAreaHeight: layout.scheduleAreaHeight,
            boardWidth: layout.boardWidth,
            columnWidth: layout.columnWidth,
            columnGap: layout.columnGap,
            blockHeight: layout.blockHeight,
            boardContent: {
                ZStack(alignment: .topLeading) {
                    EmptyScheduleGrid(
                        columnWidth: layout.columnWidth,
                        columnGap: layout.columnGap,
                        boardWidth: layout.boardWidth,
                        scheduleAreaHeight: layout.scheduleAreaHeight,
                        blockHeight: layout.blockHeight
                    )
                    courseLayer(for: week, layout: layout)
                    eventLayer(for: week, layout: layout)
                }
                .allowsHitTesting(week == viewModel.selectedWeek)
            }
        )
    }

    @ViewBuilder
    private func courseLayer(for week: Int, layout: TimetableLayoutMetrics) -> some View {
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
            .frame(width: layout.columnWidth, height: pos.height)
            .offset(
                x: CGFloat(card.instance.weekday - 1) * (layout.columnWidth + layout.columnGap),
                y: pos.y
            )
            .allowsHitTesting(mode == .courses)
        }
    }

    @ViewBuilder
    private func eventLayer(for week: Int, layout: TimetableLayoutMetrics) -> some View {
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
            .frame(width: layout.columnWidth, height: max(endY - startY, 0))
            .offset(
                x: CGFloat(event.weekday - 1) * (layout.columnWidth + layout.columnGap),
                y: startY
            )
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
