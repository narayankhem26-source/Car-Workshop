<div align="center">

# SmartFactory MES — Manufacturing Execution System

**Enterprise-grade SCADA-inspired Manufacturing Execution System built with PHP 8.2 (PDO), MariaDB, HTML5, CSS3, and Vanilla JavaScript.**

[![SmartFactory MES CI](https://github.com/narayankhem26-source/Car-Workshop/actions/workflows/ci.yml/badge.svg)](https://github.com/narayankhem26-source/Car-Workshop/actions/workflows/ci.yml)
![PHP](https://img.shields.io/badge/PHP-8.2%2B-777BB4?style=for-the-badge&logo=php&logoColor=white)
![MariaDB](https://img.shields.io/badge/MariaDB-10.4%2B-003545?style=for-the-badge&logo=mariadb&logoColor=white)
![PDO](https://img.shields.io/badge/Database-PDO%20Prepared%20Statements-3295FF?style=for-the-badge)
![XAMPP](https://img.shields.io/badge/Server-XAMPP%20Ready-FB7A24?style=for-the-badge&logo=xampp&logoColor=white)
![Zero Dependencies](https://img.shields.io/badge/Frontend-HTML5%20%7C%20CSS3%20%7C%20Vanilla%20JS-42D392?style=for-the-badge)

</div>

<p align="center">
  <img src="docs/screenshots/dashboard.png" alt="SmartFactory MES — Live SCADA Operations Dashboard" width="100%">
</p>

## Table of Contents

- [Overview](#overview)
- [Visual Showcase](#visual-showcase)
- [Core Modules & Features](#core-modules--features)
- [Role-Based Access Control (RBAC)](#role-based-access-control-rbac)
- [Database Architecture](#database-architecture-smartfactory_mes)
- [Security Controls](#security-controls)
- [Quick Start (XAMPP)](#quick-start-xampp)
- [Project Structure](#project-structure)
- [Automated CI & Verification](#automated-ci--verification)
- [Documentation Guides](#documentation-guides)

---

## Overview

**SmartFactory MES** digitizes shop-floor manufacturing operations in a single responsive web console—tracking equipment readiness, scheduling work orders, recording transactional shift production, managing machine downtime, and generating SQL-aggregated reports with CSV export.

It runs locally on **XAMPP** with **zero external frameworks, CDNs, or paid services**.

---

## Visual Showcase

| 3D Split-Panel Industrial Login | Work Orders & Progress Tracking |
| :---: | :---: |
| ![SmartFactory MES Login](docs/screenshots/login.png) | ![SmartFactory MES Work Orders](docs/screenshots/work-orders.png) |

| SQL-Aggregated Reports & CSV Export |
| :---: |
| ![SmartFactory MES Reports & Analytics](docs/screenshots/reports.png) |

---

## Core Modules & Features

- **3D-Inspired SCADA Dashboard (`smartfactory/dashboard/index.php`)**:
  - 6-in-one-line 3D KPI cards (Overall Production, Active/Running Machines, Completed Work Orders, Rejected Production, Under Maintenance, Active Downtime) powered 100% by live SQL aggregates.
  - Interactive offline-safe SVG **Production Trend** area chart (with hover tooltips), **Machine Status** donut gauge, **Machine Performance** bars, and live plant clock.
  - Built-in **Dark Mode & Light Mode** switcher (`localStorage`-persisted with zero flash on reload) and full responsive mobile drawer navigation.
- **Machine Management (`smartfactory/machines/`)**: Full CRUD, search & status filtering, inline quick status switcher, and foreign-key protected deletion.
- **Work Order Management (`smartfactory/work_orders/`)**: Auto-generated unique order numbers (`WO-YYYYMMDD-XXXX`), machine & operator assignment, live completion progress bars, rejected unit tracking, and strict `completed_quantity <= quantity` validation.
- **Transactional Production Tracking (`smartfactory/production/`)**: Atomic InnoDB transactions (`beginTransaction()` + `SELECT ... FOR UPDATE`) that log produced/rejected quantities, update work order progress, auto-complete finished orders, block over-limit entries, and stop duplicate submissions with one-time nonces.
- **Downtime Management (`smartfactory/downtime/`)**: Log active or historical breakdowns, automatically switch machines to `Maintenance`, resolve incidents with automatic duration calculation, and restore machines to `Active`.
- **Reports & CSV Export (`smartfactory/reports/`)**: 7 SQL-aggregated reports (Daily, Weekly, Monthly Production, Rejected Products, Machine Performance, Downtime History, Work Order Completion) with live bar charts, date-range filtering, and formula-injection-safe CSV export.
- **Role-Based User Management (`smartfactory/users/`)**: Admin user directory, bcrypt password hashing, role assignment (`Admin`, `Supervisor`, `Operator`), and safe deletion (blocks self-deletion and deleting the last Admin).

---

## Role-Based Access Control (RBAC)

| Module / Action | Admin | Supervisor | Operator |
|---|:---:|:---:|:---:|
| Operations Dashboard | ✅ | ✅ | ✅ |
| View Machines & Work Orders | ✅ | ✅ | ✅ |
| Create / Edit / Delete Machines | ✅ | ✅ | ❌ |
| Create / Edit / Delete Work Orders | ✅ | ✅ | ❌ |
| Log Production & View History | ✅ | ✅ | ✅ |
| Report & Resolve Downtime | ✅ | ✅ | ✅ |
| Reports & CSV Export | ✅ | ✅ | ❌ |
| User Management | ✅ | ❌ | ❌ |

---

## Database Architecture (`smartfactory_mes`)

5 normalized InnoDB tables connected by **6 foreign-key constraints** (`smartfactory/database/schema.sql`):

```mermaid
erDiagram
    USERS ||--o{ WORK_ORDERS : "assigned_operator (SET NULL)"
    USERS ||--o{ PRODUCTION_LOGS : "recorded_by (SET NULL)"
    USERS ||--o{ DOWNTIME_LOGS : "recorded_by (SET NULL)"
    MACHINES ||--o{ WORK_ORDERS : "machine_id (RESTRICT)"
    MACHINES ||--o{ DOWNTIME_LOGS : "machine_id (RESTRICT)"
    WORK_ORDERS ||--o{ PRODUCTION_LOGS : "work_order_id (CASCADE)"

    USERS {
        int id PK
        varchar name
        varchar email UK
        varchar password
        enum role
        timestamp created_at
    }
    MACHINES {
        int id PK
        varchar machine_name
        varchar machine_code UK
        varchar machine_type
        enum status
        varchar location
        timestamp created_at
    }
    WORK_ORDERS {
        int id PK
        varchar order_number UK
        varchar product_name
        int quantity
        int completed_quantity
        int machine_id FK
        int assigned_operator FK
        enum priority
        enum status
        date start_date
        date due_date
    }
    PRODUCTION_LOGS {
        int id PK
        int work_order_id FK
        int produced_quantity
        int rejected_quantity
        text notes
        int recorded_by FK
        timestamp created_at
    }
    DOWNTIME_LOGS {
        int id PK
        int machine_id FK
        varchar reason
        text description
        datetime start_time
        datetime end_time
        enum status
        int recorded_by FK
    }
```

---

## Security Controls

| Layer | Implementation |
|---|---|
| **SQL Injection Prevention** | 100% PDO prepared statements (`PDO::ATTR_EMULATE_PREPARES => false`) |
| **Password Security** | `password_hash(..., PASSWORD_DEFAULT)` (bcrypt) & `password_verify()` |
| **Session Security** | `httponly`, `samesite=Lax`, `use_strict_mode=1`, `session_regenerate_id(true)`, 30-min idle timeout, `session_destroy()` + cookie expiry on logout |
| **CSRF Protection** | Cryptographic per-session tokens (`random_bytes(32)`) verified via `hash_equals()`; missing/invalid tokens return `HTTP 403` |
| **Brute-Force Protection** | 60-second lockout after 5 consecutive failed login attempts |
| **XSS & Header Hardening** | Output escaped via `e()` (`htmlspecialchars`), `Content-Security-Policy`, `X-Frame-Options: SAMEORIGIN`, `X-Content-Type-Options: nosniff`, `Permissions-Policy`, `Cache-Control: no-store` |
| **Server-Side RBAC** | `require_login()` and `require_role()` enforced on every route and CSV export |
| **Setup Protection** | `setup.php` automatically locks (`HTTP 403`) once an Admin account exists |

---

## Quick Start (XAMPP)

1. **Clone the repository** and copy `smartfactory/` into your XAMPP web root:
   ```bash
   git clone https://github.com/narayankhem26-source/Car-Workshop.git
   ```
   Copy `Car-Workshop/smartfactory/` to:
   ```text
   C:\xampp\htdocs\smartfactory\
   ```
2. Open **XAMPP Control Panel** and start **Apache** and **MySQL (MariaDB)**.
3. **Initialize the database** (choose either option):
   - **Option A (Automatic):** Open `http://localhost/smartfactory/setup.php` in your browser.
   - **Option B (phpMyAdmin):** Import `smartfactory/database/schema.sql`, then `smartfactory/database/seed.sql`.
4. **Launch the app:**
   ```text
   http://localhost/smartfactory/
   ```

### Demo Login Accounts

| Role | Email | Password | Access Level |
|---|---|---|---|
| **Admin** | `admin@smartfactory.local` | `Admin@123` | Full system access including User Management |
| **Supervisor** | `supervisor@smartfactory.local` | `Super@123` | Machines, Work Orders, Production, Downtime, Reports & CSV |
| **Operator** | `operator@smartfactory.local` | `Oper@123` | Dashboard, View Machines/Orders, Log Production, Report/Resolve Downtime |

---

## Project Structure

```text
smartfactory/
├── index.php                       # Entry redirect (Dashboard or Login)
├── setup.php                       # One-click DB + hashed admin initializer (auto-locks)
├── config/
│   └── database.php                # Shared PDO connection & dynamic BASE_URL
├── database/
│   ├── schema.sql                  # 5 InnoDB tables & 6 foreign keys
│   └── seed.sql                    # Sample factory data & bcrypt demo accounts
├── includes/
│   ├── auth.php                    # Sessions, RBAC, idle timeout, security headers
│   ├── functions.php               # Escaping, CSRF, flash messages, order # generator
│   ├── header.php                  # Topbar, breadcrumbs, live clock, theme toggle
│   ├── sidebar.php                 # Role-aware navigation & CSRF logout
│   └── footer.php                  # Shared footer & confirmation modal
├── assets/
│   ├── css/styles.css              # 3D SCADA dark & light industrial design system
│   └── js/app.js                   # Theme toggle, 3D tilt, modals, offline SVG charts
├── auth/                           # login.php, logout.php
├── dashboard/                      # index.php (live SCADA KPIs & charts)
├── machines/                       # index.php, create.php, edit.php, delete.php
├── work_orders/                    # index.php, create.php, edit.php, view.php, delete.php
├── production/                     # index.php, create.php (transactional)
├── downtime/                       # index.php, create.php, resolve.php
├── reports/                        # index.php (7 reports + charts), export.php (CSV)
├── users/                          # index.php, create.php, edit.php, delete.php
├── README.md                       # App documentation
├── DEMO_GUIDE.md                   # Live presentation guide
├── SCREEN_RECORDING_SCRIPT.md      # 10-minute recording script & 20 Q&As
└── FINAL_DEMO_CHECKLIST.md         # Step-by-step live demo checklist
```

---

## Automated CI & Verification

- **GitHub Actions CI (`.github/workflows/ci.yml`)**: Automatically spins up **MariaDB 10.6** and **PHP 8.2** on every push/PR to `main`, runs `php -l` across all 31 PHP files, imports `schema.sql` & `seed.sql`, and executes `tests/ci_test.php` (31 end-to-end integration, security, and RBAC assertions).
- **Local Verification**: Verified against XAMPP Apache + MariaDB 10.4.32 + PHP 8.2.12.

---

## Documentation Guides

- [DEMO_GUIDE.md](smartfactory/DEMO_GUIDE.md) — Beginner-friendly walkthrough for presentations
- [SCREEN_RECORDING_SCRIPT.md](smartfactory/SCREEN_RECORDING_SCRIPT.md) — Timed 10-minute recording script & 20 faculty Q&As
- [FINAL_DEMO_CHECKLIST.md](smartfactory/FINAL_DEMO_CHECKLIST.md) — 5-minute & 10-minute live demo checklists
