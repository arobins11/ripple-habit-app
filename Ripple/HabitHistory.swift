//
//  HabitHistory.swift
//  Ripple
//
//  Task 3 — Progress tracking
//  Turns the saved habits and check-offs (SwiftData) into the numbers the
//  Progress and Calendar tabs show, so both tabs update as soon as a habit
//  is added, checked off, undone, or deleted on the Today screen.
//
//  AI USE: Written with Claude (Anthropic), model Claude Opus 5.5.
//  Prompt (paraphrased): Replace the sample data in the Progress and
//  Calendar tabs so they use the habits and completions we save.
//  AI-generated: this entire file.
//

import Foundation

struct HabitHistory {
    let habits: [Habit]
    let completions: [HabitCompletion]
    var calendar: Calendar = .current

    // MARK: - Check-offs per day

    /// Number of check-offs on each day, keyed by the start of that day.
    var countsByDay: [Date: Int] {
        Dictionary(grouping: completions) { calendar.startOfDay(for: $0.completedAt) }
            .mapValues(\.count)
    }

    /// Number of check-offs on one day.
    func completionCount(on date: Date) -> Int {
        countsByDay[calendar.startOfDay(for: date)] ?? 0
    }

    /// How many check-offs the current habits call for on a day.
    func scheduledCount(on date: Date) -> Int {
        habits.filter { $0.isScheduled(on: date, calendar: calendar) }.count
    }

    // MARK: - Date ranges

    /// The last `count` days, oldest first, ending with `date`.
    func lastDays(_ count: Int, endingOn date: Date = Date()) -> [Date] {
        let end = calendar.startOfDay(for: date)
        return (0..<count).reversed().compactMap {
            calendar.date(byAdding: .day, value: -$0, to: end)
        }
    }

    /// The seven days of the week that contains `date`.
    func daysOfWeek(containing date: Date = Date()) -> [Date] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: date) else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: week.start) }
    }

    /// Every day in the month that contains `date`.
    func daysOfMonth(containing date: Date) -> [Date] {
        guard let month = calendar.dateInterval(of: .month, for: date),
              let length = calendar.range(of: .day, in: .month, for: date)?.count else {
            return []
        }
        return (0..<length).compactMap { calendar.date(byAdding: .day, value: $0, to: month.start) }
    }

    // MARK: - Streaks

    /// Days in a row with at least one habit checked off.
    func overallStreak(today: Date = Date()) -> StreakResult {
        StreakCalculator.calculate(
            completionDates: completions.map(\.completedAt),
            scheduledWeekdays: Set(1...7),
            today: today,
            calendar: calendar
        )
    }

    /// One habit's streak, counting only the days it is scheduled.
    func streak(for habit: Habit, today: Date = Date()) -> StreakResult {
        StreakCalculator.calculate(
            completionDates: completionDates(for: habit),
            scheduledWeekdays: scheduledWeekdays(for: habit),
            today: today,
            calendar: calendar
        )
    }

    // MARK: - Consistency

    /// Percent of scheduled days the habit was checked off, from its first
    /// check-off through today. Today only counts once it is checked off, so
    /// the rate doesn't drop just because the day isn't over.
    /// Returns nil before the habit's first check-off.
    func completionRate(for habit: Habit, today: Date = Date()) -> Int? {
        let doneDays = Set(completionDates(for: habit).map { calendar.startOfDay(for: $0) })
        let end = calendar.startOfDay(for: today)
        guard let first = doneDays.filter({ $0 <= end }).min() else { return nil }

        let scheduled = scheduledWeekdays(for: habit)
        var day = first
        var scheduledCount = 0
        var doneCount = 0

        while day <= end {
            let isScheduled = scheduled.contains(calendar.component(.weekday, from: day))
            let isDone = doneDays.contains(day)
            let countToday = day < end || isDone
            if isScheduled && countToday {
                scheduledCount += 1
                if isDone { doneCount += 1 }
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }

        guard scheduledCount > 0 else { return nil }
        return Int((Double(doneCount) / Double(scheduledCount) * 100).rounded())
    }

    // MARK: - Helpers

    func completionDates(for habit: Habit) -> [Date] {
        let habitID = habit.id
        return completions.filter { $0.habitID == habitID }.map(\.completedAt)
    }

    /// Calendar weekday numbers (1 = Sunday … 7 = Saturday) the habit is due on,
    /// matching Habit.isScheduled(on:).
    func scheduledWeekdays(for habit: Habit) -> Set<Int> {
        guard habit.frequency == HabitFrequency.specificWeekdays else { return Set(1...7) }
        let days = Set(habit.weekdays.filter { (1...7).contains($0) })
        return days.isEmpty ? Set(1...7) : days
    }
}
