# CampusCash Design System Specification (DESIGN.md)

## 1. Product & Brand Philosophy
**CampusCash** is a professional, mobile-first student expense management application built for real-world Android / Flutter production.
- **Tagline:** Track. Plan. Save.
- **Tone:** Practical, trustworthy, crystal-clear, friction-free, and disciplined.
- **ANTI-AI DIRECTIVE:** Strictly NO futuristic neon glows, NO purple/blue sci-fi orbs, NO robotic illustrations, and NO holographic glassmorphism. It must look and feel like an authentic, highly rated personal finance app on the Google Play Store.

## 2. Dual-Theme Color Palette

### Light Theme (Default Daylight)
- **Canvas / Background:** `#F8FAFC` (Clean Slate 50)
- **Card / Surface:** `#FFFFFF` (Pure White)
- **Elevated Container:** `#F1F5F9` (Light Slate 100)
- **Hairline Border:** `#E2E8F0` (Slate 200)
- **Primary Brand Accent:** `#0D9488` (Professional Teal) or `#059669` (Forest Emerald)
- **Primary Accent Hover/Active:** `#0F766E` / `#047857`
- **Expense / Alert (Negative):** `#DC2626` (Cardinal Red)
- **Warning State:** `#D97706` (Warm Amber)
- **Positive / Income:** `#16A34A` (Vibrant Green)
- **Text - Primary:** `#0F172A` (Slate 900)
- **Text - Secondary:** `#475569` (Slate 600)
- **Text - Tertiary / Caption:** `#94A3B8` (Slate 400)

### Dark Theme (Midnight Slate)
- **Canvas / Background:** `#0B1120` (Deep Midnight Obsidian)
- **Card / Surface:** `#151E32` (Elevated Slate Container)
- **Elevated Container:** `#1E293B` (Slate 800)
- **Hairline Border:** `rgba(255, 255, 255, 0.08)`
- **Primary Brand Accent:** `#14B8A6` (Luminous Teal) / `#10B981` (Emerald)
- **Expense / Alert (Negative):** `#EF4444` (Vibrant Red)
- **Warning State:** `#F59E0B` (Amber)
- **Positive / Income:** `#22C55E` (Emerald Green)
- **Text - Primary:** `#F8FAFC` (Slate 50)
- **Text - Secondary:** `#94A3B8` (Slate 400)
- **Text - Tertiary / Caption:** `#64748B` (Slate 500)

## 3. Typographic Architecture
- **Font Stack:** Plus Jakarta Sans or Inter for interface copy; JetBrains Mono or Inter Tabular Nums for all financial amounts (₹ Rupee currency figures).
- **Financial Balance (Hero):** 32px - 36px, Bold 700.
- **Section Headers (H2):** 18px - 20px, SemiBold 600.
- **Card Subheaders (H3):** 15px - 16px, Medium 600.
- **Body Text:** 14px, Regular 400 & Medium 500.
- **Micro Labels / Badges:** 11px - 12px, SemiBold 600.
- **Currency Rules:** Always prefix with `₹` (Indian Rupee), formatted with proper commas (e.g., `₹2,340`, `₹6,000`).

## 4. Mobile Component Standards (Flutter-Friendly)
- **Border Radius:** `12px` (Cards), `8px` (Buttons, Inputs, Chips), `9999px` (Status Badges). No excessive jelly pills.
- **Bottom Navigation Bar:** Fixed at bottom with 5 standard tabs (Home, Expenses, Analytics, Budget, Profile), 24px clean outline SVG icons, 11px labels, active indicator dot or colored icon.
- **Cards:** Clean 1px border (`#E2E8F0` or `rgba(255,255,255,0.08)`), soft diffuse shadow (`0 2px 8px rgba(0,0,0,0.04)` in light, `0 4px 16px rgba(0,0,0,0.3)` in dark).
- **Category Chips:** Food (`#F97316`), Transport (`#3B82F6`), College/Books (`#8B5CF6`), Shopping (`#EC4899`), Entertainment (`#F59E0B`), Other (`#64748B`).
- **Touch Targets:** Minimum 44px height for all buttons, list items, and tabs for ergonomic one-hand usage.

## 5. Design System Notes for Stitch Generation
```
DESIGN SYSTEM (REQUIRED FOR STITCH):
- Product: CampusCash - College Student Expense Manager (Mobile Viewport: 390px x 844px).
- Theme: Clean Professional FinTech (Dual Light/Dark Theme ready).
- Color Palette: Primary Teal #0D9488 / Emerald #10B981, Canvas #F8FAFC (or #0B1120 dark), Card #FFFFFF (or #151E32 dark), Red #DC2626 for expenses, Amber #D97706 for budget limits.
- Typography: Plus Jakarta Sans / Inter with tabular figures for Indian Rupee amounts (₹).
- Aesthetic Rules: Authentic, professional Google Play Store productivity application. ZERO futuristic sci-fi/neon/AI elements. Clean 12px rounded cards, outline icons, high readability.
- Navigation: Standard 5-tab Bottom Navigation Bar: Home, Expenses, Analytics, Budget, Profile.
```
