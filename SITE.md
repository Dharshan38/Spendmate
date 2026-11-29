# SpendMate - Personal Finance Mobile Application Blueprint & Sitemap (SITE.md)

## 1. Core Identity
- **Project Name:** SpendMate
- **Stitch Project ID:** `1822902551793052993`
- **Tagline:** Track. Plan. Save. · Personal Edition
- **Official Logo Assets:** `site/public/logo.png` (High-resolution 3D embossed fintech monogram) & `site/public/logo.svg` (Scalable vector)
- **Mission:** Empower individuals to effortlessly track daily personal expenses, manage monthly budgets, maintain disciplined spending pace, and build savings with a clean, fast, professional mobile interface.
- **Target Audience:** Working professionals, freelancers, and individuals managing daily personal expenses, household bills, subscriptions, and long-term savings goals.
- **Voice:** Clear, practical, supportive, disciplined, and friction-free.

## 2. Visual Language
- **Vibe:** Clean Professional Finance, High Readability, Minimalist Mobile First, Luxury Dark/Light Mode.
- **Palette Baseline:** Slate / Pure White, Professional Teal `#0D9488`, Emerald `#10B981`, Expense Red `#DC2626`, Warning Amber `#D97706`.
- **Iconography:** Sleek turquoise-emerald 'S' monogram ribbon with upward financial growth arrow.

## 3. Architecture & File Structure
- Production Root: `site/public/`
- Mobile Frame Shell: `site/public/index.html` (Interactive multi-screen mobile app shell with tab navigation and theme switcher).
- Primary Screen Routes:
  - `splash.html` (Screen 1: Dedicated Flash / Splash Screen)
  - `login.html` (Screen 2: Personal Authentication & Onboarding)
  - `index.html` (Screen 3: Home Dashboard - Remaining balance, daily pace, recent feed)
  - `expenses.html` (Screen 4: Expense History & Search Ledger)
  - `add-expense.html` (Screen 5: Fast Expense Entry / Keypad)
  - `expense-details.html` (Screen 6: Expense Details & Receipt Ledger)
  - `analytics.html` (Screen 7: Analytics & Spending Breakdown)
  - `budget.html` (Screen 8: Budget Planner & Category Limits)
  - `goals.html` (Screen 9: Savings Goals & Milestones)
  - `recurring.html` (Screen 10: Recurring Bills & Subscriptions)
  - `notifications.html` (Screen 11: Notifications & Smart Budget Alerts)
  - `profile.html` (Screen 12: Personal Profile & Settings with Theme Switcher)
  - `about.html` (Screen 13: About App & 5-Step User Instructions Guide)

## 4. Live Sitemap
- [x] `splash.html` - Flash / Splash Screen (SpendMate logo, animated progress bar, personal vault init)
- [x] `login.html` - Personal Authentication & Onboarding (Email/Password, Google SSO, Personal trust badges)
- [x] `index.html` - Home Dashboard (Remaining balance ₹2,340, daily limit ₹78, quick actions, recent feed)
- [x] `expenses.html` - Searchable Expense History (Grouped by Today, Yesterday, This Week)
- [x] `add-expense.html` - Fast Amount Keypad Input & Category Selection (Cash, UPI, Card)
- [x] `expense-details.html` - Expense Details Modal & Receipt Ledger View
- [x] `analytics.html` - Weekly/Monthly Trends, Donut Category Breakdown & Comparison
- [x] `budget.html` - Category Budgets (Food, Transport, Education/Work, Entertainment) with Warning Bars
- [x] `goals.html` - Savings Goals (Headphones, Emergency Fund, Trip) with Progress
- [x] `recurring.html` - Recurring Expenses (Apartment Rent, Meal Subscription, Mobile 5G, Streaming)
- [x] `notifications.html` - Notifications & Budget Alerts ("Food budget 80% used", "Dining due")
- [x] `profile.html` - Personal Profile, Security, & Theme Switcher (Light / Dark / System)
- [x] `about.html` - About App, 5-Step Instructions Guide & Personal Finance Rules

## 5. Offline & Privacy Architecture
- 100% Offline-First operation with local storage persistence.
- Zero ad tracking, encrypted local preferences via `theme.js`.
