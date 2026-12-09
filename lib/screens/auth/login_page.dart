// ============================================================================
// FILE: lib/screens/auth/login_page.dart
// PURPOSE: Login screen (READ operation). Collects email + password, checks
//          credentials in SQLite, and signs the user into `ProfilePage`.
// CONNECTS TO:
//   - `lib/main.dart` -> launched as `MaterialApp.home`.
//   - `lib/app_theme.dart` -> uses `AppColors`, `AuthScreenHeader`, `FormCard`.
//   - `lib/database/db_helper.dart` -> calls `DbHelper.login(email, password)`.
//   - `lib/screens/Profile/profile_page.dart` -> pushes `ProfilePage(user: user)` on success.
//   - `lib/screens/auth/register_page.dart` -> pushes `RegisterPage()` via "Create account".
// ============================================================================

import 'package:material_ui/material_ui.dart';

import 'package:assm_project/app_theme.dart';
import 'package:assm_project/database/db_helper.dart';
import 'package:assm_project/screens/Profile/profile_page.dart';
import 'package:assm_project/screens/auth/register_page.dart';

/// LOGIN page (READ): verifies the user's email and password against SQLite
/// via [DbHelper.login] and opens [ProfilePage] on success.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Key connected to the `Form` widget; calling `_formKey.currentState!.validate()`
  // runs every `TextFormField`'s `validator` function at once.
  final _formKey = GlobalKey<FormState>();

  // Controllers connected to the Email and Password `TextFormField`s to read user input.
  final _email = TextEditingController();
  final _password = TextEditingController();

  // State flag controlling whether the Password field hides text (`true`) or shows it (`false`).
  bool _obscurePassword = true;

  @override
  void dispose() {
    // Frees controller memory when Flutter removes `LoginPage` (e.g., on `pushReplacement`).
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Triggered when the user taps the "Login" button or presses Done on the keyboard.
  /// Connects UI validation -> `DbHelper.login()` -> `ProfilePage` navigation.
  Future<void> _login() async {
    // Stop immediately if any field validator returns an error message.
    if (!_formKey.currentState!.validate()) return;

    // Query SQLite (`users.db`) via `DbHelper.login`.
    // Email is trimmed and lowercased so it matches how `RegisterPage` saved it.
    final user = await DbHelper.login(
      _email.text.trim().toLowerCase(),
      _password.text,
    );

    // Async safety check: if the widget left the screen while waiting for SQLite, stop here.
    if (!mounted) return;

    if (user == null) {
      // No row matched in `users.db` -> show a floating Google Red error SnackBar.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.googleRed,
          content: Text('Wrong email or password'),
        ),
      );
    } else {
      // Match found -> pass the `user` Map (`id`, `username`, `email`, `password`)
      // to `ProfilePage`. `pushReplacement` replaces `LoginPage` in the navigation stack
      // so pressing the device Back button will not go back to the Login screen.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ProfilePage(user: user)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // `Scaffold` inherits `backgroundColor` (`#F0F4F9`) and `AppBar` style from `app_theme.dart`.
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(
        child: Center(
          // `SingleChildScrollView` prevents overflow when the mobile keyboard opens.
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            // Keeps the card centered and readable on tablets/desktops (max 420px wide).
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey, // Connects this Form to `_formKey` for validation
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Shared header widget from `lib/app_theme.dart`
                    const AuthScreenHeader(
                      icon: Icons.lock_outline_rounded,
                      title: 'Sign in',
                      subtitle: 'Use your registered email and password.',
                    ),
                    const SizedBox(height: 24),

                    // Shared white bordered card from `lib/app_theme.dart`
                    FormCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Email input connected to `_email` controller
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next, // Moves focus to Password
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'name@example.com',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              if (value == null || !value.contains('@')) {
                                return 'Enter a valid email';
                              }
                              return null; // Valid
                            },
                          ),
                          const SizedBox(height: 16),

                          // Password input connected to `_password` controller
                          TextFormField(
                            controller: _password,
                            obscureText: _obscurePassword, // Controlled by eye toggle below
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _login(), // Submit on keyboard Enter/Done
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              // Eye icon button flips `_obscurePassword` via `setState`.
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Enter your password';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),

                          // Primary Google Blue button connected to `_login()`.
                          ElevatedButton(
                            onPressed: _login,
                            child: const Text('Login'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Footer row connecting `LoginPage` -> `RegisterPage` via `Navigator.push`.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'No account?',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        TextButton(
                          onPressed: () {
                            // `Navigator.push` opens `RegisterPage` on top of `LoginPage`
                            // so `RegisterPage` can `pop` back here after creating an account.
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterPage(),
                              ),
                            );
                          },
                          child: const Text('Create account'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
