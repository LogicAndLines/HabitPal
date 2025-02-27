//
//  HabitCard.swift
//  Habit Pal
//
//  Created by Zeynep Turnalı on 17.02.2025.
//

import SwiftUI

// Habit Card Component
struct HabitCard: View {
    let habit: HabitEntity
    let viewModel: HabitViewModel
    let toggleHabit: () -> Void
    @State private var showingUpdateHabit: HabitEntity? = nil // Update için
    
    var body: some View {
        ZStack {
            HStack {
                VStack {
                    Button(action: {
                        toggleHabit()
                    }) {
                        Image(systemName: habit.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.title)
                            .foregroundColor(.myPrimaryColor)
                    }
                    .buttonStyle(BorderlessButtonStyle())
                }
                .frame(width: 65, height: 65)
                
                Spacer()
                
                VStack(alignment: .leading) {
                    Button(action: {
                        showingUpdateHabit = habit // Güncelleme için bu habit'i ayarla
                    }) {
                        Text(habit.name ?? "Unknown")
                            .font(.headline)
                            .foregroundStyle(Color.myTextPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                Spacer()
            }
            .padding()
           // .glass(cornerRadius: 20)
        }
        .padding()
        .glass(cornerRadius: 20)
        .sheet(item: $showingUpdateHabit) { habit in
            UpdateHabitView(viewModel: viewModel, habit: habit)
                .presentationDetents([.fraction(0.4)])
        }
    }
}
