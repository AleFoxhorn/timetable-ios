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

                if showsLaunchSplash {
                    LaunchSplashView()
                        .transition(.opacity)
                } else {
                    MainScreen()
                        .transition(.opacity)
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        showsLaunchSplash = false
                    }
                }
            }
        }
    }
}
