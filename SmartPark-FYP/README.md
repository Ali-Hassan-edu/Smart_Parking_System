<div align="center">

<img src="apps/smartpark/web/icons/Icon-192.png" alt="SmartPark logo" width="96" height="96" />

# SmartPark

### Smart parking management: find a bay, arrive with a pass, park with confidence.

A final-year project that runs a complete parking facility in software: a **driver mobile app**, an **operator console** and an **administrator portal**, all live on one Supabase backend with a digital twin of the yard.

<p>
  <img src="https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white" alt="Flutter 3.41" />
  <img src="https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white" alt="Dart 3.11" />
  <img src="https://img.shields.io/badge/Supabase-Postgres%2017-3ECF8E?logo=supabase&logoColor=white" alt="Supabase Postgres 17" />
  <img src="https://img.shields.io/badge/Riverpod-2-00B4AB" alt="Riverpod 2" />
  <img src="https://img.shields.io/badge/Web-Vercel-000000?logo=vercel&logoColor=white" alt="Deployed on Vercel" />
  <img src="https://img.shields.io/badge/Android-APK-3DDC84?logo=android&logoColor=white" alt="Android APK" />
</p>

<p>
  <a href="#-features">Features</a> •
  <a href="#-screenshots">Screenshots</a> •
  <a href="#-architecture">Architecture</a> •
  <a href="#-getting-started">Getting started</a> •
  <a href="#-deployment">Deployment</a> •
  <a href="#-testing">Testing</a>
</p>

</div>

---

## 📖 Table of contents

