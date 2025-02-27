//
//  UpdateHabitView.swift
//  HabitPalProject
//
//  Created by Zeynep Turnalı on 12.01.2025.
//

import SwiftUI

struct UpdateHabitView: View {
    @ObservedObject var viewModel: HabitViewModel
    let habit: HabitEntity
    @State private var newTime: Date = Date()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.myBackgroundColor.ignoresSafeArea()
            VStack {
                VStack(alignment: .center) { // 📌 Sol hizalama ve boşluk ekleme
                    Text("Update Notification Time for")
                        .font(.headline)
                        .foregroundColor(.myTextSecondary)
                    
                    Text(habit.name ?? "")
                        .font(.body)
                        .multilineTextAlignment(.center) // 📌 Sol hizalı çok satırlı
                        .lineLimit(nil) // 📌 Çok satıra izin ver
                        .fixedSize(horizontal: false, vertical: true) // 📌 Dinamik yükseklik
                }
                .frame(maxWidth: .infinity, alignment: .center) // 📌 Tam genişlikte sol hizalı
                
                DatePicker("Select Date & Time", selection: $newTime, displayedComponents: [.date, .hourAndMinute])
                    .foregroundColor(.myTextSecondary)
                    .accentColor(.mySecondaryColor)
                    .datePickerStyle(.compact)
                    .padding()
                
                Button("Update Time") {
                    viewModel.updateHabitTime(for: habit, newTime: newTime)
                    dismiss()
                }
                .foregroundColor(.myTextPrimary)
                .padding()
                .background(Color.mySecondaryColor)
                .cornerRadius(20)
                .shadow(color: .mySecondaryColor, radius: 10, y: 5)
                
                Button("Delete Habit") {
                    viewModel.deleteHabit(habit)
                    dismiss()
                }
                .foregroundColor(.mySecondaryColor)
                .padding()
            }
            .padding()
        }
    }
}
