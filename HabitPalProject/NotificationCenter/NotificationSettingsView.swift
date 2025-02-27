//
//  NotificationSettingsView.swift
//  HabitPalProject
//
//  Created by Zeynep Turnalı on 12.01.2025.
//

import SwiftUI

struct NotificationSettingsView: View {
    let habitName: String
    @State private var notificationsEnabled: Bool = true

    var body: some View {
        Toggle("Enable Notifications", isOn: $notificationsEnabled)
            .onChange(of: notificationsEnabled) { isEnabled in
                if isEnabled {
                    // Bildirimi yeniden planlayabilirsiniz
                    // NotificationManager.shared.scheduleNotification(...)
                } else {
                    NotificationManager.shared.cancelNotification(for: habitName)
                }
            }
            .padding()
    }
}
