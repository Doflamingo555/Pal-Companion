# Palworld Breeding Companion

A Flutter-based companion app for **Palworld breeding planning, breeding calculations, and collection management**.

The app helps players find optimal breeding chains using their existing pals, manage breeding plans, calculate breeding outcomes, and track breeding progress.

Works completely offline.

---

## Download

Download the latest Android APK from the GitHub Releases page->Assets:

**Latest Release:**

https://github.com/Doflamingo555/Pal-Companion/releases/tag/v1.0.0

---

## Features

### 🎯 Path Finder

Find an optimal breeding chain for any target pal using the pals you already own.

Features:

* Select any target pal
* Configure maximum breeding depth
* Add required pals
* Add optional preferred pals
* Generate breeding chains automatically
* Offline breeding calculations

---

### 📋 Breeding Plans

Save generated breeding chains as plans and track your breeding progress.

Features:

* Save breeding chains as reusable plans
* Multiple plans supported
* Rename plans
* Delete plans
* Progress tracking
* Step completion tracking
* Locked/unlocked progression
* Persistent storage

Example:

```text
☑ Step 1
Penking + Bushi = Bushi

▶ Step 2
Bushi + Penking = Anubis

🔒 Step 3
...
```

---

### 🧮 Breeding Calculator

Quickly determine breeding results without running the full solver.

Features:

* Select Parent A
* Select Parent B
* Instantly view resulting child
* Search parent combinations for a specific pal

---

### 🐾 My Pals

Manage your owned pal collection.

Features:

* Import owned pals from JSON
* Browse owned pals with icons
* Persistent local storage
* Offline access

---

### 💾 Persistent Storage

Uses SharedPreferences to automatically save:

* Imported roster
* Saved breeding plans
* Plan progress

Data survives:

* App restarts
* Device reboots

---

### 📥 JSON Import

Import owned pals from a JSON file instead of manually entering them.

Supported format:

```json
{
  "owned": ["1", "2", "3"]
}
```

Where the numbers are Palpedia IDs.

---

### 📱 Offline Support

The application bundles:

* Breeding database
* Pal icons
* Saved data

No internet connection required.

---

## Tech Stack

* Flutter
* Dart
* Material 3
* SharedPreferences

---

## Project Structure

```text
lib/
├── models/
├── screens/
├── services/
├── utils/
└── main.dart
```

---

## Current Features

* [x] Breeding path solver
* [x] Breeding calculator
* [x] My Pals collection management
* [x] JSON roster import
* [x] SharedPreferences persistence
* [x] Save breeding plans
* [x] Rename breeding plans
* [x] Delete breeding plans
* [x] Progress tracking
* [x] Locked step progression
* [x] Bottom navigation
* [x] Offline pal icons
* [x] Android APK support

---

## Roadmap

### Planned

* Pal Dictionary / Paldex
* Parent combination explorer
* Passive skill tracking
* Improved plan visualization
* Search improvements
* Animations and UI polish

### Future Ideas

* Palworld save-file import
* Passive breeding planner
* Breeding tree visualization
* Export/import breeding plans
* Team builder

---

## Building

Install dependencies:

```bash
flutter pub get
```

Run:

```bash
flutter run
```

Build APK:

```bash
flutter build apk --release
```

Generated APK:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Disclaimer

Palworld and all related names, trademarks, artwork, and intellectual property belong to Pocketpair.

This project is a fan-made companion application and is not affiliated with, endorsed by, or sponsored by Pocketpair.
