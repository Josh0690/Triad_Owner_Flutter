# ☕ Triad Coffee Roaster — Flutter Manager App

A full-featured mobile manager dashboard for Triad Coffee Roaster, built with Flutter.
Includes **device_preview** so you can preview it on any phone/tablet frame directly in the browser or desktop.

## Features

- 📊 **Dashboard** — KPI cards, revenue line chart, order type donut, top sellers, payment breakdown
- 🧾 **Orders** — Transaction history with search, filters, date range picker, pagination
- 📦 **Stock Manager** — Inventory table, low-stock alerts, quick restock, audit log
- 🍵 **Menu & Pricing** — Menu items grouped by category, add/edit/remove
- 👥 **Staff Accounts** — Staff cards with roles, status toggle, add/edit/remove
- ⋯ **More** — Theme switcher (Light/Dark/Espresso/Sage/Blush), profile editor
- 🔔 **Notifications** — Bell dropdown with stock alerts → tap to go to Stock Manager
- 📱 **Device Preview** — See the app in any device frame (iPhone, Pixel, iPad, etc.)

## Setup

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart ≥ 3.0.0

### Install & Run

```bash
# Install dependencies
flutter pub get

# Run on web (best for device_preview)
flutter run -d chrome

# Run on iOS simulator
flutter run -d ios

# Run on Android emulator
flutter run -d android

# Build for web
flutter build web
```

## Project Structure

```
lib/
├── main.dart                   # Entry point with DevicePreview
├── models/
│   └── models.dart             # Product, Order, Staff, Notification models
├── providers/
│   └── app_state.dart          # All state + business logic (ChangeNotifier)
├── theme/
│   └── app_theme.dart          # 5 color themes + typography helpers
├── widgets/
│   └── shared.dart             # AppCard, KpiCard, PrimaryButton, etc.
└── screens/
    ├── app_shell.dart           # Bottom nav + topbar + notification dropdown
    ├── dashboard_screen.dart    # Dashboard with charts
    ├── orders_screen.dart       # Transaction history
    ├── stock_screen.dart        # Inventory management
    ├── menu_screen.dart         # Menu & pricing
    ├── staff_screen.dart        # Staff accounts
    └── more_screen.dart         # Settings & appearance
```

## Dependencies

| Package | Purpose |
|---------|---------|
| `device_preview` | Preview app on any device frame |
| `provider` | State management |
| `fl_chart` | Line chart + pie chart |
| `google_fonts` | DM Sans + Playfair Display |
| `intl` | Date/number formatting |

## Device Preview Usage

When the app launches, the **Device Preview** toolbar appears. Use it to:
- Select any device (iPhone 15 Pro, Pixel 8, iPad, etc.)
- Toggle light/dark system theme
- Rotate the device
- Change locale
- Take screenshots

To disable DevicePreview for production, set `enabled: false` in `main.dart`:
```dart
DevicePreview(
  enabled: false, // ← change this
  builder: (context) => const TriadCoffeeApp(),
)
```
