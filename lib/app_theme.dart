// ============================================================================
// FILE: lib/app_theme.dart
// PURPOSE: Defines the global Google Material 3 color palette, ThemeData, and
//          reusable UI components shared across all screens.
// CONNECTS TO:
//   - `lib/main.dart` -> calls `buildAppTheme()` inside `MaterialApp.theme`.
//   - `login_page.dart`, `register_page.dart`, `edit_page.dart` -> use
//     `AppColors`, `AuthScreenHeader`, and `FormCard`.
//   - `profile_page.dart` -> uses `AppColors` and `ProfileInfoTile`.
// ============================================================================

import 'package:material_ui/material_ui.dart';

/// Holds all official Google-style color constants used in the app.
/// Centralizing colors here ensures every screen stays visually consistent.
class AppColors {
  // Private constructor prevents creating `AppColors()` instances; use `AppColors.googleBlue`.
  const AppColors._();

  // --- Google Primary Brand Colors ---
  // Main interactive blue used for buttons, focused input borders, and links.
  static const Color googleBlue = Color(0xFF1A73E8);
  // Darker blue used for high-contrast icons and avatar text on light blue surfaces.
  static const Color googleBlueDark = Color(0xFF0B57D0);
  // Soft tinted blue used behind circular header icons and profile avatars.
  static const Color googleBlueSoft = Color(0xFFE8F0FE);

  // --- Clean Neutral Surfaces & Borders ---
  // Soft cool-gray background behind every Scaffold page.
  static const Color background = Color(0xFFF0F4F9);
  // Crisp pure white used for AppBars, Cards, FormCards, Dialogs, and input fields.
  static const Color surface = Color(0xFFFFFFFF);
  // Light 1px hairline border color used for cards, dividers, and unfocused inputs.
  static const Color outline = Color(0xFFDADCE0);

  // --- Typography & Icon Neutrals ---
  // Dark charcoal text used for headings, field values, and primary labels.
  static const Color textPrimary = Color(0xFF1F1F1F);
  // Muted gray used for subtitles, hints, helper text, and field prefix/suffix icons.
  static const Color textSecondary = Color(0xFF5F6368);

  // --- Semantic Status Colors ---
  // Red used for validation errors, Delete account buttons, and error SnackBars.
  static const Color googleRed = Color(0xFFD93025);
  // Green used for success SnackBars (e.g., account created / profile updated).
  static const Color googleGreen = Color(0xFF1E8E3E);
}

/// Builds the Material 3 [ThemeData] connected to `MaterialApp` in `lib/main.dart`.
/// Every screen automatically inherits these styles without repeating styling code.
ThemeData buildAppTheme() {
  // Explicit ColorScheme maps Google colors to Material 3 roles (primary, surface, error).
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.googleBlue,
    onPrimary: AppColors.surface,
    secondary: AppColors.googleBlueDark,
    onSecondary: AppColors.surface,
    error: AppColors.googleRed,
    onError: AppColors.surface,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    outline: AppColors.outline,
  );

  return ThemeData(
    // Enables Material 3 widget styling and spacing.
    useMaterial3: true,
    // Connects our custom colorScheme to all Material widgets.
    colorScheme: colorScheme,
    // Sets the default background color of every `Scaffold` across all 4 screens.
    scaffoldBackgroundColor: AppColors.background,

    // Global styling for every `AppBar` (Login, Register, My Profile, Edit Profile).
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      // Adds a crisp 1px bottom line separating the AppBar from the page body.
      shape: Border(
        bottom: BorderSide(color: AppColors.outline, width: 1),
      ),
    ),

    // Shared text styles accessed via `Theme.of(context).textTheme.*` in all screens.
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
      ),
      bodySmall: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 14,
      ),
    ),

    // Global styling for every `TextFormField` in LoginPage, RegisterPage, and EditPage.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      floatingLabelStyle: const TextStyle(
        color: AppColors.googleBlue,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      helperStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      prefixIconColor: AppColors.textSecondary,
      suffixIconColor: AppColors.textSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      // Border shown when the field is idle (not focused and no error).
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.outline, width: 1),
      ),
      // Border shown when the user taps into the field.
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.googleBlue, width: 1.8),
      ),
      // Border shown when `validator` returns an error message.
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.googleRed, width: 1),
      ),
      // Border shown when an invalid field is currently focused.
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.googleRed, width: 1.8),
      ),
    ),

    // Global style for primary `ElevatedButton`s (Login, Create account, Edit profile, Save changes).
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.googleBlue,
        foregroundColor: AppColors.surface,
        elevation: 0,
        // Full width (`double.infinity`) and 48px height for comfortable touch targets.
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), // Pill-shaped Google M3 button
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Global style for secondary `OutlinedButton`s (`Cancel` in EditPage, `Delete account` in ProfilePage).
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.googleBlueDark,
        backgroundColor: AppColors.surface,
        minimumSize: const Size(double.infinity, 48),
        side: const BorderSide(color: AppColors.outline, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Global style for `TextButton` links (e.g., "Create account", "Sign in", Dialog buttons).
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.googleBlue,
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Global style for every `Card` (used in `ProfilePage` header and `ProfileInfoTile`).
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
    ),

    // Global style for `AlertDialog` (used for the Delete Account confirmation in `ProfilePage`).
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      titleTextStyle: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      contentTextStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 14,
      ),
    ),

    // Global style for floating `SnackBar` notifications shown across all 4 screens.
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: const TextStyle(color: AppColors.surface),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),

    // Default divider color and thickness if `Divider` widgets are used.
    dividerTheme: const DividerThemeData(
      color: AppColors.outline,
      thickness: 1,
    ),
  );
}

/// Reusable header widget used at the top of `LoginPage`, `RegisterPage`, and `EditPage`.
/// Connects a circular icon badge, page title, and subtitle into one consistent layout.
class AuthScreenHeader extends StatelessWidget {
  final IconData icon; // Icon displayed inside the circular blue badge
  final String title; // Main heading text
  final String subtitle; // Supporting description text under the heading

  const AuthScreenHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Soft blue circular badge holding the screen's main icon.
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: AppColors.googleBlueSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 30,
            color: AppColors.googleBlue,
          ),
        ),
        const SizedBox(height: 16),
        // Connects to `textTheme.headlineSmall` defined in `buildAppTheme()`.
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        // Connects to `textTheme.bodySmall` defined in `buildAppTheme()`.
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Reusable white bordered card that wraps form inputs in `LoginPage`, `RegisterPage`, and `EditPage`.
/// Separating this into a widget keeps all three forms visually identical.
class FormCard extends StatelessWidget {
  // The form fields and buttons passed in by the parent screen.
  final Widget child;

  const FormCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: child,
    );
  }
}

/// Reusable card row used by `ProfilePage` to display one user attribute
/// (`User ID`, `Username`, or `Email`) from the SQLite `users` row map.
class ProfileInfoTile extends StatelessWidget {
  final IconData icon; // Icon representing the field (badge, person, or email)
  final String label; // Field label shown in muted gray
  final String value; // Actual user value from `user['id']`, `user['username']`, or `user['email']`

  const ProfileInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    // Inherits `CardThemeData` from `buildAppTheme()`.
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        // Soft blue rounded square holding the field's icon.
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.googleBlueSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.googleBlueDark, size: 20),
        ),
        title: Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
