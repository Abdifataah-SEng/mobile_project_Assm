// ============================================================================
// FILE: lib/screens/Profile/edit_page.dart
// PURPOSE: Edit Profile screen (UPDATE operation). Pre-fills the current user's
//          data, validates edits, updates SQLite, and sends the new Map back to
//          `ProfilePage`.
// CONNECTS TO:
//   - `lib/screens/Profile/profile_page.dart` -> receives `widget.user` and returns
//     the updated Map via `Navigator.pop(context, {...})`.
//   - `lib/database/db_helper.dart` -> calls `DbHelper.updateUser(...)`.
//   - `lib/app_theme.dart` -> uses `AppColors`, `AuthScreenHeader`, `FormCard`.
// ============================================================================

import 'package:material_ui/material_ui.dart';

import 'package:assm_project/app_theme.dart';
import 'package:assm_project/database/db_helper.dart';

/// EDIT page (UPDATE): pre-fills the user's current username, email, and
/// password, validates changes, saves them to SQLite via [DbHelper.updateUser],
/// and passes the updated map back to [ProfilePage].
class EditPage extends StatefulWidget {
  /// Current user Map passed from `ProfilePage._edit()`.
  final Map<String, dynamic> user;
  const EditPage({super.key, required this.user});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  // Key connected to the `Form` widget to validate all 3 fields together.
  final _formKey = GlobalKey<FormState>();

  // Text controllers connected to the Username, Email, and Password fields.
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  // Controls whether the Password field is hidden (`true`) or visible (`false`).
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Runs once when `EditPage` opens: copies the existing user values from `widget.user`
    // into the text controllers so the input boxes start pre-filled.
    _username.text = widget.user['username'];
    _email.text = widget.user['email'];
    _password.text = widget.user['password'];
  }

  @override
  void dispose() {
    // Frees controller memory when `EditPage` closes (`Navigator.pop`).
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Triggered by the "Save changes" button or keyboard Done action.
  /// Connects form validation -> `DbHelper.updateUser()` -> `Navigator.pop`
  /// returning the updated user Map back to `ProfilePage._edit()`.
  Future<void> _save() async {
    // Stop if any validator fails.
    if (!_formKey.currentState!.validate()) return;

    // Keep the original database `id` unchanged; normalize trimmed username & lowercase email.
    final int id = widget.user['id'];
    final username = _username.text.trim();
    final email = _email.text.trim().toLowerCase();
    final password = _password.text;

    // Update the matching row in `users.db` via `DbHelper.updateUser`.
    final ok = await DbHelper.updateUser(id, username, email, password);

    // Async safety check before accessing `context`.
    if (!mounted) return;

    if (ok) {
      // Notify user of success with a green SnackBar.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.googleGreen,
          content: Text('Profile updated'),
        ),
      );
      // Pop `EditPage` and hand the updated Map directly back to `ProfilePage._edit()`,
      // which receives it in `final updated = await Navigator.push(...)` and refreshes the UI.
      Navigator.pop(context, {
        'id': id,
        'username': username,
        'email': email,
        'password': password,
      });
    } else {
      // `DbHelper.updateUser` returns `false` if the new email belongs to another account.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.googleRed,
          content: Text('This email is used by another account'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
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
                    // Shared header widget from `lib/app_theme.dart`
                    const AuthScreenHeader(
                      icon: Icons.manage_accounts_outlined,
                      title: 'Edit profile',
                      subtitle: 'Update your username, email, or password.',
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

                          // Password input connected to `_password` with visibility toggle
                          TextFormField(
                            controller: _password,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _save(),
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

                          // Primary Save button connected to `_save()`.
                          ElevatedButton(
                            onPressed: _save,
                            child: const Text('Save changes'),
                          ),
                          const SizedBox(height: 12),

                          // Cancel button pops `EditPage` with `null`, so `ProfilePage` keeps old data.
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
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
