// ============================================================================
// FILE: lib/main.dart
// PURPOSE: Application entry point. Connects the global Google Material 3 theme
//          (from `app_theme.dart`) to the starting screen (`LoginPage`).
// CONNECTS TO:
//   - `lib/app_theme.dart` -> imports `buildAppTheme()` for colors & widget styles.
//   - `lib/screens/auth/login_page.dart` -> sets `LoginPage` as the home screen.
// ============================================================================

// Imports Material UI widgets (MaterialApp, StatelessWidget, BuildContext, etc.).
import 'package:material_ui/material_ui.dart';

// Connects to our shared theme file so `buildAppTheme()` can be applied app-wide.
import 'package:assm_project/app_theme.dart';

// Connects to the Login screen, which is the first screen shown on app launch.
import 'package:assm_project/screens/auth/login_page.dart';

/// Program entry point: Flutter calls `main()` first, and `runApp()` mounts
/// [MyApp] at the root of the widget tree.
void main() => runApp(const MyApp());

/// Root widget of the entire application.
/// Connects global configuration (title, theme, and initial route) to all screens.
class MyApp extends StatelessWidget {
  // `super.key` passes an optional widget key up to `StatelessWidget`.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // `MaterialApp` wraps all screens with navigation (`Navigator`), theme, and snackbars.
    return MaterialApp(
      // App name shown in the OS task switcher.
      title: 'Login CRUD App',

      // Removes the red "DEBUG" diagonal ribbon in the top-right corner.
      debugShowCheckedModeBanner: false,

      // Connects every Scaffold, AppBar, button, card, and TextFormField across
      // all 4 screens to the Google Material 3 theme defined in `lib/app_theme.dart`.
      theme: buildAppTheme(),

      // Sets `LoginPage` as the starting route (`/`). From here the user can
      // go to `RegisterPage` or log in and move to `ProfilePage`.
      home: const LoginPage(),
    );
  }
}
