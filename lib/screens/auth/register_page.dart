// ============================================================================
// FILE: lib/screens/auth/register_page.dart
// PURPOSE: Registration screen (CREATE operation). Validates username, email,
//          and password, saves a new user in SQLite, and returns to `LoginPage`.
// CONNECTS TO:
//   - `lib/screens/auth/login_page.dart` -> opened from Login and pops back on success.
//   - `lib/app_theme.dart` -> uses `AppColors`, `AuthScreenHeader`, `FormCard`.
//   - `lib/database/db_helper.dart` -> calls `DbHelper.addUser(...)`.
// ============================================================================

import 'package:material_ui/material_ui.dart';

import 'package:assm_project/app_theme.dart';
import 'package:assm_project/database/db_helper.dart';

/// REGISTER page (CREATE): collects username, email, and password,
/// inserts a new user into SQLite via [DbHelper.addUser], and returns to Login.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Form key used to validate all 3 fields together before inserting into SQLite.
  final _formKey = GlobalKey<FormState>();

  // Text controllers connected to Username, Email, and Password fields.
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  // Controls whether the password characters are masked (`true`) or visible (`false`).
  bool _obscurePassword = true;

  @override
  void dispose() {
    // Disposes all 3 controllers when RegisterPage is popped from the navigation stack.
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Triggered when the user taps "Create account" or submits the Password field.
  /// Connects form validation -> `DbHelper.addUser()` -> `Navigator.pop` back to `LoginPage`.
  Future<void> _register() async {
    // Stop if username, email, or password fails validation.
    if (!_formKey.currentState!.validate()) return;

    // Insert the new user into `users.db`.
    // Username is trimmed; email is trimmed and lowercased for consistent login lookup.
    final ok = await DbHelper.addUser(
      _username.text.trim(),
      _email.text.trim().toLowerCase(),
      _password.text,
    );

    // Ensure this widget is still mounted after the async SQLite insert completes.
    if (!mounted) return;

    if (ok) {
      // Show green confirmation message and pop back to `LoginPage` so the user can sign in.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.googleGreen,
          content: Text('Account created. Please log in.'),
        ),
      );
      Navigator.pop(context); // Returns to `LoginPage` underneath on the stack
    } else {
      // `DbHelper.addUser` returns `false` when SQLite rejects a duplicate `email`.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.googleRed,
          content: Text('This email is already registered'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey, // Connects this Form to `_formKey`
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Shared header from `lib/app_theme.dart`
                    const AuthScreenHeader(
                      icon: Icons.person_add_outlined,
                      title: 'Create account',
                      subtitle: 'Enter your details to register locally.',
                    ),
                    const SizedBox(height: 24),

                    // Shared white card container from `lib/app_theme.dart`
                    FormCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Username input connected to `_username`
                          TextFormField(
                            controller: _username,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Username',
                              hintText: 'Choose a display name',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter a username';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Email input connected to `_email`
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'name@example.com',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              if (value == null || !value.contains('@')) {
                                return 'Enter a valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Password input connected to `_password` with eye visibility toggle
                          TextFormField(
                            controller: _password,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _register(),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              helperText: 'At least 6 characters',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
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
                              if (value == null || value.length < 6) {
                                return 'At least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),

                          // Primary Google Blue button connected to `_register()`.
                          ElevatedButton(
                            onPressed: _register,
                            child: const Text('Create account'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Footer row connecting back to `LoginPage` via `Navigator.pop`.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already have an account?',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Sign in'),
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
