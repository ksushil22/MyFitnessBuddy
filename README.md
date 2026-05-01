<div align="center">
  <img src="docs/logo.png" alt="MyFitnessBuddy Logo" width="120" style="border-radius: 22px;" />
  <h1>MyFitnessBuddy</h1>
  <p><em>It is a purely vibe-coded application.</em></p>
  <p>
    <img src="https://img.shields.io/badge/platform-iOS-black?style=flat-square&logo=apple" />
    <img src="https://img.shields.io/badge/swift-5.9-orange?style=flat-square&logo=swift" />
    <img src="https://img.shields.io/badge/HealthKit-enabled-red?style=flat-square" />
    <img src="https://img.shields.io/badge/WidgetKit-supported-blue?style=flat-square" />
    <img src="https://img.shields.io/badge/No%20API-offline%20first-brightgreen?style=flat-square" />
  </p>
</div>

---

## Overview

**MyFitnessBuddy** is a personal iOS fitness companion built entirely offline — no backend, no subscriptions, no tracking. It combines workout planning, calorie logging, hydration tracking, and step counting into one clean, dark-themed app, with a Lock Screen + Home Screen widget suite.

> Built with SwiftUI, HealthKit, and WidgetKit. Purely vibes.

---

## Features

### Workout Planning
- Push / Pull / Legs / Rest split with smart adaptive scheduling
- Per-session exercise logging with sets, reps, and weight
- Rest timer with Lock Screen widget countdown
- Progressive overload reminders every 5 sessions

### Nutrition Logging
- 100+ item Indian + common food database — no API required
- Daily calorie and protein tracking with goal progress
- Meal log by breakfast, lunch, dinner, and snacks

### Hydration Tracking
- Log water glasses throughout the day
- Configurable daily goal
- Visual dot-progress bar on Home Screen widget

### Step Tracking
- Live step count via HealthKit
- Daily goal progress with automatic HealthKit observer
- Steps sync to widget via App Group shared defaults

### Smart Insights
- Context-aware coaching messages based on time of day, energy level, streak, and nutrition
- Alerts for under-fuelling, protein gaps, dehydration, and injury prevention

### Widgets
| Widget Size | What it Shows |
|---|---|
| Lock Screen Circular | Steps / Water / Workout (rotates every 3 min) |
| Lock Screen Rectangular | Progress bar + value for each metric |
| Home Screen Small | Today's plan + steps + hydration dots |
| Home Screen Medium | Plan + Steps + Water — all at a glance |

---

## Screenshots

> Coming soon.

---

## Tech Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI |
| Health Data | HealthKit |
| Widgets | WidgetKit |
| Persistence | UserDefaults + App Groups |
| Notifications | UserNotifications |
| Audio | AVFoundation / AudioToolbox |
| Architecture | Single-file, observable state (`FitStore`) |

---

## Getting Started

### Requirements
- Xcode 15+
- iOS 17+
- A physical device (HealthKit does not run on Simulator)

### Setup
1. Clone the repo
   ```bash
   git clone https://github.com/ksushil22/MyFitnessBuddy.git
   cd MyFitnessBuddy
   ```
2. Open `MyFitnessBuddy.xcodeproj` in Xcode
3. Set your development team in **Signing & Capabilities**
4. Update the App Group identifier (`group.com.sush.MyFitnessBuddy`) to match your own if needed
5. Build & run on your device

---

## Project Structure

```
MyFitnessBuddy/
├── MyFitnessBuddy/
│   ├── ContentView.swift          # Entire app UI + state + logic
│   └── HealthKitManager.swift     # Step count fetching & HealthKit observer
├── MyFitnessBuddyWidgetExtension/
│   ├── MyFitnessBuddyWidgetExtension.swift       # All widget views
│   └── MyFitnessBuddyWidgetExtensionBundle.swift # Widget bundle entry
└── MyFitnessBuddyWidget/
    └── MyFitnessBuddyWidget.swift
```

---

## Design

The app uses a custom dark design system — near-black backgrounds with a restrained olive accent (`#808533`) and cream text (`#F0F2D8`). Georgia serif for display type. No third-party UI libraries.

---

## License

Personal project. No license. Use it, fork it, vibe with it.
