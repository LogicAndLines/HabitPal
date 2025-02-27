//
//  NotificationManager.swift
//  HabitPalProject
//
//  Created by Zeynep Turnalı on 12.01.2025.
//

import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification authorization error: \(error.localizedDescription)")
            } else if granted {
                print("Notification permission granted!")
            } else {
                print("Notification permission denied.")
            }
        }
    }
    
    func scheduleNotification(habitName: String, time: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Habit Reminder"
        content.body = "Don't forget to complete your habit: \(habitName)!"
        content.sound = .default
        
        // Zaman bileşenlerini belirle
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: habitName, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            } else {
                print("Notification scheduled for \(habitName)!")
            }
        }
    }
    
    func cancelNotification(for habitName: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [habitName])
        print("Notification canceled for \(habitName).")
    }
    
    func updateHabitNotification(for habitName: String, newTime: Date) {
        // Cancel old habit
        cancelNotification(for: habitName)
        
        // Plan new habit
        scheduleNotification(habitName: habitName, time: newTime)
    }
}
