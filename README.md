# Ripple

**COSC 435 Mobile Application Development, Group 3**
Brendon Young, Kelsey Wright, Francis Mordi, Anthony Robinson II

Ripple is an iPhone app that helps people build healthy habits by starting small. Users set up a few daily habits, group them into morning, afternoon, and evening routines, check them off each day, and watch their progress grow over time. Reminders, streaks, and a daily motivational quote help keep them consistent.

## Features

| Tab | What it does |
|---|---|
| **Onboarding** (first launch only) | Welcome screen, choose a focus area, pick starter habits, and set a reminder time |
| **Today** | Habits grouped into Morning, Afternoon, and Evening routines, with the daily quote and a progress count for each routine. Add, edit, delete, and drag to reorder habits. Check off a habit (with an animated checkmark) or undo it. A banner appears when a routine is finished. |
| **Journal** | Write and save a daily entry with your thoughts and mood. Optional privacy lock using Face ID, Touch ID, or the device passcode. |
| **Progress** | Current and best streak, this week's check-offs compared with what's scheduled, check-offs for each of the last 7 days, and a streak for every habit. Updates as soon as habits are checked off. |
| **Calendar** | Month calendar of the days habits were checked off (switch between months), weekly and monthly charts (Swift Charts), and each habit's consistency percentage |

Habit settings include a name (validated before saving), an icon, the days the habit repeats (every day or specific weekdays), and a reminder time. Reminders are delivered as local notifications.

## Who built what

| Task | Member | Work |
|---|---|---|
| 1 | Anthony Robinson II | Today screen, habit form and settings, check off and undo, reordering, Task 1 UI tests, integration of Tasks 2 and 3 into the app |
| 2 | Kelsey Wright | Onboarding, daily journal, journal privacy lock, animations, Task 2 unit and UI tests |
| 3 | Francis Mordi | Streak calculator and tests, Progress and Calendar screens, celebration view |
| 4 | Brendon Young | SwiftData models and persistence, reminder notifications, ZenQuotes API service with caching, automated tests |

## Tech stack

- **Language and UI:** Swift and SwiftUI
- **Data storage:** SwiftData (habits, habit completions, journal entries, quotes, user preferences). Every check-off is saved as a dated `HabitCompletion`, and the Progress and Calendar tabs read those records with `@Query`, so they update automatically.
- **Notifications:** UserNotifications framework
- **Daily quote:** [ZenQuotes API](https://zenquotes.io) (`https://zenquotes.io/api/today`), fetched with URLSession, cached once per day, with a built-in fallback quote when offline
- **Charts:** Swift Charts
- **Privacy lock:** LocalAuthentication
- **Testing:** XCTest and XCUITest
- **Package dependency:** [ConfettiSwiftUI](https://github.com/simibac/ConfettiSwiftUI) 3.0.0 (Swift Package Manager)

## Requirements

- A Mac with **Xcode 26.5 or later** (the app's minimum iOS version is 26.5)
- An iPhone simulator or iPhone running iOS 26.5 or later
- An internet connection for the daily quote (the app still works offline and shows a fallback quote)
- No API keys or accounts are needed

## How to run

1. Clone the repository:
   ```bash
   git clone https://github.com/arobins11/ripple-habit-app.git
   ```
2. Open `Ripple.xcodeproj` in Xcode.
3. Wait for Xcode to finish resolving the Swift package (shown in the bottom of the Project navigator). If it doesn't start, choose **File > Packages > Resolve Package Versions**.
4. Select the **Ripple** scheme and an iPhone simulator (for example, iPhone 17).
5. Press **Cmd + R** to build and run.

Onboarding appears only on the first launch. To see it again, delete the app from the simulator and run it again.

## Running the tests

Press **Cmd + U** in Xcode, or run a single test file from the Test navigator.

| File | Covers |
|---|---|
| `RippleTests/RippleTests.swift` | Data models, persistence, notifications, quote service |
| `RippleTests/StreakCalculatorTests.swift` | Streak calculation |
| `RippleTests/HabitHistoryTests.swift` | Progress and Calendar numbers: check-offs per day, streaks, weekday schedules, consistency |
| `RippleTests/Task2Tests.swift` | Onboarding and journal logic |
| `RippleUITests/Task1UITests.swift` | Adding, completing, undoing, and deleting habits, and name validation |
| `RippleUITests/Task2UITests.swift` | Onboarding and journal screens |
| `RippleUITests/RippleUITests.swift`, `RippleUITestsLaunchTests.swift` | App launch and launch performance |

## Project structure

```
Ripple/
├── RippleApp.swift, ContentView.swift   App entry point and tab bar
├── Models/                              SwiftData models (Task 4)
├── Services/                            NotificationService, QuoteService (Task 4)
├── Task1/                               Today screen and habit management (Task 1)
├── Task2/                               Onboarding, Journal, Animations (Task 2)
├── ProgressView.swift, CalendarHistoryView.swift,
│   HabitHistory.swift, StreakCalculator.swift,
│   CelebrationView.swift                Progress and streaks (Task 3)
RippleTests/                             Unit tests
RippleUITests/                           UI tests
```

## Known limitations

- The Lottie package is not added to the project, so the onboarding and completion animations use animated SF Symbols instead (the code falls back automatically).
