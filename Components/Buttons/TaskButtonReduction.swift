import SwiftUI

struct TaskButtonReduction: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(AppColors.surfaceInverse)

                Image(systemName: "minus")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppColors.surfacePrimary)
            }
            .frame(width: AppSpacing.taskActionButtonSize, height: AppSpacing.taskActionButtonSize)
            .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("删除任务")
    }
}

#Preview {
    TaskButtonReduction(onTap: {})
        .padding()
        .background(Color.white)
}
