//
//  ContentView.swift
//  HabitPalProject
//
//  Created by Zeynep Turnalı on 12.01.2025.
//

import SwiftUI
import CoreData
import ConfettiSwiftUI

struct ContentView: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.colorScheme) var colorScheme
    @StateObject private var viewModel: HabitViewModel
    @State private var selectedDate = Date()
    @State private var isCalendarExpanded = false
    @State private var confettiCounter = 0
    @AppStorage("showConfetti") private var showConfetti = true
    @State private var newHabitName = ""
    private let dateLimit = 10 // Kullanıcı sadece ±10 yıl içinde seçim yapabilir
    
    init(context: NSManagedObjectContext) {
        _viewModel = StateObject(wrappedValue: HabitViewModel(context: context))
        // Large Navigation Title
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor(Color.myTextPrimary)]
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.myBackgroundColor
                    .edgesIgnoringSafeArea(.all)
                VStack(spacing: 20) {
                    let completedTasks = viewModel.habits(for: selectedDate)
                        .filter { $0.isCompleted } // Tamamlanmış alışkanlıkları filtrele
                        .count
                    
                    let totalTasks = viewModel.habits(for: selectedDate).count
                    
                    // ✅ Progress View için kontrol
                    if totalTasks > 0 {
                        if completedTasks > 0 {
                            ProgressView(value: Double(completedTasks), total: Double(totalTasks))
                                .padding(.horizontal)
                                .tint(.myAccentColor)
                                .scaleEffect(x: 1, y: 2, anchor: .center)
                        } else {
                            Text("No completed tasks yet. Keep going!")
                                .font(.headline)
                                .foregroundColor(.myTextSecondary)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                        }
                    } else {
                        VStack(spacing: 16) {
                            Text("You should add tasks to see the progress.")
                                .font(.headline)
                                .foregroundColor(.myTextSecondary)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                        }
                    }

                    // Takvim Başlığı
                    HStack {
                        Text("Selected Date: \(formattedSelectedDate)")
                            .font(.headline)
                            .foregroundColor(.myTextPrimary)
                        Spacer()
                        Button(action: {
                            withAnimation {
                                isCalendarExpanded.toggle()
                            }
                        }) {
                            Image(systemName: isCalendarExpanded ? "chevron.up.circle.fill" : "chevron.down.circle.fill")
                                .font(.title2)
                                .foregroundColor(.myBorderColor)
                        }
                    }
                    .padding(.horizontal)

                    GeometryReader { geometry in
                        VStack {
                            CalendarView(selectedDate: $selectedDate, isExpanded: isCalendarExpanded, dateLimit: dateLimit)
                                .frame(height: isCalendarExpanded ? 400 : 160)
                                .cornerRadius(20)
                                .glass(cornerRadius: 20)
                                .padding()
                                .shadow(color: colorScheme == .dark ? .mySecondaryColor :
                                        .clear, radius: 15, y: 5)
                            
                            Spacer()

                            let habitsForSelectedDates = viewModel.habits(for: selectedDate)

                            if habitsForSelectedDates.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "tray.fill")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 64, height: 64)
                                        .foregroundColor(.myCardColor)
                                    
                                    Text("No habits found for today")
                                        .font(.headline)
                                        .foregroundColor(.myTextSecondary)
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            } else {
                                List {
                                    Section(header: Text("Today's Habits")
                                        .font(.headline)
                                        .foregroundColor(.myTextPrimary)) {
                                            ForEach(habitsForSelectedDates) { habit in
                                                HabitCard(habit: habit, viewModel: viewModel) {
                                                    viewModel.toggleHabit(habit)
                                                    if showConfetti && habit.isCompleted {
                                                        confettiCounter += 1
                                                    }
                                                }
                                            }
                                        }
                                        .listRowBackground(Color.myCardColor.opacity(0.2))
                                }
                                .listStyle(.plain)
                                .scrollContentBackground(.hidden)
                                .confettiCannon(counter: $confettiCounter, num: 50, colors: [.myPrimaryColor, .mySecondaryColor, .myBackgroundColor])
                            }
                        }
                    }
                }
                .navigationTitle("Habit Owl")
                .toolbar {
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        Toggle(isOn: $showConfetti){}
                            .toggleStyle(SymbolToggleStyle(systemImage: "lasso.sparkles", activeColor: .myPrimaryColor))
                    }
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        NavigationLink(destination: AddHabitView(viewModel: viewModel, selectedStartDate: $selectedDate)) {
                            Image(systemName: "plus")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .padding()
                                .background(Color.myPrimaryColor)
                                .foregroundColor(Color.myTextPrimary)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .padding()
                    }
                }
            }
        }
        .accentColor(.myPrimaryColor)
    }
    
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }
    
    var formattedSelectedDate: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        return dateFormatter.string(from: selectedDate)
    }
}
