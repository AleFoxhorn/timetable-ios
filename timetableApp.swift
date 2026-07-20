//
//  timetableApp.swift
//  timetable
//
//  Created by 张星 on 2026/5/20.
//

import SwiftUI

@main
struct timetableApp: App {
    @State private var showsLaunchSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                AppColors.screenBackground.ignoresSafeArea()

                MainScreen()

                if showsLaunchSplash {
                    LaunchSplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.15) {
                    withAnimation(.easeOut(duration: 0.28)) {
                        showsLaunchSplash = false
                    }
                }
            }
        }
    }
}
