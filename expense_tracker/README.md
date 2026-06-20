# Expense Tracker — Mobile Developer Assessment

**B0626 - Rao Ali - Innovaxel - Mobile Developer**

A personal expense tracking mobile application built with Flutter for Innovaxel's Mobile Developer (Summer Intern) take-home assessment.

<p>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/State-Riverpod-3F51B5" />
  <img src="https://img.shields.io/badge/Storage-Hive-FFCA28" />
  <img src="https://img.shields.io/badge/Charts-fl__chart-2EA043" />
</p>

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack & Why Each Tool Was Chosen](#tech-stack--why-each-tool-was-chosen)
- [Storage Deep Dive: Hive vs SQLite vs SharedPreferences](#storage-deep-dive-hive-vs-sqlite-vs-sharedpreferences)
- [State Management: Why Riverpod](#state-management-why-riverpod)
- [Project Structure](#project-structure)
- [Architecture](#architecture)
- [Getting Started](#getting-started)
- [Design Decisions](#design-decisions)
- [Assessment Requirements Checklist](#assessment-requirements-checklist)
- [Author](#author)

---

## Overview

This app lets a user add, view, edit, and delete personal expenses, then see a visual summary of their spending by category. It was built as a **fully offline, local-first** mobile app — no backend server or internet connection is required, since all data lives on-device.

---

## Features

### Core Requirements

| Feature | Implementation |
|---|---|
| **Add Expense** | Form with Title, Amount, Category (8 presets), Date picker, optional Notes |
| **View All Expenses** | Card-based list, automatically sorted by date — most recent first |
| **Edit Expense** | Tap any card, or its edit icon, to open a pre-filled edit form |
| **Delete Expense** | Delete icon per card → confirmation dialog → removed from storage instantly |
| **Summary Screen** | Total spent, interactive pie chart, per-category breakdown with progress bars |

### Bonus Features Implemented

| Feature | Implementation |
|---|---|
| **Filter** | Bottom sheet to filter by category and/or date range, with an active-filter indicator badge |
| **Search** | Live search across title, category, and notes |
| **Input Validation** | Required fields, rejects ≤0 or non-numeric amounts, max-value sanity check |
| **Animations** | Staggered fade/slide-in list items, animated FAB entrance, smooth screen transitions via `flutter_animate` |
| **Dark Mode** | The app *is* dark mode — a deliberate dark-first design (see [Design Decisions](#design-decisions)) |
| **Charts** | Interactive `fl_chart` pie chart — tap a slice to see its exact percentage |
| **Clean Architecture** | Strict separation: models / state / UI / utilities (see [Architecture](#architecture)) |

---

## Screenshots

### Splash Screen
![Splash Screen](Screenshots/Splash.jpeg)
The initial app launch screen with branding and loading state.

### Home Screen / Dashboard
![Dashboard](Screenshots/Dashboard.jpeg)
Main expense list view with all added expenses, sorted by date with search and filter capabilities.

### Add Expense
![Add Expense](Screenshots/Add%20Expense.jpeg)
Form to create a new expense with title, amount, category selection, date picker, and optional notes.

### Search Expense
![Search Expense](Screenshots/Search%20expense.jpeg)
Live search functionality to quickly find expenses by title, category, or notes.

### Filter
![Filter](Screenshots/Filter.jpeg)
Advanced filtering options to filter expenses by category and date range with active filter indicators.

### Summary Screen
![Summary](Screenshots/Summary.jpeg)
Visual summary of spending with total amount, interactive pie chart breakdown by category, and per-category statistics.

---

## Tech Stack & Why Each Tool Was Chosen

This section exists so that every dependency in `pubspec.yaml` can be explained and defended — exactly as the assessment brief asks.

| Package | Category | What It Does | Why It Was Chosen Over Alternatives |
|---|---|---|---|
| **`flutter_riverpod`** | State management | Reactive state containers (`Provider`, `StateNotifier`) that the UI listens to and rebuilds from | Compile-safe (no `BuildContext` lookups like `Provider.of`), testable outside widgets, no boilerplate compared to `BLoC`, more scalable than raw `setState` once multiple screens need the same data |
| **`hive` / `hive_flutter`** | Local persistence | Stores `Expense` objects directly to disk as binary data | See full comparison below — chosen over SQLite/SharedPreferences for speed and simplicity given a single, non-relational data model |
| **`fl_chart`** | Data visualization | Renders the interactive pie chart on the Summary screen | Most mature, actively maintained Flutter charting library; supports touch callbacks needed for the "tap a slice to see %" interaction |
| **`google_fonts`** | Typography | Loads the "Space Grotesk" typeface at runtime | Avoids bundling font files manually; gives the app a distinctive look instead of the default system font |
| **`intl`** | Formatting | Formats currency (`Rs 2,200.00`) and dates (`19 Jun 2026`) | Industry-standard internationalization package maintained by the Dart team; avoids writing fragile manual string formatting |
| **`uuid`** | ID generation | Generates a unique ID (`v4`) for every new expense | Hive needs a unique key per record; UUIDs avoid collisions without needing an auto-increment counter (which Hive doesn't provide natively) |
| **`flutter_animate`** | Animation | Declarative `.animate().fadeIn().slideY()` style chained animations | Drastically less boilerplate than manually wiring `AnimationController` + `Tween` + `AnimatedBuilder` for every widget |
| **`gap`** | Layout utility | `Gap(12)` instead of `SizedBox(height: 12)` | Minor readability improvement, purely cosmetic in the codebase |
| **`hive_generator` + `build_runner`** | Code generation (dev only) | Generates `expense.g.dart`, the `TypeAdapter` that teaches Hive how to serialize/deserialize the `Expense` class | Hive can't reflect on arbitrary Dart classes at runtime (Dart has no runtime reflection in release mode), so this adapter must be generated at build time |

---

## Storage Deep Dive: Hive vs SQLite vs SharedPreferences

This is the question every interviewer asks, so here's the honest breakdown of all three options and why **Hive** was the right one for this specific app.

### SharedPreferences
A simple, built-in key-value store, but it **only stores primitives** — `String`, `int`, `bool`, `double`, `List<String>`. It's designed for small bits of state like "has the user seen the onboarding screen" or "is dark mode on."

- ❌ Cannot store a custom object like `Expense` directly.
- ❌ To store a *list* of expenses, you'd have to manually convert every expense to a JSON string, store all of them under one key, and re-parse the entire list on every single read/write — even just to delete one item.
- ❌ Not designed for anything beyond a handful of flags/settings.

**Verdict:** Wrong tool — it's a settings store, not a database.

### SQLite (via the `sqflite` package)
A real embedded relational database — the same engine used by native Android/iOS apps.

- ✅ Great for complex, relational data — e.g., if expenses needed to link to "Users" or "Budgets" tables with foreign keys, or needed advanced filtering via SQL `WHERE`/`JOIN` clauses.
- ❌ Requires writing a `DatabaseHelper` class by hand: opening/closing a connection, writing raw `CREATE TABLE` SQL, writing `INSERT`/`UPDATE`/`DELETE` query strings, and manually mapping `Map<String, dynamic>` rows back into Dart objects.
- ❌ For an app with **one model and no relations** (this assessment's scope), this is meaningfully more boilerplate for no real benefit.
- ❌ Slower for simple reads — every query goes through SQL parsing.

**Verdict:** Overkill for this app's data shape. Would be the right call if the app needed multi-table relationships or complex queries.

### Hive *(what this app uses)*
A pure-Dart, NoSQL key-value database designed specifically for Flutter.

- ✅ Stores actual Dart **objects** — `box.put(expense.id, expense)` — no manual JSON/SQL conversion.
- ✅ Binary storage format makes it one of the fastest local storage options available in Flutter — no SQL parsing overhead.
- ✅ The `TypeAdapter` (generated into `expense.g.dart` via `hive_generator` + `build_runner`) handles serialization automatically — you just annotate the model class with `@HiveType` / `@HiveField`.
- ✅ Works like a `Map`: `.put()`, `.get()`, `.delete()`, `.values` — minimal API surface, easy to reason about.
- ❌ Not relational — no joins, no foreign keys. Not a problem here since there's only one entity (`Expense`).

**Verdict:** The correct tool for this app's actual requirements — a single model, fast local reads/writes, zero backend.

### Summary Table

| | SharedPreferences | SQLite | **Hive (used here)** |
|---|---|---|---|
| Stores custom objects? | No (primitives only) | Yes, via manual mapping | Yes, natively |
| Needs SQL? | No | Yes | No |
| Setup complexity | Trivial | High (schema, migrations, raw queries) | Low (one annotated model + generated adapter) |
| Performance for this use case | N/A (wrong tool) | Slower (query parsing) | Fast (binary read/write) |
| Best suited for | App settings/flags | Complex relational data | Simple-to-medium structured local data |

---

## State Management: Why Riverpod

Three layers of state live in `lib/providers/expense_provider.dart`:

1. **`expenseProvider`** *(`StateNotifierProvider<ExpenseNotifier, List<Expense>>`)*
   The single source of truth. `ExpenseNotifier` wraps the Hive `Box<Expense>` and exposes `addExpense()`, `updateExpense()`, `deleteExpense()`. Every mutation re-reads from Hive and re-sorts by date, then updates `state` — any widget watching this provider rebuilds automatically.

2. **`filterProvider`** *(`StateProvider<ExpenseFilter>`)*
   Holds the currently active category/date-range filter selected in the filter bottom sheet.

3. **Derived providers** *(`filteredExpensesProvider`, `totalSpentProvider`, `categoryTotalsProvider`)*
   Plain `Provider`s that **compute** their value from the two providers above. They automatically recalculate whenever the underlying expense list or filter changes — no manual recomputation logic needed anywhere in the UI.

**Why not just `setState`?** Because the same expense data is needed on the Home screen, the Summary screen, and inside the filter sheet simultaneously. `setState` only triggers a rebuild of the local widget — there's no clean way to notify three different screens of a change without lifting state way up and passing callbacks through several constructors. Riverpod lets any widget, anywhere in the tree, just `ref.watch()` the data it needs.

**Why Riverpod over `Provider` (the older package) or `BLoC`?**
- Unlike `package:provider`, Riverpod providers are declared globally and don't depend on `BuildContext`, so they can't throw the classic "no ProviderFound" runtime error.
- Compared to `BLoC`, there's far less ceremony (no separate Event/State classes needed) for an app of this size.

---

## Project Structure

```
expense_tracker/
├── pubspec.yaml                   # Dependency manifest
├── README.md
└── lib/
    ├── main.dart                  # App entry point, Hive init, bottom nav shell
    │
    ├── models/
    │   ├── expense.dart           # Expense data class + ExpenseCategory presets
    │   └── expense.g.dart         # Generated Hive TypeAdapter (do not hand-edit)
    │
    ├── providers/
    │   └── expense_provider.dart  # All Riverpod state: CRUD notifier + derived providers
    │
    ├── screens/
    │   ├── home_screen.dart       # Expense list, search bar, filter sheet trigger
    │   ├── add_edit_screen.dart   # Shared Add/Edit form with validation
    │   └── summary_screen.dart    # Total card, pie chart, category breakdown
    │
    ├── widgets/
    │   └── expense_card.dart      # Reusable list item (icon, title, amount, actions)
    │
    └── utils/
        ├── app_theme.dart         # Centralized ThemeData — colors, typography, components
        └── formatters.dart        # Currency / date formatting helpers
```

---

## Architecture

This app follows a lightweight **separation-of-concerns** structure rather than a heavier pattern like full Clean Architecture (with use-cases/repositories/data-sources layers), since the scope is a single-entity CRUD app:

```
┌─────────────┐      watches      ┌──────────────────┐      reads/writes      ┌──────────┐
│   Screens   │ ───────────────▶  │  Riverpod         │ ─────────────────────▶ │   Hive    │
│  (UI only)  │ ◀─────────────── │  Providers         │ ◀───────────────────── │   Box     │
└─────────────┘     rebuilds      │ (business logic)   │      persisted data    └──────────┘
                                   └──────────────────┘
```

- **Screens** never talk to Hive directly — they only call `ref.read(expenseProvider.notifier).addExpense(...)` etc.
- **Providers** own all business logic (sorting, filtering, totals) — screens just display whatever the provider currently holds.
- **Models** are pure data classes with no UI or storage logic baked in (storage behavior is bolted on separately via the generated adapter).

This keeps the UI layer "dumb" (purely declarative) and makes the state logic independently testable without spinning up widgets.

---

## Getting Started

### Prerequisites
- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- An emulator/simulator or physical device

### Run

```bash
git clone https://github.com/Ali-Hassan-edu/<repo-name>.git
cd expense_tracker
flutter pub get
flutter run
```

> **Note:** `expense.g.dart` (the generated Hive adapter) is already committed, so `build_runner` does **not** need to be run to get the app working out of the box. If you modify `Expense` (add/remove a `@HiveField`), regenerate it with:
> ```bash
> dart run build_runner build --delete-conflicting-outputs
> ```

---

## Design Decisions

- **Dark-first theme** — built around Innovaxel's brand green (`#2EA043`) on a deep slate background (`#0D1117`), rather than offering dark mode as a secondary toggle.
- **Space Grotesk typeface** (via `google_fonts`) — a geometric, modern font chosen over the system default for a more deliberate, branded feel.
- **Per-category color coding** — each of the 8 categories has a fixed accent color used consistently across the list, the filter chips, and the pie chart, so a user can visually pattern-match spending without reading labels.
- **`IndexedStack`** for bottom navigation — keeps both the Expenses and Summary screens alive in memory when switching tabs, so scroll position and filter state aren't lost.
- **Single shared form (`AddEditScreen`)** — Add and Edit use the exact same widget, just initialized with or without an existing `Expense`, avoiding duplicated form logic.

---

## Assessment Requirements Checklist

| Requirement | Status |
|---|:---:|
| Add expense (title, amount, category, date, notes) | ✅ |
| View all expenses, mobile-friendly, sorted by date | ✅ |
| Edit any existing expense | ✅ |
| Delete any expense | ✅ |
| Easily accessible per-item actions | ✅ |
| Summary: total amount spent | ✅ |
| Summary: category-wise breakdown | ✅ |
| Summary: charts/visual indicators | ✅ |
| *Bonus:* Filter by category/date range | ✅ |
| *Bonus:* Input validation | ✅ |
| *Bonus:* Animations | ✅ |
| *Bonus:* Dark mode | ✅ |
| *Bonus:* Chart library | ✅ |
| *Bonus:* Clean architecture | ✅ |

---

## Author

**Rao Ali Hassan**
BS Software Engineering, COMSATS University Islamabad — Vehari Campus

[Portfolio](https://aliofficial.me) · [GitHub](https://github.com/Ali-Hassan-edu) · [LinkedIn](https://linkedin.com/in/ali-hassan-45b9b53b0) · raoali.edu@gmail.com
