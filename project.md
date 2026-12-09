# `assm_project` — Login CRUD App

## 1. Project Overview & Type

- **Package Name:** `assm_project`
- **Application Title:** `Login CRUD App`
- **Version:** `1.0.0+1`
- **Project Type:** Cross-platform **Flutter** client application demonstrating **local authentication and user profile CRUD (Create, Read, Update, Delete)** backed by an on-device **SQLite** database (`users.db`).
- **Platform Scaffolds:** The repository contains standard Flutter platform folders for `android/`, `ios/`, `macos/`, `windows/`, `linux/`, and `web/`.
  - **Runtime Storage Scope:** Persistence uses `sqflite`, which natively supports **Android**, **iOS**, and **macOS** (`sqflite_android`, `sqflite_darwin`). Desktop Windows/Linux and Web targets would require additional `sqflite_common_ffi` / `sqflite_common_ffi_web` setup to run database operations.

---

## 2. Tech Stack & Dependencies

Defined in [`pubspec.yaml`](pubspec.yaml) and locked in [`pubspec.lock`](pubspec.lock):

| Category | Package / SDK | Version Constraint | Locked Version | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| Language / Runtime | Dart SDK | `^3.14.0` | `>=3.14.0 <4.0.0` | Core language |
| Framework | Flutter SDK | `>=3.47.0` | SDK | Cross-platform UI framework |
| UI Components | `material_ui` | `^1.1.0` | `1.11.1` | Material widgets and theming imported across `lib/` |
| Icons | `cupertino_icons` | `^1.0.8` | `1.0.9` | Cupertino icon set |
| Database | `sqflite` | `^2.4.6` | `2.4.6` | Local SQLite database access |
| File Paths | `path` | `^1.9.1` | `1.9.1` | Constructing the `users.db` database path |
| Linting (dev) | `flutter_lints` | `^6.0.0` | `6.0.0` | Recommended Flutter lint rules (`analysis_options.yaml`) |
| Testing (dev) | `flutter_test` | SDK | SDK | Flutter test framework |

---

## 3. Project Structure & Architecture

The codebase follows a **lightweight layered + feature-grouped structure** under `lib/`, separating persistence (`database/`) from presentation (`screens/`):

```text
assm_project/
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
├── README.md
└── lib/
    ├── app_theme.dart
    ├── main.dart
    ├── database/
    │   └── db_helper.dart
    └── screens/
        ├── auth/
        │   ├── login_page.dart
        │   └── register_page.dart
        └── Profile/
            ├── profile_page.dart
            └── edit_page.dart
```

### Component Responsibilities

- **[`lib/app_theme.dart`](lib/app_theme.dart)** — Centralizes the official `AppColors` palette, Material 3 `buildAppTheme()`, and reusable UI widgets (`AuthScreenHeader`, `FormCard`, `ProfileInfoTile`).
- **[`lib/main.dart`](lib/main.dart)** — Entry point (`main()`) launching `MyApp` (`StatelessWidget`). Configures `MaterialApp` with `title: 'Login CRUD App'`, `debugShowCheckedModeBanner: false`, `theme: buildAppTheme()`, and `home: const LoginPage()`.
- **[`lib/database/db_helper.dart`](lib/database/db_helper.dart)** — Static helper class `DbHelper` that manages a cached `Database? _db` connection to `users.db` and exposes all four CRUD operations (`addUser`, `login`, `updateUser`, `deleteUser`).
- **[`lib/screens/auth/login_page.dart`](lib/screens/auth/login_page.dart)** — `LoginPage` (`StatefulWidget`, **READ**): Authenticates a user by email and password (with password visibility toggle), displays an error `SnackBar` on failure, and navigates to `ProfilePage` on success.
- **[`lib/screens/auth/register_page.dart`](lib/screens/auth/register_page.dart)** — `RegisterPage` (`StatefulWidget`, **CREATE**): Registers a new user account (with password visibility toggle), catches duplicate email errors, and returns to `LoginPage`.
- **[`lib/screens/Profile/profile_page.dart`](lib/screens/Profile/profile_page.dart)** — `ProfilePage` (`StatefulWidget`, **READ + DELETE**): Displays a styled profile header and `ProfileInfoTile` cards (`id`, `username`, `email`), handles logout, launches `EditPage`, and confirms/performs account deletion.
- **[`lib/screens/Profile/edit_page.dart`](lib/screens/Profile/edit_page.dart)** — `EditPage` (`StatefulWidget`, **UPDATE**): Pre-fills current user data, includes password visibility control, and provides Save and Cancel actions.

### Architecture & Navigation Flow

```mermaid
flowchart LR
  LoginPage["LoginPage (READ)"] -->|"Navigator.push"| RegisterPage["RegisterPage (CREATE)"]
  RegisterPage -->|"Navigator.pop (success)"| LoginPage
  LoginPage -->|"Navigator.pushReplacement (user)"| ProfilePage["ProfilePage (READ + DELETE)"]
  ProfilePage -->|"Navigator.push (user)"| EditPage["EditPage (UPDATE)"]
  EditPage -->|"Navigator.pop (updated user Map)"| ProfilePage
  ProfilePage -->|"Navigator.pushReplacement (Logout / Delete)"| LoginPage

  LoginPage --> DbHelper[("DbHelper / users.db")]
  RegisterPage --> DbHelper
  ProfilePage --> DbHelper
  EditPage --> DbHelper
```

---

## 4. Database Design (`users.db`)

