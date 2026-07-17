import SwiftUI

struct ScheduleFeatureBody<PagerContent: View>: View {
    let leftAxisWidth: CGFloat
    let scheduleAreaHeight: CGFloat
    let showsControls: Bool
    @ViewBuilder let pagerContent: () -> PagerContent
    let toggleMode: DisplayMode
    let onToggle: () -> Void
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            pagerContent()
                .frame(width: 378, height: scheduleAreaHeight)

            HStack(spacing: 0) {
                Color.clear.frame(width: leftAxisWidth)
                BottomToggleBar(
                    mode: toggleMode,
                    onToggle: onToggle,
                    onAdd: onAdd
                )
            }
            .frame(width: 378, height: 55)
            .padding(.top, 15)
            .opacity(showsControls ? 1 : 0)
            .allowsHitTesting(showsControls)
        }
        .frame(
            width: 378,
            height: scheduleAreaHeight + 70,
            alignment: .topLeading
        )
    }
}

struct WeekPage<BoardContent: View>: View {
    let week: Int
    let totalWeeks: Int
    let leftAxisWidth: CGFloat
    let scheduleAreaHeight: CGFloat
    let boardWidth: CGFloat
    @ViewBuilder let boardContent: () -> BoardContent

    // The pager is 378pt wide, while the boundary badge targets the 393pt screen center.
    // Lift the badge group so the circular icon, rather than icon plus caption, is centered.
    private let designCanvasWidth: CGFloat = 393
    private let boundaryIconVerticalOffset: CGFloat = -30

    private var pageWidth: CGFloat {
        leftAxisWidth + boardWidth
    }

    var body: some View {
        if week < 1 || week > totalWeeks {
            SemesterBoundaryStateView(
                message: week < 1 ? "学期未开始" : "学期已结束"
            )
            .frame(width: pageWidth, height: scheduleAreaHeight)
            .offset(
                x: (designCanvasWidth - pageWidth) / 2,
                y: boundaryIconVerticalOffset
            )
        } else {
            ScheduleBoard(
                leftAxisWidth: leftAxisWidth,
                scheduleAreaHeight: scheduleAreaHeight,
                boardWidth: boardWidth,
                boardContent: boardContent
            )
        }
    }
}

struct ScheduleBoard<BoardContent: View>: View {
    let leftAxisWidth: CGFloat
    let scheduleAreaHeight: CGFloat
    let boardWidth: CGFloat
    @ViewBuilder let boardContent: () -> BoardContent

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            TimeAxis(times: MockData.times)
                .frame(width: leftAxisWidth, height: scheduleAreaHeight)

            boardContent()
                .frame(width: boardWidth, height: scheduleAreaHeight, alignment: .topLeading)
        }
        .frame(width: leftAxisWidth + boardWidth, height: scheduleAreaHeight)
    }
}

struct EmptyScheduleGrid: View {
    let columnWidth: CGFloat
    let columnGap: CGFloat
    let boardWidth: CGFloat
    let scheduleAreaHeight: CGFloat
    let blockHeight: CGFloat

    var body: some View {
        VStack(spacing: 15) {
            ForEach(0..<3, id: \.self) { _ in
                VStack(spacing: 1) {
                    ForEach(0..<4, id: \.self) { _ in
                        HStack(spacing: columnGap) {
                            ForEach(0..<7, id: \.self) { _ in
                                EmptySlotCard()
                                    .frame(width: columnWidth, height: 47)
                            }
                        }
                    }
                }
                .frame(width: boardWidth, height: blockHeight, alignment: .topLeading)
            }
        }
        .frame(width: boardWidth, height: scheduleAreaHeight, alignment: .topLeading)
    }
}
