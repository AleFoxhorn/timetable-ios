import SwiftUI

struct ScheduleFeatureBody<PagerContent: View>: View {
    private let privacyURL = URL(string: "https://fun-card.pages.dev/privacy/")
    private let supportURL = URL(string: "https://fun-card.pages.dev/support/")

    let contentWidth: CGFloat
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
                .frame(width: contentWidth, height: scheduleAreaHeight)

            HStack(spacing: 0) {
                Menu {
                    if let privacyURL {
                        Link("隐私政策", destination: privacyURL)
                    }
                    if let supportURL {
                        Link("用户支持", destination: supportURL)
                    }
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppColors.surfacePrimary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .accessibilityLabel("法律与支持")
                .accessibilityHint("打开隐私政策或用户支持链接")
                .frame(width: leftAxisWidth, height: 55, alignment: .leading)

                BottomToggleBar(
                    mode: toggleMode,
                    onToggle: onToggle,
                    onAdd: onAdd,
                    width: max(contentWidth - leftAxisWidth, 0)
                )
            }
            .frame(width: contentWidth, height: 55)
            .padding(.top, 15)
            .opacity(showsControls ? 1 : 0)
            .allowsHitTesting(showsControls)
        }
        .frame(
            width: contentWidth,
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
    let columnWidth: CGFloat
    let columnGap: CGFloat
    let blockHeight: CGFloat
    @ViewBuilder let boardContent: () -> BoardContent

    private var pageWidth: CGFloat {
        leftAxisWidth + boardWidth
    }

    var body: some View {
        if week < 1 || week > totalWeeks {
            ScheduleBoard(
                leftAxisWidth: leftAxisWidth,
                scheduleAreaHeight: scheduleAreaHeight,
                boardWidth: boardWidth,
                boardContent: {
                    EmptyScheduleGrid(
                        columnWidth: columnWidth,
                        columnGap: columnGap,
                        boardWidth: boardWidth,
                        scheduleAreaHeight: scheduleAreaHeight,
                        blockHeight: blockHeight
                    )
                }
            )
            .frame(width: pageWidth, height: scheduleAreaHeight)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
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
