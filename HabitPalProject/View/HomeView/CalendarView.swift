//
//  CalendarView.swift
//  HabitPalProject
//
//  Created by Zeynep Turnalı on 12.01.2025.
//

import SwiftUI

struct CalendarView: View {
    @Binding var selectedDate: Date
    let isExpanded: Bool
    let dateLimit: Int // Kaç yıl öncesine ve sonrasına izin verileceği

    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()

    var body: some View {
        VStack {
            if isExpanded {
                monthlyCalendarView()
            } else {
                weeklyCalendarView()
            }
        }
        .cornerRadius(20)
        .padding()
    }

    // ✅ Aylık Takvim Görünümü
    @ViewBuilder
    private func monthlyCalendarView() -> some View {
        let days = generateMonthDays()
        let columns = Array(repeating: GridItem(.flexible()), count: 7)

        HStack {
            Button(action: previousMonth) {
                Image(systemName: "chevron.left").foregroundColor(.black)
            }
            
            Spacer()
            
            Text(dateFormatter.string(from: selectedDate))
                .font(.headline)

            Spacer()
            
            Button(action: nextMonth) {
                Image(systemName: "chevron.right").foregroundColor(.black)
            }
        }
        .padding()

        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(weekdaySymbols(), id: \.self) { day in
                Text(day)
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.secondary)
            }

            ForEach(days, id: \.self) { date in
                if let date = date {
                    dayView(for: date)
                } else {
                    Color.clear.frame(height: 40)
                }
            }
        }
        .padding()
    }

    // ✅ Haftalık Takvim Görünümü
    @ViewBuilder
    private func weeklyCalendarView() -> some View {
        let week = generateWeekDays()
        VStack {
            HStack {
                Button(action: previousWeek) {
                    Image(systemName: "chevron.left").foregroundColor(.myBorderColor)
                }

                Spacer()

                Text(dateFormatter.string(from: selectedDate))
                    .font(.headline)

                Spacer()

                Button(action: nextWeek) {
                    Image(systemName: "chevron.right").foregroundColor(.myBorderColor)
                }
            }
            .padding()

            HStack {
                ForEach(weekdaySymbols(), id: \.self) { day in
                    Text(day)
                        .font(.subheadline)
                        .bold()
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.myTextSecondary)
                }
            }
            .padding(.horizontal)

            HStack(spacing: 10) {
                ForEach(week, id: \.self) { date in
                    dayView(for: date)
                }
            }
            .padding(.horizontal)
        }
    }

    // 📅 Gün Görünümü
    private func dayView(for date: Date) -> some View {
        let isSelected = calendar.isDate(selectedDate, inSameDayAs: date)
        let isWithinLimit = isDateWithinLimit(date)

        return VStack {
            if isWithinLimit {
                Text("\(calendar.component(.day, from: date))")
                    .font(.headline)
                    .foregroundColor(isSelected ? Color.myTextSecondary : Color.myTextPrimary)
                    .frame(width: 40, height: 40)
                    .background(isSelected ? Color.mySecondaryColor : Color.clear)
                    .clipShape(Circle())
            } else {
                Text("\(calendar.component(.day, from: date))")
                    .font(.headline)
                    .foregroundColor(.gray)
                    .frame(width: 40, height: 40)
            }
        }
        .onTapGesture {
            if isWithinLimit {
                selectedDate = date
            }
        }
    }

    // ✅ Belirli tarih aralığında mı?
    private func isDateWithinLimit(_ date: Date) -> Bool {
        let today = calendar.startOfDay(for: Date())
        let pastLimit = calendar.date(byAdding: .year, value: -dateLimit, to: today)!
        let futureLimit = calendar.date(byAdding: .year, value: dateLimit, to: today)!
        return (pastLimit...futureLimit).contains(date)
    }

    // ✅ Ayın günlerini oluştur
    private func generateMonthDays() -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: selectedDate) else { return [] }
        let firstDay = monthInterval.start
        let daysInMonth = calendar.range(of: .day, in: .month, for: firstDay)?.count ?? 0

        let firstWeekday = calendar.component(.weekday, from: firstDay) - calendar.firstWeekday
        let leadingEmptyDays = firstWeekday >= 0 ? firstWeekday : firstWeekday + 7

        return Array(repeating: nil, count: leadingEmptyDays) +
            (0..<daysInMonth).compactMap { calendar.date(byAdding: .day, value: $0, to: firstDay) }
    }

    // ✅ Haftanın günlerini oluştur
    private func generateWeekDays() -> [Date] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: selectedDate) else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekInterval.start) }
    }

    // ✅ Haftanın gün isimleri
    private func weekdaySymbols() -> [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols
        let firstWeekdayIndex = calendar.firstWeekday - 1
        return Array(symbols[firstWeekdayIndex...] + symbols[..<firstWeekdayIndex])
    }

    // ✅ Önceki Ay / Hafta Fonksiyonları
    private func previousMonth() {
        shiftDate(by: -1, component: .month)
    }
    
    private func nextMonth() {
        shiftDate(by: 1, component: .month)
    }
    
    private func previousWeek() {
        shiftDate(by: -7, component: .day)
    }
    
    private func nextWeek() {
        shiftDate(by: 7, component: .day)
    }

    // ✅ Seçili tarihi kaydırma
    private func shiftDate(by value: Int, component: Calendar.Component) {
        if let newDate = calendar.date(byAdding: component, value: value, to: selectedDate) {
            selectedDate = newDate
        }
    }
}
