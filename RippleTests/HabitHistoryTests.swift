//
//  HabitHistoryTests.swift
//  RippleTests
//
//  Task 3 — Tests for the numbers the Progress and Calendar tabs show.
//
//  AI USE: Written with Claude (Anthropic), model Claude Opus 5.5.
//  Prompt (paraphrased): Replace the sample data in the Progress and
//  Calendar tabs so they use the habits and completions we save.
//  AI-generated: this entire file.
//

import XCTest
import SwiftData
@testable import Ripple

@MainActor
final class HabitHistoryTests: XCTestCase {

    var container: ModelContainer!
    var context: ModelContext!
    let calendar = Calendar(identifier: .gregorian)

    override func setUpWithError() throws {
        let schema = Schema([Habit.self, HabitCompletion.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [configuration])
        context = container.mainContext
    }

    override func tearDownWithError() throws {
        context = nil
        container = nil
    }

    /// November 2026: the 1st is a Sunday.
    func day(_ day: Int, hour: Int = 9) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour))!
    }

    func makeHabit(_ name: String, weekdays: [Int] = []) -> Habit {
        let habit = Habit(
            name: name,
            frequency: weekdays.isEmpty ? HabitFrequency.daily : HabitFrequency.specificWeekdays,
            weekdays: weekdays
        )
        context.insert(habit)
        return habit
    }

    func checkOff(_ habit: Habit, on date: Date) -> HabitCompletion {
        let completion = HabitCompletion(habitID: habit.id, completedAt: date)
        context.insert(completion)
        return completion
    }

    func testCountsCheckOffsPerDay() {
        let walk = makeHabit("Walk")
        let read = makeHabit("Read")
        let history = HabitHistory(
            habits: [walk, read],
            completions: [checkOff(walk, on: day(3)), checkOff(read, on: day(3, hour: 20)), checkOff(walk, on: day(4))],
            calendar: calendar
        )

        XCTAssertEqual(history.completionCount(on: day(3)), 2)
        XCTAssertEqual(history.completionCount(on: day(4)), 1)
        XCTAssertEqual(history.completionCount(on: day(5)), 0)
    }

    func testOverallStreakCountsDaysWithAnyCheckOff() {
        let walk = makeHabit("Walk")
        let read = makeHabit("Read")
        let history = HabitHistory(
            habits: [walk, read],
            completions: [checkOff(walk, on: day(10)), checkOff(read, on: day(11)), checkOff(walk, on: day(12))],
            calendar: calendar
        )

        let streak = history.overallStreak(today: day(12))
        XCTAssertEqual(streak.currentStreak, 3)
        XCTAssertEqual(streak.bestStreak, 3)
    }

    func testWeekdayHabitStreakSkipsUnscheduledDays() {
        // Monday (2) and Wednesday (4) only. Nov 2 is a Monday, Nov 4 a Wednesday.
        let gym = makeHabit("Gym", weekdays: [2, 4])
        let history = HabitHistory(
            habits: [gym],
            completions: [checkOff(gym, on: day(2)), checkOff(gym, on: day(4))],
            calendar: calendar
        )

        XCTAssertEqual(history.streak(for: gym, today: day(5)).currentStreak, 2)
    }

    func testCompletionRateSinceFirstCheckOff() {
        let walk = makeHabit("Walk")
        // Checked off on the 1st and 3rd, missed the 2nd. Today (the 4th) isn't done yet.
        let history = HabitHistory(
            habits: [walk],
            completions: [checkOff(walk, on: day(1)), checkOff(walk, on: day(3))],
            calendar: calendar
        )

        XCTAssertEqual(history.completionRate(for: walk, today: day(4)), 67)
    }

    func testCompletionRateIsNilBeforeFirstCheckOff() {
        let walk = makeHabit("Walk")
        let history = HabitHistory(habits: [walk], completions: [], calendar: calendar)

        XCTAssertNil(history.completionRate(for: walk, today: day(4)))
    }

    func testScheduledCountUsesEachHabitsDays() {
        let walk = makeHabit("Walk")
        let gym = makeHabit("Gym", weekdays: [2])   // Mondays
        let history = HabitHistory(habits: [walk, gym], completions: [], calendar: calendar)

        XCTAssertEqual(history.scheduledCount(on: day(2)), 2)   // Monday
        XCTAssertEqual(history.scheduledCount(on: day(3)), 1)   // Tuesday
    }

    func testMonthHasEveryDay() {
        let history = HabitHistory(habits: [], completions: [], calendar: calendar)
        XCTAssertEqual(history.daysOfMonth(containing: day(15)).count, 30)
    }
}
