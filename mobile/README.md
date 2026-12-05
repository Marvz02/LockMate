# LockMate Mobile (Flutter)

SMCTI Smart Faculty Locker System — faculty-facing Android app.

## Design system (SMCTI Blue & White)

- **Canvas:** 390px · cool-white background · pure white cards · 1px slate borders · no shadows
- **Radii:** 8px cards · 6px buttons
- **Colors:** royal blue primary buttons/active states · deep navy containers & RFID credential card · crimson urgent alerts & lost-ID deactivation · forest green locked/closed status · amber open-door warnings
- **Type:** Outfit (headings) · Geist (body/labels) · Geist Mono tabular-nums (locker IDs, RFID serials, PINs, timestamps)

Fonts live in `assets/fonts/` (OFL) and are declared in `pubspec.yaml`.

## Screens

| # | Route | Screen |
|---|---|---|
| 1 | `/` | Faculty Login |
| 2 | `/register` | Create Faculty Account |
| 3 | `/dashboard` | Faculty Dashboard |
| 4 | `/pin` | PIN Verification & Unlock |
| 5 | `/logs` | Access Logs & Alerts |
| 6 | `/notifications` | Security Notifications |
| 7 | `/card` | RFID Card & Emergency Access |
| 8 | `/report` | Report Locker Problem |
| 9 | `/profile` | Account Information |

## Architecture

```
lib/
├── core/theme/      # Colors, typography, spacing, ThemeData
├── models/          # Faculty, Locker, AccessLogEvent, SecurityAlert, RfidCard
├── providers/       # Provider: Auth, Locker, Logs, Notifications
├── services/        # MockData (static demo data)
├── widgets/         # BrandMark, AppTopBar, AppBottomNav, buttons, fields, keypad…
└── features/        # One folder per screen
```

State: `provider` · Navigation: named routes · Data: **mock only** (Supabase wiring comes later).

## Run

```bash
cd mobile
flutter pub get
flutter run
```

## Verify

```bash
flutter analyze   # 0 issues
flutter test
```

## Mock sign-in

- **Email/ID:** `m.villanueva@smcti.edu.ph` (or `SMCTI-FAC-0412`)
- **Password:** any non-empty value
- **Faculty PIN:** `4821`

## Mock data

- **Faculty:** Prof. Marco Villanueva · Senior High School Dept · `SMCTI-FAC-0412` · RFID `ID-8842` (`ID-8842-SMCTI`)
- **Lockers:** `LKR-001` (Main Building · 1F, locked) · `LKR-002` (Science Building · 1F, open-door alert)
