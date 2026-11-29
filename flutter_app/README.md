# SpendMate - Flutter Mobile Application 📱

Production-ready Flutter conversion of the **SpendMate** Personal Finance & Expense Manager.

## 📁 Project Structure

```
flutter_app/
├── assets/
│   └── images/
│       └── logo.png              # 3D SpendMate Metallic App Logo
├── lib/
│   ├── main.dart                 # App Entry Point & Dark Mode System Overlay
│   ├── theme/
│   │   └── app_theme.dart        # Calibrated Slate Dark Theme (#080E18, #0B1320, #0F172A, #0D9488)
│   ├── models/
│   │   └── models.dart           # Expense & SavingsGoal Data Models
│   ├── services/
│   │   └── spendmate_store.dart  # Offline Reactive State Store (ChangeNotifier)
│   └── screens/
│       ├── splash_screen.dart    # Centered 3D Logo with 45° Specular Shimmer & Concentric Pulse
│       ├── signup_screen.dart    # Username, Email ID, Password, Confirm Password (with Live Validation)
│       ├── login_screen.dart     # Clean Sign-In with Eye Toggle & Google SSO
│       ├── main_shell.dart       # 5-Tab Bottom Navigation Bar
│       ├── home_screen.dart      # Real-Time Balance, Daily Pace Guide, Quick Actions, Transactions
│       ├── goals_screen.dart     # Compact Sub-Nav, Add Money & Create Goal Bottom Sheets, Round-Up Rule
│       └── expenses_screen.dart  # Filter Chips (All, Food, Transit), Categorized Ledger Cards
└── pubspec.yaml                  # Dependencies (google_fonts, intl, shared_preferences)
```

## 🚀 How to Run

1. Make sure Flutter SDK is installed:
   ```bash
   flutter doctor
   ```
2. Navigate to the project directory:
   ```bash
   cd flutter_app
   ```
3. Get packages:
   ```bash
   flutter pub get
   ```
4. Run on your connected phone, emulator, or Chrome:
   ```bash
   flutter run
   ```

## 🎨 Color Palette & Design Tokens
- **Background Canvas**: `#080E18`
- **Surface Frame**: `#0B1320`
- **Card Background**: `#0F172A`
- **Input Fill**: `#1E293B`
- **Primary Teal**: `#0D9488`
- **Emerald Accent**: `#10B981`
