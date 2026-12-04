# 🛡️ Serviko Admin — Operations & Moderation Console

[![Flutter](https://img.shields.io/badge/Flutter-Web-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/State-Riverpod-00A8E8)](https://riverpod.dev)
[![Firebase Hosting](https://img.shields.io/badge/Hosting-Firebase%20SPA-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Live Demo](https://img.shields.io/badge/Live%20Demo-serviko--admin.web.app-6C3CE1?logo=googlechrome&logoColor=white)](https://serviko-admin.web.app/)

The **Serviko Admin Console** is a Flutter Web administration portal for managing core platform operations in the Serviko ecosystem. It provides administrators with real-time platform metrics, provider onboarding verification and approval workflows, service category management, and provider category request moderation.

---

## 📑 Table of Contents
1. [Admin Dashboard Demo](#admin-dashboard-demo)
2. [Architectural Overview](#-architectural-overview)
3. [Project Structure](#-project-structure)
4. [Demo Video Walkthrough](#-demo-video-walkthrough)
5. [Visual Walkthrough & Gallery](#-visual-walkthrough--gallery)
   * [1. Authentication & Executive Dashboard](#1-authentication--executive-dashboard)
   * [2. Provider Verification & Details](#2-provider-verification--details)
   * [3. Categories & Category Requests](#3-categories--category-requests)
6. [Key Features](#-key-features)
7. [Tech Stack & Dependencies](#-tech-stack--dependencies)
8. [Getting Started & Deployment](#-getting-started--deployment)

---

## Admin Dashboard Demo

> **Portfolio Notice:** Serviko Admin is currently deployed and configured as a **portfolio demonstration** to showcase Flutter Web UI, Clean Architecture, Riverpod state management, and GoRouter navigation. **The current demo authentication is not intended for production use.**

### How to Access & Sign In
1. Open the hosted demo at **[https://serviko-admin.web.app/](https://serviko-admin.web.app/)** (or run locally with `flutter run -d chrome`).
2. On the **Admin Sign In** screen, click **"Fill Demo Credentials"** to populate the public demo credentials:
   - **Demo Email:** `admin@serviko.com`
   - **Demo Password:** `admin123`
   *(These are public, demo-only credentials—never real administrator credentials.)*
3. Click **"Sign In to Demo"** to enter the dashboard. Clicking **Fill Demo Credentials** only populates the fields and never auto-submits or bypasses the login action.
4. By default, **"Remember me"** persists the local demo session for 24 hours in `SharedPreferences`. Unchecking it keeps the session in memory only. Logging out clears all stored demo session data.

### Available Features in Demo Mode
All screens operate on **isolated, fictional in-memory sample data** (`@example.demo` emails, placeholder phone numbers, and `demo://` document links) so no real user or provider data is ever exposed:
- **Executive Dashboard:** KPI stat cards, recent provider applications table, and pending category requests summary.
- **Providers Directory & Details:** Searchable, filterable, paginated provider list, full profile view, weekly availability schedule, and interactive `flutter_map` service area map.
- **Service Categories:** Search, active/inactive status filtering, stats strip, and local drag-and-drop grid reordering.
- **Category Requests:** Status tabs (`All`, `Pending`, `Approved`, `Declined`) and detailed request inspection modal.

### Restricted Operations in Demo Mode
To protect the demo environment and keep sample data consistent, all destructive and privileged administrative actions are **disabled in Demo Mode** with clear UI notices:
- Creating, editing, deleting, or toggling the status of service categories
- Approving, rejecting, blocking, or unblocking provider applications
- Approving or declining provider category requests
- Exporting provider data or opening external verification documents

### Local Live Backend Mode (Development Only)
By default, `USE_DEMO_MODE` is `true` and `ADMIN_API_KEY` is empty (`''`) so public/deployed builds contain **no backend keys** and stay in isolated Demo Mode. To connect locally against your FastAPI backend during development or a local screen-shared interview:

```bash
flutter run -d chrome --web-port=8080 --dart-define=USE_DEMO_MODE=false --dart-define=ADMIN_API_KEY=your_backend_key
```

*(Pass `--web-port=8080` to match the backend's default `CORS_ORIGINS`, and optionally `--dart-define=BASE_URL=http://localhost:8000` if targeting a local FastAPI instance.)*

> **Warning:** Never deploy a `flutter build web` bundle compiled with `--dart-define=ADMIN_API_KEY=...` to public hosting, as compile-time defines are embedded in client JavaScript.

### Security Limitations & Production Roadmap
- **Client-Side Demo Auth:** Local credential validation and `SharedPreferences` session state only gate the demo UI; they do **not** authenticate against a backend server.
- **No Client-Side Secrets:** The Flutter client does **not** embed `ADMIN_API_KEY` or send `X-Admin-Key` headers (any secret compiled into a Flutter Web bundle can be extracted from browser assets).
- **Required Backend Changes Before Production:**
  1. Replace the static `X-Admin-Key` header check (`require_admin`) in `serviko_backend` with **Firebase Authentication ID token verification** paired with server-side administrator role verification (e.g., Firebase custom claims `role == "admin"` or a database `UserRole.ADMIN` lookup).
  2. Sign in real administrators via Firebase Auth in `serviko_admin` and attach `Authorization: Bearer <idToken>` dynamically per request.
  3. Add server-side audit logging, strict CORS origins, and rate limiting on admin endpoints.

---

## 🏛 Architectural Overview

Serviko Admin follows **Clean Architecture** paired with **Riverpod** state management and **GoRouter** (`ShellRoute`) for persistent sidebar navigation:

```mermaid
flowchart TD
    subgraph UI ["Presentation Layer (Flutter Web)"]
        A["Screens & Widgets (DashboardLayout Shell)"] -->|Watches / Reads| B["Riverpod Providers"]
    end

    subgraph Domain ["Domain Layer"]
        B -->|Executes| C["UseCases / Repositories"]
        C -->|Invokes| D["Repository Interfaces"]
    end

    subgraph Data ["Data & Demo Layer"]
        D -->|Demo Mode| H[("Isolated In-Memory Demo Repositories")]
        D -->|Remote Mode| E["Remote DataSources (Dio)"]
        E -->|REST API| F[("FastAPI Backend")]
        B -->|Demo Session + 24h TTL| G[("SharedPreferences")]
    end
```

- **Shell Navigation**: `GoRouter` wraps authenticated routes (`/dashboard`, `/providers`, `/providers/:id`, `/categories`, `/category-requests`) inside a persistent `DashboardLayout` sidebar shell with automatic `/login` redirection via `RouterTransitionNotifier`.
- **Centralized Error Mapping**: `ApiClient` (`Dio`) maps HTTP/network errors into user-friendly messages without embedding hardcoded admin keys or client-side secrets.

---

## 📂 Project Structure

```text
serviko_admin/
├── app_screenshots/                 # Admin Web console screen captures
├── assets/
│   ├── animations/                  # Lottie animations
│   └── images/                      # Brand assets & illustrations
├── lib/
│   ├── core/
│   │   ├── config/                  # Demo mode & compile-time configuration
│   │   ├── constants/               # Colors & layout sizes
│   │   ├── error/                   # Failure & demo restriction exceptions
│   │   ├── network/                 # Dio ApiClient, endpoints & pagination meta
│   │   ├── router/                  # GoRouter config, ShellRoute & auth redirect
│   │   ├── theme/                   # AppTheme & typography
│   │   ├── usecases/                # Base UseCase contract
│   │   ├── utils/                   # Address resolver, date/time utils, icon mapper
│   │   └── widgets/                 # Shared form fields, checkboxes & demo banners
│   ├── features/
│   │   ├── auth/                    # Demo sign-in & 24h session persistence
│   │   ├── dashboard/               # KPI overview, recent applications & pending requests
│   │   ├── providers/               # Provider directory, filtering, verification & demo repository
│   │   ├── categories/              # Service category CRUD, reordering & demo repository
│   │   └── category_requests/       # Provider category request moderation & demo repository
│   └── main.dart                    # ProviderScope & ServikoAdminApp entry point
├── firebase.json                    # Firebase Hosting SPA configuration (build/web)
└── pubspec.yaml                     # Dependencies & asset configuration
```

Each feature is structured into Clean Architecture layers: `data/` (`datasources`, `models`, `repositories`), `domain/` (`entities`, `repositories`, `usecases`), and `presentation/` (`providers`, `screens`, `widgets`).

---

## 🎥 Demo Video Walkthrough

Jump straight to the **Admin Panel Walkthrough** (`03:44`) in the complete Serviko platform demo:

[![Serviko Admin Panel Walkthrough](https://img.youtube.com/vi/KR5Pm5QVWug/maxresdefault.jpg)](https://www.youtube.com/watch?v=KR5Pm5QVWug&t=224s)

| Timestamp | Section |
| :---: | :--- |
| [03:44](https://www.youtube.com/watch?v=KR5Pm5QVWug&t=224s) | **Admin Panel Walkthrough** (Direct Jump) |
| [00:00](https://www.youtube.com/watch?v=KR5Pm5QVWug&t=0s) | Full Platform Walkthrough (Customer & Provider App) |

---

## 📸 Visual Walkthrough & Gallery

### 1. Authentication & Executive Dashboard
<table>
  <tr>
    <td align="center"><b>Admin Sign In</b></td>
    <td align="center"><b>Executive Dashboard</b></td>
  </tr>
  <tr>
    <td><img src="app_screenshots/sign_in.png" width="460" alt="Admin Sign In" /></td>
    <td><img src="app_screenshots/dashboard.png" width="460" alt="Executive Dashboard" /></td>
  </tr>
</table>

### 2. Provider Verification & Details
<table>
  <tr>
    <td align="center"><b>Providers Directory</b></td>
    <td align="center"><b>Logout Confirmation Modal</b></td>
  </tr>
  <tr>
    <td><img src="app_screenshots/providers_screen.png" width="460" alt="Providers Directory" /></td>
    <td><img src="app_screenshots/logout_popup.png" width="460" alt="Logout Confirmation Modal" /></td>
  </tr>
  <tr>
    <td align="center"><b>Provider Details (Documents & Availability)</b></td>
    <td align="center"><b>Provider Details (Service Area Map & History)</b></td>
  </tr>
  <tr>
    <td><img src="app_screenshots/provider_details_screen_topview.png" width="460" alt="Provider Details Top View" /></td>
    <td><img src="app_screenshots/provider_details_screen_bottomview.png" width="460" alt="Provider Details Bottom View" /></td>
  </tr>
</table>

### 3. Categories & Category Requests
<table>
  <tr>
    <td align="center"><b>Service Categories Management</b></td>
    <td align="center"><b>Category Requests Moderation</b></td>
  </tr>
  <tr>
    <td><img src="app_screenshots/categories_screen.png" width="460" alt="Categories Screen" /></td>
    <td><img src="app_screenshots/category_requests.png" width="460" alt="Category Requests Screen" /></td>
  </tr>
</table>

---

## ⚡ Key Features

### 📊 Executive Dashboard
* Live summary KPI cards: **Active Providers**, **Pending Approvals**, **Total Categories**, and **Category Requests**
* Recent provider applications table with quick `VIEW` navigation
* Pending category requests summary panel

### 🧑‍🔧 Provider Management & Verification
* Searchable, paginated provider directory with status tabs (`All Providers`, `Pending Approval`, `Approved`, `Rejected`, `Blocked`) and data export
* Detailed provider review screen featuring:
  * Professional bio, experience, contact details, and offered categories with hourly rates
  * Submitted verification documents (**Government ID** & **Professional Certificate**) with document viewer links
  * Weekly availability schedule
  * Interactive **Service Area** map (`flutter_map`) displaying location and coverage radius
  * Application history timeline and one-click **Approve / Reject** actions

### 🗂️ Category Management
* KPI summary strip (**Total Categories**, **Active Status**, **Inactive Status**)
* Search, status filtering (`All`, `Active`, `Inactive`), and drag-and-drop grid reordering (`flutter_reorderable_grid_view`)
* Create, edit, delete, and toggle active status of service categories with custom icons and colors

### 📋 Category Request Moderation
* Filterable request queue (`All`, `Pending`, `Approved`, `Declined`)
* Review provider-submitted category suggestions with descriptions and approval/decline actions

### 🔐 Portfolio Demo Authentication
* Demo-only email/password login with one-click **Fill Demo Credentials**, inline validation/error states, and 24-hour local session expiration via `SharedPreferences`
* Protected routes via `GoRouter` redirect guards, isolated sample data in Demo Mode, and confirmation modal on logout

---

## 🛠 Tech Stack & Dependencies

| Layer | Technologies |
| :--- | :--- |
| **Framework** | [Flutter Web](https://flutter.dev) & [Dart](https://dart.dev) (`^3.11.4`) |
| **State Management** | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) |
| **Routing** | [go_router](https://pub.dev/packages/go_router) |
| **Networking** | [dio](https://pub.dev/packages/dio) (FastAPI REST Backend) |
| **Maps** | [flutter_map](https://pub.dev/packages/flutter_map) & [latlong2](https://pub.dev/packages/latlong2) |
| **UI & Typography** | [google_fonts](https://pub.dev/packages/google_fonts), [lottie](https://pub.dev/packages/lottie), [flutter_reorderable_grid_view](https://pub.dev/packages/flutter_reorderable_grid_view) |
| **Storage & Utilities** | [shared_preferences](https://pub.dev/packages/shared_preferences), [url_launcher](https://pub.dev/packages/url_launcher) |
| **Hosting** | [Firebase Hosting](https://firebase.google.com) (`firebase.json`) |

---

## 🚀 Getting Started & Deployment

### Prerequisites
* **Flutter SDK** (with Dart `^3.11.4` and web support enabled)
* **Firebase CLI** (for deploying to Firebase Hosting)

### Run Locally

```bash
cd serviko_admin
flutter pub get
flutter run -d chrome
```

### Build & Deploy to Firebase Hosting

```bash
flutter build web --release
firebase deploy --only hosting
```
