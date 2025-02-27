//
//  HabitViewModel.swift
//  HabitPalProject
//
//  Created by Zeynep Turnalı on 12.01.2025.
//

import Foundation
import CoreData

class HabitViewModel: ObservableObject {
    @Published var habits: [HabitEntity] = []
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
        fetchHabits()
    }
    
    func fetchHabits() {
        let request: NSFetchRequest<HabitEntity> = HabitEntity.fetchRequest()
        do {
            habits = try context.fetch(request)
        } catch {
            print("Error fetching habits: \(error)")
        }
    }
    
    func addHabit(name: String, date: Date) {
        let newHabit = HabitEntity(context: context)
        newHabit.id = UUID() // ID ekleme
        newHabit.name = name
        newHabit.isCompleted = false
        newHabit.createdAt = date // Seçilen tarihe ekleme
    
        saveContext()
    }
    
    func toggleHabit(_ habit: HabitEntity) {
        habit.isCompleted.toggle()
        saveContext()
    }
    
    func updateHabitTime(for habit: HabitEntity, newTime: Date) {
        habit.createdAt = newTime
        if let habitName = habit.name {
            NotificationManager.shared.updateHabitNotification(for: habitName, newTime: newTime)
        }
        saveContext()
    }
    
    func deleteHabit(_ habit: HabitEntity) {
        if let habitName = habit.name {
            NotificationManager.shared.cancelNotification(for: habitName)
        }
        context.delete(habit)
        saveContext()
    }
    
    private func saveContext() {
        do {
            try context.save()
            fetchHabits()
        } catch {
            print("Error saving context: \(error)")
        }
    }
    
//    func habits(for selectedDates: Set<DateComponents>) -> [HabitEntity] {
//        let calendar = Calendar.current
//        
//        return habits.filter { habit in
//            guard let createdAt = habit.createdAt else { return false }
//            
//            // Seçili tarihler arasında olup olmadığını kontrol et
//            return selectedDates.contains { selectedDate in
//                if let selectedDateConverted = calendar.date(from: selectedDate) {
//                    return calendar.isDate(createdAt, inSameDayAs: selectedDateConverted)
//                }
//                return false
//            }
//        }
//    }
    
    func habits(for date: Date) -> [HabitEntity] {
        let calendar = Calendar.current
        
        return habits.filter { habit in
            guard let createdAt = habit.createdAt else { return false }
            
            // Verilen tarihle aynı günde olup olmadığını kontrol et
            return calendar.isDate(createdAt, inSameDayAs: date)
        }
    }
}