- [Overview](#-overview)
- [Features](#-features)
  - [Driver app (mobile)](#-driver-app-mobile)
  - [Operator console (web)](#-operator-console-web)
  - [Administrator portal (web)](#-administrator-portal-web)
- [Screenshots](#-screenshots)
- [How a visit works](#-how-a-visit-works)
- [Architecture](#-architecture)
- [Tech stack](#-tech-stack)
- [Security and roles](#-security-and-roles)
- [Project structure](#-project-structure)
- [Getting started](#-getting-started)
- [Deployment](#-deployment)
- [Testing](#-testing)
- [Performance](#-performance)
- [Notes and limits](#-notes-and-limits)

---

## 🧭 Overview

SmartPark simulates an intelligent parking facility from end to end, without physical hardware. Virtual sensors, a gate barrier and a moving fleet of vehicles are modelled in software, and every change is confirmed by the database before any screen shows it.

| | Role | Platform | What they do |
|:-:|---|---|---|
| 🚗 | **Driver** | Android app (also runs on the web) | Finds a bay, books it, pays from a demo wallet, gets a QR gate pass and a PDF receipt |
| 👮 | **Operator** | Web console | Runs the gate: verifies passes, approves arrivals, handles walk-ins and exits, watches alerts |
| 🔧 | **Administrator** | Web portal | Configures facilities, bays and pricing, runs the digital twin, reviews analytics and exports reports |

> 💡 One Flutter codebase builds all three. On the web, the portal opens straight to the staff sign-in. On a phone, staff accounts are directed to the web portal.

---

## ✨ Features

### 🚗 Driver app (mobile)

| Area | Features |
|---|---|
| 🏠 **Home** | Animated splash and onboarding, live bay counts, quick actions |
| 🔎 **Find parking** | Facility list and details, live parking map with every bay's state, bay details |
| 🚙 **Vehicles** | Add, edit and archive vehicles (car or motorcycle) |
| 📅 **Bookings** | Create and review a booking, pick a preferred bay, cancel within the rules, booking details |
| 🎟️ **Gate pass** | QR ticket for the entry gate, visit map that shows the route to the booked bay |
| ⏱️ **Active session** | Visit details with bay, entry and exit times, checkout with a frozen fee quote |
| 💳 **Demo wallet** | Wallet balance, top-ups and payments (demonstration currency, PKR) |
| 🧾 **Receipts** | Branded PDF receipt, saved or shared from the phone |
| 📈 **Prediction** | Forecast of how busy the facility will be, from recorded history |
| 🕓 **History** | Past visits with fees and receipts |
| 🔔 **Notifications** | Booking, gate and payment updates in real time |
| 👤 **Profile** | Profile, settings, help and support |

Bottom navigation: **Home · Parking · Bookings · Wallet · Profile**

### 👮 Operator console (web)

| Group | Screens |
|---|---|
| 📊 **Overview** | Dashboard with yard overview (free, reserved, occupied, unavailable) and gate operations · Live map |
| 🚦 **Arrivals** | Pending arrivals · Verify ticket (QR scan or code) · Walk-in registration |
| ⏱️ **Sessions** | Active sessions · Entry gate control · Exit check |
| 📡 **Monitoring** | Yard simulator · Sensor alerts · Activity logs |
| 👤 **Account** | Profile and settings |

### 🔧 Administrator portal (web)

| Group | Screens |
|---|---|
| 📊 **Overview** | Dashboard with bay availability and yard preview · Live map |
| 🏗️ **Infrastructure** | Facilities · Floors · Zones · Bays · Drag-and-drop layout editor |
| 🚦 **Operations** | Reservations · Booking calendar · Sessions · Gates · Gate log · Alerts |
| 🧪 **Simulation** | Digital twin · Scenarios · Event log · Offline queue · Twin settings · Virtual sensors |
| 💰 **Finance** | Pricing rules · Transactions · Refunds |
| 📈 **Intelligence** | Analytics · Occupancy forecast · Bay usage · Reports |
| 🔐 **Administration** | Users · Roles · Settings · Audit log · Profile |

**📤 Report exports.** Bay usage and operations reports export to a branded **PDF** (cover band, KPI cards, paged tables with totals, page numbers) and a formatted **Excel** workbook (title banners, aligned columns, real numbers with formats such as `PKR #,##0.00`, `0.0%` and hours).

**🎮 Digital twin.** The simulation drives vehicles through the entry gate, along the lane to their bay and out through the exit. Every state on the map comes from a confirmed database event, not an animation guess.

---

## 📸 Screenshots

<table>
  <tr>
    <td align="center"><b>Admin dashboard</b></td>
    <td align="center"><b>Digital twin</b></td>
  </tr>
  <tr>
    <td><img src="screenshots/admin-dashboard.jpg" alt="Administrator dashboard with bay availability and yard preview" /></td>
    <td><img src="screenshots/admin-digital-twin.jpg" alt="Digital twin with simulation controls and yard map" /></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><b>Bay usage with PDF and Excel export</b></td>
  </tr>
  <tr>
    <td colspan="2" align="center"><img src="screenshots/admin-bay-usage.jpg" alt="Bay usage report with utilisation, visits, revenue and busy hours" width="70%" /></td>
  </tr>
</table>

---

## 🔄 How a visit works

```mermaid
sequenceDiagram
    autonumber
    actor D as 🚗 Driver app
    participant S as 🗄️ Supabase
    actor O as 👮 Operator
    participant Y as 🅿️ Yard (twin)

    D->>S: create_booking (bay, vehicle, time window)
    S-->>D: Booking + QR gate pass
    D->>O: Presents QR at the entry gate
    O->>S: authorize_entry (or auto-approve)
    S-->>Y: Gate opens, vehicle drives to the bay
    Y->>S: process_sensor_event (bay occupied)
    S-->>D: Parking session starts
    D->>S: quote_checkout → pay_parking_session (demo wallet)
    O->>S: authorize_exit (payment required)
    Y->>S: Bay empty → complete_parking_session
    S-->>D: PDF receipt
```

⏰ Bookings that never arrive are released by a scheduled job (`expire_no_shows`, every minute).

---

## 🧱 Architecture

```mermaid
flowchart LR
    subgraph Clients["📱 Flutter (one codebase)"]
        A["🚗 Driver app<br/>Android"]
        B["👮 Operator console<br/>Web"]
        C["🔧 Admin portal<br/>Web"]
    end

    subgraph Supabase["🗄️ Supabase"]
        Auth["🔐 Auth"]
        DB[("🐘 Postgres 17<br/>RLS + RPC functions")]
        RT["⚡ Realtime"]
        Cron["⏰ pg_cron"]
    end

    V["▲ Vercel<br/>static web hosting"]

    A & B & C -->|"sign in"| Auth
    A & B & C -->|"queries and RPCs"| DB
    RT -->|"live changes"| A & B & C
    DB --> RT
    Cron -->|"expire no-shows"| DB
    V -.->|"serves"| B & C
```

- **Server-side rules.** Every change goes through a Postgres function that checks the caller's role first. The app never decides what a user may do.
- **Live by default.** Each client subscribes to Realtime on bays, bookings, sessions, sensors, wallets, notifications, alerts, gate events and entry requests, and refreshes only the screens that need it.
- **Feature-first Flutter.** Each feature folder holds its own `data`, `domain` and `presentation` layers, with Riverpod for state and go_router for role-aware routing.

---

## 🧰 Tech stack

| Layer | Technology |
|---|---|
| 📱 App framework | Flutter 3.41 · Dart 3.11 |
| 🧠 State | flutter_riverpod 2 |
| 🧭 Routing | go_router 17 with role guards |
| 🗄️ Backend | Supabase: Auth, Postgres 17, Realtime, pg_cron |
| 📊 Charts | fl_chart |
| 📷 QR | qr_flutter (pass) · mobile_scanner (verify) |
| 📄 Exports | pdf · printing · excel |
| 🌐 Web hosting | Vercel (static build) |

---

## 🔐 Security and roles

| Role | Where they sign in | What they can reach |
|---|---|---|
| 🚗 Driver | Mobile app (or web driver sign-in) | Their own vehicles, bookings, sessions, wallet and receipts |
| 👮 Operator | Web staff sign-in | Gate and yard operations for the facilities assigned to them |
| 🔧 Administrator | Web staff sign-in | Everything, including configuration, finance and user roles |

- 🛡️ **Row Level Security** is enabled on every public table. Anonymous visitors can read only public facility, bay, gate and pricing data.
- ✅ **Checked functions.** `create_booking`, `cancel_booking`, `authorize_entry`, `authorize_exit`, `pay_parking_session`, `add_demo_funds` and the other state-changing functions verify the signed-in user and role before they write.
- 🚫 **No self-promotion.** New sign-ups always start as drivers; the profile trigger ignores any role sent by the client.
- 📅 **No double booking.** Overlapping bookings are blocked by a Postgres exclusion constraint on the time range.
- 💳 **One charge only.** Checkout freezes the fee for 10 minutes, the wallet is debited once, and exit requires that payment.

---

## 📁 Project structure

```text
SmartPark-FYP/
├── apps/smartpark/            📱 Flutter app (driver app + web portals)
│   ├── lib/
│   │   ├── app/               App bootstrap, router, providers
│   │   ├── core/              Routing, Supabase gateway and live sync, theme, utilities
│   │   ├── features/          One folder per feature (bookings, gate_control, simulation, …)
│   │   └── shared/            Shared widgets, navigation, layouts, report exports
│   ├── test/                  Unit and widget tests
│   ├── integration_test/      Device tests
│   ├── web/                   Web shell, loader, icons
│   └── android/               Android project and launcher icons
├── supabase/
│   ├── migrations/            Schema, functions, policies, seed and cron (SQL)
│   └── tests/                 SQL scenario tests
├── scripts/                   Setup, run and build scripts (incl. vercel_build.sh)
├── documentation/             Architecture, database, API and testing notes
├── screenshots/               Images used in this README
└── vercel.json                Vercel build and caching settings
```

---

## 🚀 Getting started

### ✅ Prerequisites

- 🐦 [Flutter](https://docs.flutter.dev/get-started/install) **3.41** (stable)
- 🗄️ A [Supabase](https://supabase.com) project
- 📱 An Android phone or emulator (for the driver app)

### 1️⃣ Set up the database

Apply the SQL files in `supabase/migrations/` to your Supabase project in filename order. They create the schema, functions, policies, the **SmartPark Central** demonstration facility and the no-show cron job.

### 2️⃣ Configure the app

```powershell
cd apps/smartpark
copy dart_defines.example.json dart_defines.json
```

Fill in your project's values:

```json
{
  "SUPABASE_URL": "https://<your-project>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "<your publishable key>"
}
```

> 🔑 `dart_defines.json` is git-ignored. The publishable key is designed to be public; access is enforced by Row Level Security.

### 3️⃣ Run it

```powershell
flutter pub get
```

```powershell
# 🚗 Driver app on a connected Android phone
flutter run --dart-define-from-file=dart_defines.json
```

```powershell
# 🌐 Web portals in Chrome
flutter run -d chrome --dart-define-from-file=dart_defines.json
```

### 4️⃣ Create accounts

Sign up in the app; every new account is a driver. To make staff accounts, promote them from the Supabase SQL editor:

```sql
update public.profiles set role = 'operator'      where email = 'operator@example.com';
update public.profiles set role = 'administrator' where email = 'admin@example.com';

-- Give an operator access to the demonstration facility
insert into public.user_facility_access (user_id, facility_id)
select id, '11111111-1111-4111-8111-111111111111'
from public.profiles
where email = 'operator@example.com';
```

---

## 🌍 Deployment

### ▲ Web portals on Vercel

The repository includes everything Vercel needs: [`vercel.json`](vercel.json) runs [`scripts/vercel_build.sh`](scripts/vercel_build.sh), which installs Flutter and builds the portal.

1. Import the repository in Vercel. If the app sits in a subfolder of your repo, set **Root Directory** to that folder.
2. Add **Environment Variables**: `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`.
3. Deploy. The first build takes a few minutes while Flutter downloads.
4. In Supabase, go to **Authentication → URL Configuration** and set the **Site URL** and **Redirect URLs** to your Vercel address.

### 📱 Android APK

```powershell
cd apps/smartpark
flutter build apk --release --dart-define-from-file=dart_defines.json
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Install it on a connected phone with `flutter install --release`, or share the file directly.

---

## 🧪 Testing

```powershell
cd apps/smartpark
flutter analyze
flutter test
```

| Suite | Covers |
|---|---|
| 🧩 Unit tests | Booking creation, duplicate-charge protection, bay separation, currency and validators, receipt PDF, forecasts, simulation engine, clock, scenarios, event replay and exit routing |
| 🖼️ Widget tests | Sign-in, driver home and payments, multiple bays, map prediction, admin and operator dashboards, role layouts |
| 📱 Integration tests | Authentication, booking, parking lifecycle, QR validation, simulated payment, sensor failure, offline sync and role navigation (`integration_test/`) |
| 🗄️ SQL tests | Booking-to-yard flow and multi-bay scenarios (`supabase/tests/`) |

---

## ⚡ Performance

- ⏳ **Instant loader.** The web shell shows a branded loading screen within a fraction of a second while the app downloads.
- 📦 **Code on demand.** PDF, Excel and printing code (about 750 KB) loads only when someone exports.
- 🖼️ **Light images.** The facility photo ships as a 237 KB JPEG.
- 🔌 **Early connections.** The page preconnects to the graphics, font and Supabase hosts.
- 🗃️ **Smart caching.** Staff pages reuse fresh data for up to 45 seconds, and any change or live event invalidates it. Static files are cached by the browser, while app code is always revalidated.

---

## 📝 Notes and limits

- 💳 The wallet is a **demonstration wallet**. No real money moves, and receipts are not tax invoices.
- 📡 Sensors, the gate barrier and vehicles are **simulated**; no hardware is required.
- 🧱 The Node.js API in `backend/` is an early-phase scaffold and is **not used**; Supabase is the single source of truth.

<div align="center">

---

Made with 💙 as a Final Year Project · **SmartPark**

</div>
