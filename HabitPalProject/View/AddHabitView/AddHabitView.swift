//
//  AddHabitView.swift
//  Habit Pal
//
//  Created by Zeynep Turnalı on 25.01.2025.
//

import SwiftUI

struct AddHabitView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var viewModel: HabitViewModel
    // @Binding var selectedDates: Set<DateComponents> // Kullanıcının seçtiği birden fazla tarih
    @State private var habitName = ""
    @State private var showError = false
    @Binding var selectedStartDate: Date
    @State private var endDate = Date()
    @State private var selectedDates: Set<DateComponents> = []
    @State private var notificationTime = Date() // Bildirim saati seçimi
    @Environment(\.dismiss) var dismiss
    @State private var dateError = false // Hata durumunu kontrol etmek için bir değişken
    
    // Range'i dinamik olarak belirleyelim, startDate < endDate kontrolü yapalım
    var bounds: Range<Date> {
        // Eğer startDate > endDate ise, startDate ve endDate'i değiştiriyoruz
        if selectedStartDate > endDate {
            return endDate..<selectedStartDate // Range'yi doğru sırayla ayarlıyoruz
        } else {
            return selectedStartDate..<endDate
        }
    }
    
    func resetForm() {
        habitName = ""
        endDate = selectedStartDate
        notificationTime = Date()
        dateError = false
        showError = false
    }
    
    let textLimit = 50 // Habit Name Limit
    
    var body: some View {
        ZStack {
            Color.myBackgroundColor.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    Text("New Habit")
                        .font(.title)
                        .foregroundColor(.myTextPrimary)
                        .bold()
                    
                    TextField("Enter Habit Name", text: $habitName)
                        .onChange(of: habitName) {
                            limitText(30) // `DispatchQueue.main.async` kaldırıldı
                        }
                        .foregroundColor(.myTextPrimary)
                        .tint(.myAccentColor)
                        .padding()
                        .background(Color.myCardColor)
                        .cornerRadius(20)
                    
                    // 📅 Tarih Seçimi
                    VStack(spacing: 10) {
                        DatePicker("Start Date", selection: $selectedStartDate, displayedComponents: [.date])
                            .onChange(of: selectedStartDate) {
                                DispatchQueue.global(qos: .userInitiated).async {
                                    updateSelectedDates()
                                    checkDateOrder()
                                }
                            }
                            .foregroundColor(.myTextSecondary)
                            .tint(.myAccentColor)
                        
                        DatePicker("End Date", selection: $endDate, displayedComponents: [.date])
                            .onChange(of: endDate) {
                                DispatchQueue.global(qos: .userInitiated).async {
                                    updateSelectedDates()
                                    checkDateOrder()
                                }
                            }
                            .foregroundColor(.myTextSecondary)
                            .tint(.myAccentColor)
                    }
                    .padding()
                    .background(Color.myCardColor)
                    .cornerRadius(20)
                    // Birden fazla tarih seçimi için MultiDatePicker (iOS 17+)
                    if #available(iOS 17.0, *) {
                        MultiDatePicker("Select Dates", selection: $selectedDates, in: bounds)
                            .onChange(of: selectedStartDate) {
                                updateSelectedDates() // StartDate değiştiğinde tarih aralığını güncelle
                            }
                            .onChange(of: endDate) {
                                updateSelectedDates() // EndDate değiştiğinde tarih aralığını güncelle
                            }
                            .tint(.mySecondaryColor)
                            .frame(height: 300)
                            .padding()
                            .background(Color.myCardColor)
                            .cornerRadius(20)
                    } else {
                        // Eski versiyon için fallback
                        DatePicker("Habit Date", selection: .constant(Date()), displayedComponents: .date)
                            .accentColor(.myAccentColor)
                            .disabled(true)
                            .padding()
                            .overlay(
                                Text("MultiDatePicker iOS 17 Gerektirir")
                                    .foregroundColor(.red)
                                    .font(.caption)
                            )
                    }
                    
                    // ⏰ Bildirim Saati
                    DatePicker("Notification Time", selection: $notificationTime, displayedComponents: .hourAndMinute)
                        .foregroundColor(.myTextSecondary)
                        .tint(.myAccentColor)
                        .padding()
                        .background(Color.myCardColor)
                        .cornerRadius(20)
                    
                    // ⚠️ Hata Mesajları
                    if showError {
                        Text("Please enter a valid habit name.")
                            .foregroundColor(.myAccentColor)
                            .font(.caption)
                            .padding(.bottom, 8)
                    }
                    
                    // Hata mesajı
                    if dateError {
                        Text("End date must be later than start date.")
                            .foregroundColor(.myAccentColor)
                            .font(.caption)
                            .padding(.bottom, 8)
                    }
                    
                    // ✅ Alışkanlık Ekle Butonu
                    Button("Add Habit") {
                        addHabit()
                    }
                    .foregroundColor(.myTextPrimary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || dateError ? Color.gray : Color.myPrimaryColor)
                    .cornerRadius(20)
                    .controlSize(.extraLarge)
                    .shadow(color: .myPrimaryColor.opacity(0.6), radius: 10, y: 5)
                    .disabled(habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || dateError)
                }
                .padding()
                .onAppear() {
                    resetForm()
                }
            }
        }
    }
    
    // 🚀 Alışkanlığı ekleme fonksiyonu
    private func addHabit() {
        if habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            showError = true
        } else {
            for dateComponents in selectedDates {
                if let date = Calendar.current.date(from: dateComponents) {
                    viewModel.addHabit(name: habitName, date: date)
                    scheduleNotification(for: date, at: notificationTime, habitName: habitName)
                }
            }
            dismiss()
        }
    }
    
    // 🚀 Tarih sıralamasını kontrol eden fonksiyon
    private func checkDateOrder() {
        DispatchQueue.main.async {
            if selectedStartDate > endDate {
                dateError = true
            } else {
                dateError = false
            }
        }
    }
    
    // Function to keep text length in limits
    func limitText(_ upper: Int) {
        if habitName.count > upper {
            habitName = String(habitName.prefix(upper))
        }
    }
    
    // Bildirim Ayarlama Fonksiyonu
    func scheduleNotification(for date: Date, at time: Date, habitName: String) {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: date)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
        
        components.hour = timeComponents.hour
        components.minute = timeComponents.minute
        
        let triggerDate = calendar.date(from: components)!
        let trigger = UNCalendarNotificationTrigger(dateMatching: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate), repeats: false)
        
        let content = UNMutableNotificationContent()
        content.title = "Habit Reminder"
        content.body = "Time to complete your habit: \(habitName)"
        content.sound = .default
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    private func updateSelectedDates() {
        selectedDates = []
        let dateRange = getDatesInRange(from: selectedStartDate, to: endDate)
        selectedDates.formUnion(dateRange.map { Calendar.current.dateComponents([.year, .month, .day], from: $0) })
        // EndDate'i özel olarak ekleyelim
        selectedDates.insert(Calendar.current.dateComponents([.year, .month, .day], from: endDate))
    }
    
    private func getDatesInRange(from startDate: Date, to endDate: Date) -> [Date] {
        var dates = [Date]()
        var currentDate = startDate
        
        while currentDate <= endDate {
            dates.append(currentDate)
            if let nextDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate) {
                currentDate = nextDate
            } else {
                break
            }
        }
        return dates
    }
    
}
