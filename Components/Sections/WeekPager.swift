import SwiftUI

struct WeekPager<PageContent: View>: View {
    let selectedWeek: Int
    let allowedWeeks: ClosedRange<Int>
    let pageWidth: CGFloat
    let pageHeight: CGFloat
    let onSelectedWeekChange: (Int) -> Void
    @ViewBuilder let pageContent: (Int) -> PageContent

    @State private var dragOffset: CGFloat = 0
    @State private var isSettling = false

    private let swipeThreshold: CGFloat = 40
    private let animationDuration = 0.28

    private var renderedWeeks: [Int] {
        [selectedWeek - 1, selectedWeek, selectedWeek + 1]
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(renderedWeeks, id: \.self) { week in
                pageContent(week)
                    .frame(width: pageWidth, height: pageHeight)
            }
        }
        .frame(width: pageWidth * 3, height: pageHeight, alignment: .leading)
        .offset(x: -pageWidth + dragOffset)
        .frame(width: pageWidth, height: pageHeight, alignment: .leading)
        .clipped()
        .contentShape(Rectangle())
        .gesture(pagingGesture)
        .onChange(of: selectedWeek) {
            guard !isSettling, dragOffset != 0 else { return }
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                dragOffset = 0
            }
        }
    }

    private var pagingGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard !isSettling,
                      abs(value.translation.width) > abs(value.translation.height) else { return }

                let translation = value.translation.width
                if translation > 0, selectedWeek == allowedWeeks.lowerBound {
                    dragOffset = translation * 0.16
                } else if translation < 0, selectedWeek == allowedWeeks.upperBound {
                    dragOffset = translation * 0.16
                } else {
                    dragOffset = translation
                }
            }
            .onEnded { value in
                guard !isSettling,
                      abs(value.translation.width) > abs(value.translation.height) else {
                    settleBack()
                    return
                }

                let predicted = value.predictedEndTranslation.width
                let intendsToChangePage =
                    abs(value.translation.width) > swipeThreshold ||
                    abs(predicted) > pageWidth * 0.45

                guard intendsToChangePage else {
                    settleBack()
                    return
                }

                if value.translation.width < 0, selectedWeek < allowedWeeks.upperBound {
                    settle(to: selectedWeek + 1, offset: -pageWidth)
                } else if value.translation.width > 0, selectedWeek > allowedWeeks.lowerBound {
                    settle(to: selectedWeek - 1, offset: pageWidth)
                } else {
                    settleBack()
                }
            }
    }

    private func settleBack() {
        withAnimation(.easeOut(duration: 0.22)) {
            dragOffset = 0
        }
    }

    private func settle(to targetWeek: Int, offset: CGFloat) {
        isSettling = true
        withAnimation(.easeInOut(duration: animationDuration)) {
            dragOffset = offset
        } completion: {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                onSelectedWeekChange(targetWeek)
                dragOffset = 0
                isSettling = false
            }
        }
    }
}

