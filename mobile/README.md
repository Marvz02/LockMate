# LockMate Mobile (Flutter)

SMCTI Smart Faculty Locker System — faculty-facing Android app.

## Design system (Navy · Electric Blue · White)

- **Canvas:** 412×915 · cool-gray background · white cards · 1px slate borders · soft navy-tinted shadows
- **Radii:** 16px cards · 12px buttons · pill filter chips
- **Colors:** electric blue `#1E7BFF` primary actions & active states · deep navy hero surfaces, glass headers & RFID credential card · emerald success/locked · sky info · amber open-door warnings · crimson urgent alerts
- **Glass:** `GlassHeader` — translucent sticky header with 18px backdrop blur (navy variant for login/register)
- **Type:** Manrope (headings) · Inter (body/labels) · JetBrains Mono (locker IDs, RFID serials, PINs, timestamps)

Fonts live in `assets/fonts/` (OFL) and are declared in `pubspec.yaml`.

## Shell & screens

Bottom navigation shell (`AppShell` + `IndexedStack`, 5 tabs): **Home · Lockers · PIN · Alerts · Account**.
Sub-screens (`/logs`, `/card`, `/report`, `/register`) are pushed on top; `/` uses `pushNamedAndRemoveUntil`.

| # | Route | Screen |
|---|---|---|
| 1 | `/` | Faculty Login (ID & PIN / RFID switcher, demo fill) |
| 2 | `/register` | Create Faculty Account (6-digit PIN setup) |
| 3 | `/dashboard` | Faculty Home (hero locker toggle, weekly access chart, alerts, activity) |
| 4 | `/lockers` | Locker Management (search, filter pills, lock toggles, detail sheet) |
| 5 | `/pin` | PIN Verification & Unlock (6-digit keypad) |
| 6 | `/notifications` | Security Notifications (resolve + undo, mark read) |
| 7 | `/logs` | Access Logs (timeline, All/RFID/PIN/Alerts filters, detail sheet) |
| 8 | `/card` | RFID Card & Emergency Access |
| 9 | `/report` | Report Locker Problem (ticket submission) |
| 10 | `/profile` | Account Information (profile, quick links, sign out) |

## Architecture

```
lib/
├── core/theme/      # Colors, typography, spacing, ThemeData
├── models/          # Faculty, Locker, AccessLogEvent, SecurityAlert, RfidCard
├── providers/       # Provider: Auth, Locker, Logs, Notifications
├── services/        # MockData (static demo data)
├── widgets/         # GlassHeader, AppBottomNav, toast, keypad, chart, fields…
├── features/
│   └── shell/       # AppShell + ShellController (tab navigation)
└── features/        # One folder per screen
```

State: `provider` · Navigation: named routes into the tab shell · Data: **mock only** (Supabase wiring comes later).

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

- **Email/ID:** `e.reyes@smcti.edu.ph` (or `SMCTI-FAC-0412`)
- **Faculty PIN:** `482109` (6 digits)
- Or tap **Need help? → Fill Demo Credentials**

## Mock data

- **Faculty:** Dr. Elena Reyes · College of Computing · `SMCTI-FAC-0412` · RFID `ID-8842`
- **Primary locker:** `LKR-014` (6 lockers total, assigned faculty per locker)
- **Access log:** 7 events (RFID / PIN / door sensor) · **Alerts:** 5 (door ajar, failed PIN, firmware, RFID renewal)
