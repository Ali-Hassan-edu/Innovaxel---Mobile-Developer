# B0626 - Rao Ali - Innovaxel - Mobile Developer

A polished personal expense tracking Flutter application built as a take-home assessment for Innovaxel.

---

## 📱 Features

### Core (All Required Features)
- ✅ **Add Expense** — Title, Amount, Category (8 options), Date picker, Notes
- ✅ **View All Expenses** — Card-based UI sorted by date (most recent first)
- ✅ **Edit & Delete** — Per-card edit/delete buttons with confirmation dialog
- ✅ **Summary Screen** — Total spent, interactive pie chart, category-wise breakdown with progress bars

### Bonus Features
- ✅ **Filter by Category & Date Range** — Bottom sheet filter with active indicator
- ✅ **Input Validation** — No negative values, required fields enforced, max amount check
- ✅ **Smooth Animations** — Staggered list reveals, fade/slide transitions via `flutter_animate`
- ✅ **Dark Mode** — First-class dark theme (deep navy + Innovaxel green accent)
- ✅ **FL Chart** — Interactive pie chart with touch callbacks
- ✅ **Clean Architecture** — Separated models / providers / screens / widgets / utils
- ✅ **Search** — Live search across title, category, and notes

---

## 🏗️ Architecture

```
lib/
├── main.dart                  # App entry, Hive init, bottom nav shell
├── models/
│   ├── expense.dart           # Hive model + ExpenseCategory helper
│   └── expense.g.dart         # Generated Hive type adapter
├── providers/
│   └── expense_provider.dart  # Riverpod StateNotifier + filter providers
├── screens/
│   ├── home_screen.dart       # Expense list, search, filter
│   ├── add_edit_screen.dart   # Add / Edit form with validation
│   └── summary_screen.dart    # Pie chart + category breakdown
├── widgets/
│   └── expense_card.dart      # Reusable expense card component
└── utils/
    ├── app_theme.dart         # Complete Material 3 dark theme
    └── formatters.dart        # Currency, date helpers
```

**State Management:** Riverpod (`StateNotifierProvider` for expenses, `StateProvider` for filters, `Provider` for derived totals)

**Persistence:** Hive (offline-first, no network dependency)

**Charts:** fl_chart (pie chart with touch interaction)

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`

### Run

```bash
git clone https://github.com/Ali-Hassan-edu/B0626---Rao-Ali---Innovaxel---Mobile-Developer
cd expense_tracker
flutter pub get
flutter run
```

> No code generation step needed — `expense.g.dart` is committed.

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `hive` + `hive_flutter` | Local persistence |
| `fl_chart` | Pie chart visualisation |
| `flutter_animate` | Declarative animations |
| `google_fonts` | Space Grotesk typography |
| `intl` | Date/currency formatting |
| `uuid` | Unique expense IDs |
| `gap` | Spacing utility |

---

## 🎨 Design Decisions

- **Dark-first theme** matching Innovaxel's green accent (`#2EA043`) for brand alignment
- **Space Grotesk** typeface — modern, geometric, highly readable on mobile
- **Category color coding** — each of 8 categories has a unique color used consistently across cards, filters, and charts
- **Riverpod over setState** — ensures predictable, testable state across screens without prop drilling
- **Hive over SQLite** — lightweight key-value store, zero configuration, excellent Flutter integration
- **IndexedStack navigation** — preserves screen state when switching tabs

---

## 👨‍💻 Author

**Rao Ali Hassan**  
BS Software Engineering, COMSATS University Islamabad – Vehari Campus  
[aliofficial.me](https://aliofficial.me) · [GitHub](https://github.com/Ali-Hassan-edu) · raoali.edu@gmail.com
