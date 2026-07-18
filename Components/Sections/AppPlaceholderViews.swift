import SwiftUI

struct PlaceholderBadgeView: View {
    let symbolName: String
    let title: String
    let subtitle: String?
    let size: CGFloat
    var subtitleFont: Font = .system(size: 16, weight: .medium)

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                    )

                VStack(spacing: 10) {
                    Image(systemName: symbolName)
                        .font(.system(size: size * 0.26, weight: .medium))
                        .foregroundColor(.white)

                    Text(title)
                        .font(.system(size: max(14, size * 0.11), weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(width: size, height: size)

            if let subtitle {
                Text(subtitle)
                    .font(subtitleFont)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
        }
    }
}

struct LaunchSplashView: View {
    var body: some View {
        ZStack {
            AppColors.screenBackground.ignoresSafeArea()

            Image("LaunchLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 191)
                .accessibilityLabel("Fun Card")
        }
        .ignoresSafeArea()
    }
}

struct SemesterBoundaryStateView: View {
    let message: String

    var body: some View {
        VStack {
            Spacer()

            PlaceholderBadgeView(
                symbolName: "pawprint.fill",
                title: "IP Placeholder",
                subtitle: message,
                size: 188,
                subtitleFont: AppFonts.semesterHeaderTitle
            )

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
    }
}
