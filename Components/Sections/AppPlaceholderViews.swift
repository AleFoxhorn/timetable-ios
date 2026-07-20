import SwiftUI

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
