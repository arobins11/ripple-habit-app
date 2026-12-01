//
//  CalendarHistoryView.swift
//  Ripple
//
//  Task 3 — Calendar tab (layout by Francis Mordi)
//  A month calendar of the days habits were checked off, weekly and monthly
//  charts (Swift Charts), and each habit's consistency, all read from the
//  habits and check-offs saved with SwiftData.
//
//  AI USE: Written with Claude (Anthropic), model Claude Opus 5.5.
//  Prompt (paraphrased): Replace the sample data in the Progress and
//  Calendar tabs so they use the habits and completions we save.
//  AI-generated: the data connections (queries, HabitHistory use, month
//  switching, and the empty state). The card and chart layout is Francis's.
//

import SwiftUI
import SwiftData
import Charts

struct CalendarHistoryView: View {
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]
    @Query private var completions: [HabitCompletion]

    /// First day of the month being shown. Starts on the current month.
    @State private var displayedMonth: Date =
        Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()

    private let calendar = Calendar.current

    private var history: HabitHistory {
        HabitHistory(habits: habits, completions: completions, calendar: calendar)
    }

    private var isShowingCurrentMonth: Bool {
        calendar.isDate(displayedMonth, equalTo: Date(), toGranularity: .month)
    }

    /// Weekday letters starting on the user's first day of the week.
    private var weekdayLetters: [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// Blank cells before the 1st, then one cell per day of the month.
    private var calendarCells: [Date?] {
        let days = history.daysOfMonth(containing: displayedMonth)
        guard let firstDay = days.first else { return [] }
        let leadingSpaces = (calendar.component(.weekday, from: firstDay) - calendar.firstWeekday + 7) % 7
        return Array<Date?>(repeating: nil, count: leadingSpaces) + days.map { Optional($0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // Screen heading
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Completion History")
                            .font(.largeTitle)
                            .bold()

                        Text("See how consistently you build your habits.")
                            .foregroundStyle(.secondary)
                    }

                    if habits.isEmpty && completions.isEmpty {
                        ContentUnavailableView(
                            "No history yet",
                            systemImage: "calendar",
                            description: Text("Check off habits on the Today tab and the days you complete them will show up here.")
                        )
                        .padding(.top, 40)
                    } else {
                        historyContent(history)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
        }
    }

    @ViewBuilder
    private func historyContent(_ history: HabitHistory) -> some View {
        let counts = history.countsByDay
        let today = calendar.startOfDay(for: Date())

        let weeklyData = history.lastDays(7).map { day in
            ChartDay(
                date: day,
                label: day.formatted(.dateTime.weekday(.abbreviated)),
                completions: counts[day] ?? 0
            )
        }

        let monthlyData = history.daysOfMonth(containing: displayedMonth).map { day in
            MonthDay(
                day: calendar.component(.day, from: day),
                completions: counts[day] ?? 0
            )
        }

        // Calendar history
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Button {
                    changeMonth(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                }
                .accessibilityLabel("Previous month")

                Spacer()

                Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                    .font(.title2)
                    .bold()

                Spacer()

                Button {
                    changeMonth(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(isShowingCurrentMonth)
                .accessibilityLabel("Next month")
            }

            HStack {
                ForEach(Array(weekdayLetters.enumerated()), id: \.offset) { _, letter in
                    Text(letter)
                        .font(.caption)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible()), count: 7),
                spacing: 10
            ) {
                ForEach(Array(calendarCells.enumerated()), id: \.offset) { _, date in
                    if let date {
                        let completed = (counts[date] ?? 0) > 0
                        let isToday = date == today

                        Text("\(calendar.component(.day, from: date))")
                            .font(.subheadline)
                            .fontWeight(completed ? .bold : .regular)
                            .foregroundStyle(completed ? .white : .primary)
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .background(completed ? Color.green : Color.gray.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(isToday ? Color.accentColor : Color.clear, lineWidth: 2)
                            )
                    } else {
                        Color.clear
                            .frame(height: 36)
                    }
                }
            }

            Label("Day with at least one habit checked off", systemImage: "checkmark.circle.fill")
                .font(.caption)
                .foregroundStyle(.green)
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))

        // Weekly chart
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Progress")
                .font(.title2)
                .bold()

            Text("Check-offs per day, last 7 days")
                .font(.caption)
                .foregroundStyle(.secondary)

            Chart(weeklyData) { item in
                BarMark(
                    x: .value("Day", item.label),
                    y: .value("Completed", item.completions)
                )
                .foregroundStyle(.green)
                .cornerRadius(5)
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 180)
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))

        // Monthly chart
        VStack(alignment: .leading, spacing: 12) {
            Text("Monthly Progress")
                .font(.title2)
                .bold()

            Text("Check-offs per day in \(displayedMonth.formatted(.dateTime.month(.wide)))")
                .font(.caption)
                .foregroundStyle(.secondary)

            Chart(monthlyData) { item in
                BarMark(
                    x: .value("Date", item.day),
                    y: .value("Completed", item.completions)
                )
                .foregroundStyle(.blue)
                .cornerRadius(3)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: 5))
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .frame(height: 200)
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))

        // Habit completion rates
        VStack(alignment: .leading, spacing: 16) {
            Text("Habit Consistency")
                .font(.title2)
                .bold()

            Text("Scheduled days checked off, since each habit's first check-off")
                .font(.caption)
                .foregroundStyle(.secondary)

            ForEach(habits) { habit in
                let rate = history.completionRate(for: habit)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(habit.name)
                            .fontWeight(.medium)

                        Spacer()

                        if let rate {
                            Text("\(rate)%")
                                .fontWeight(.semibold)
                                .monospacedDigit()
                        } else {
                            Text("No check-offs yet")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    ProgressView(value: Double(rate ?? 0), total: 100)
                        .tint(rateColor(rate ?? 0))
                }
            }
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func rateColor(_ rate: Int) -> Color {
        if rate >= 80 { return .green }
        if rate >= 60 { return .orange }
        return .red
    }

    private func changeMonth(by value: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) else { return }
        if newMonth > Date() { return }
        displayedMonth = newMonth
    }
}

private struct ChartDay: Identifiable {
    let date: Date
    let label: String
    let completions: Int
    var id: Date { date }
}

private struct MonthDay: Identifiable {
    let day: Int
    let completions: Int
    var id: Int { day }
}