`DbHelper.getDb()` opens `users.db` inside `getDatabasesPath()` at schema **version `1`** and initializes a single `users` table on first creation:

```sql
CREATE TABLE users (
  id       INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT NOT NULL,
  email    TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL
)
```

### CRUD Mapping in `DbHelper`

| Operation | Method | SQL / `sqflite` Action | Behavior & Error Handling |
| :--- | :--- | :--- | :--- |
| **Create** | `DbHelper.addUser(username, email, password)` | `db.insert('users', ...)` | Returns `true` on insert; catches `DatabaseException` (e.g., duplicate `email`) and returns `false`. |
| **Read** | `DbHelper.login(email, password)` | `db.query('users', where: 'email = ? AND password = ?', whereArgs: [email, password])` | Returns the matching row as `Map<String, dynamic>?`, or `null` if no match exists. |
| **Update** | `DbHelper.updateUser(id, username, email, password)` | `db.update('users', ..., where: 'id = ?', whereArgs: [id])` | Returns `true` on success; catches `DatabaseException` (e.g., new `email` violates `UNIQUE`) and returns `false`. |
| **Delete** | `DbHelper.deleteUser(id)` | `db.delete('users', where: 'id = ?', whereArgs: [id])` | Deletes the user row matching `id`. |

---

## 5. UI Design, Theme & State Management

### Visual & Layout Design
- **Google Material 3 Color Palette (`AppColors` in `lib/app_theme.dart`):**
  - **Primary Brand:** Google Blue (`#1A73E8`), Dark Blue (`#0B57D0`), Soft Blue Surface (`#E8F0FE`).
  - **Neutral Surfaces & Borders:** Cool Gray Background (`#F0F4F9`), Pure White Cards/Inputs (`#FFFFFF`), Hairline Outline (`#DADCE0`).
  - **Typography & Status:** Primary Text (`#1F1F1F`), Secondary Text (`#5F6368`), Google Red (`#D93025`) for errors/delete, Google Green (`#1E8E3E`) for success notifications.
- **Theme:** Material 3 (`useMaterial3: true`) via `buildAppTheme()` with explicit `ColorScheme`, crisp `#FFFFFF` bordered cards (`CardThemeData`) over `#F0F4F9` background, `10px`-rounded input fields (`InputDecorationTheme`), pill-shaped primary buttons, and `debugShowCheckedModeBanner: false`.
- **Consistent Form Pattern (`LoginPage`, `RegisterPage`, `EditPage`):**
  - Centered responsive layout (`ConstrainedBox(maxWidth: 420)`) inside `SafeArea` + `SingleChildScrollView`.
  - Shared `AuthScreenHeader` (soft Google Blue circular icon badge + title + secondary subtitle).
  - Shared `FormCard` wrapping `TextFormField`s with prefix icons, password visibility toggles (`_obscurePassword`), Google Blue `ElevatedButton`, and secondary navigation or Cancel actions (`EditPage`).
- **Profile Screen (`ProfilePage`):**
  - `AppBar` titled `My Profile` with a logout `IconButton(icon: Icon(Icons.logout_rounded))`.
  - Clean white profile header card displaying a soft-blue `CircleAvatar` initial, greeting (`Welcome, <username>!`), and email.
  - Three `ProfileInfoTile` cards displaying `User ID`, `Username`, and `Email`.
  - Google Blue `Edit profile` `ElevatedButton.icon` and Google Red `Delete account` `OutlinedButton.icon` guarded by an `AlertDialog` (`Delete account?` / `This cannot be undone.`).
- **User Feedback:** Floating `SnackBar` notifications via `ScaffoldMessenger.of(context).showSnackBar(...)`.

### State Management
- Uses built-in Flutter **`StatefulWidget`** local state with `TextEditingController`s (disposed in `dispose()`), `GlobalKey<FormState>` for form validation, and `setState()` in `ProfilePage` to refresh the displayed user map after `EditPage` returns.
- Screen-to-screen data flow passes the user record as `Map<String, dynamic>` via constructor parameters (`ProfilePage(user: user)`, `EditPage(user: user)`) and `Navigator.pop` return values.
- Async operations guard widget updates with `if (!mounted) return;` before calling `ScaffoldMessenger`, `Navigator`, or `setState`.

---

## 6. Input Normalization & Validation Rules

| Field | Screens | Normalization | Validation Rule |
| :--- | :--- | :--- | :--- |
| **Username** | Register, Edit | `.trim()` | Must be non-null and non-empty after trimming (`'Enter a username'`). |
| **Email** | Login, Register, Edit | `.trim().toLowerCase()` | Must be non-null and contain `'@'` (`'Enter a valid email'`). |
| **Password** | Login | Raw input (not trimmed) | Must be non-null and non-empty (`'Enter your password'`). |
| **Password** | Register, Edit | Raw input (not trimmed) | Must be non-null and at least 6 characters (`'At least 6 characters'`). |

---

## 7. Technical Notes & Current Limitations

- **Plaintext Passwords:** Passwords are stored and queried directly as plain text in `users.db` without hashing or salting.
- **No Persisted Session:** The app always boots to `LoginPage`; active user state lives in widget memory only and resets on app restart.
- **No Automated Tests:** There is currently no `test/` directory or unit/widget test suite in the repository.
- **Directory Naming Inconsistency:** `lib/screens/auth/` uses lowercase while `lib/screens/Profile/` uses PascalCase.
- **Minimal Input Constraints:** Email validation checks only `value.contains('@')`, and `EditPage` pre-populates the password controller directly with the stored password string.
