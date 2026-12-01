//
//  ProgressView.swift
//  Ripple
//
//  Task 3 — Progress tab (layout by Francis Mordi)
//  Shows streaks and this week's progress from the habits and check-offs
//  saved with SwiftData. Updates automatically when habits change.
//
//  AI USE: Written with Claude (Anthropic), model Claude Opus 5.5.
//  Prompt (paraphrased): Replace the sample data in the Progress and
//  Calendar tabs so they use the habits and completions we save.
//  AI-generated: the data connections (queries, HabitHistory use, the
//  per-habit streak list, and the empty state). The card layout is Francis's.
//

import SwiftUI
import SwiftData

struct HabitProgressView: View {
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]
    @Query private var completions: [HabitCompletion]

    private var history: HabitHistory {
        HabitHistory(habits: habits, completions: completions)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Your Progress")
                        .font(.largeTitle)
                        .bold()

                    Text("Every small step counts.")
                        .foregroundStyle(.secondary)

                    if habits.isEmpty {
                        ContentUnavailableView(
                            "No habits yet",
                            systemImage: "chart.bar",
                            description: Text("Add a habit on the Today tab and check it off to see your progress here.")
                        )
                        .padding(.top, 40)
                    } else {
                        progressContent(history)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
        }
    }

    @ViewBuilder
    private func progressContent(_ history: HabitHistory) -> some View {
        let streak = history.overallStreak()
        let counts = history.countsByDay
        let week = history.daysOfWeek()
        let weekCompleted = week.reduce(0) { $0 + (counts[$1] ?? 0) }
        let weekGoal = week.reduce(0) { $0 + history.scheduledCount(on: $1) }
        let recent = history.lastDays(7)
        let busiestDay = max(recent.map { counts[$0] ?? 0 }.max() ?? 0, 1)

        HStack(spacing: 12) {
            statCard(
                title: "Current Streak",
                value: "\(streak.currentStreak)",
                symbol: "flame.fill",
                color: .orange
            )

            statCard(
                title: "Best Streak",
                value: "\(streak.bestStreak)",
                symbol: "trophy.fill",
                color: .yellow
            )
        }

        Text("Streaks count the days in a row you checked off at least one habit.")
            .font(.caption)
            .foregroundStyle(.secondary)

        if let milestone = streak.reachedMilestone {
            Label("You reached a \(milestone)-day streak!", systemImage: "party.popper.fill")
                .font(.headline)
                .foregroundStyle(.orange)
        }

        VStack(alignment: .leading, spacing: 12) {
            Label(
                "Completed Habits",
                systemImage: "checkmark.circle.fill"
            )
            .font(.headline)

            Text("\(weekCompleted)")
                .font(.system(size: 38, weight: .bold))

            Text("Check-offs this week")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ProgressView(
                value: Double(min(weekCompleted, max(weekGoal, 1))),
                total: Double(max(weekGoal, 1))
            )
            .tint(.green)

            Text("\(weekCompleted) of \(weekGoal) scheduled check-offs this week")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))

        VStack(alignment: .leading, spacing: 14) {
            Text("Recent Progress")
                .font(.title2)
                .bold()

            ForEach(recent, id: \.self) { day in
                let completed = counts[day] ?? 0

                HStack {
                    Text(day.formatted(.dateTime.weekday(.abbreviated)))
                        .frame(width: 45, alignment: .leading)

                    ProgressView(
                        value: Double(completed),
                        total: Double(busiestDay)
                    )
                    .tint(.green)

                    Text("\(completed)")
                        .fontWeight(.semibold)
                        .frame(width: 25)
                }
            }

            Text("Check-offs per day, last 7 days")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))

        VStack(alignment: .leading, spacing: 14) {
            Text("Habit Streaks")
                .font(.title2)
                .bold()

            ForEach(habits) { habit in
                let habitStreak = history.streak(for: habit)

                HStack(spacing: 12) {
                    Image(systemName: habit.icon)
                        .foregroundStyle(.tint)
                        .frame(width: 24)

                    Text(habit.name)
                        .fontWeight(.medium)

                    Spacer()

                    Label("\(habitStreak.currentStreak)", systemImage: "flame.fill")
                        .foregroundStyle(.orange)
                        .monospacedDigit()

                    Text("best \(habitStreak.bestStreak)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }

            Text("Weekday habits only count the days they're scheduled.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func statCard(
        title: String,
        value: String,
        symbol: String,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 32, weight: .bold))

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
