// ============================================================================
// FILE: lib/screens/Profile/profile_page.dart
// PURPOSE: User Profile screen (READ + DELETE operations). Displays the signed-in
//          user's SQLite row, opens `EditPage` for updates, handles logout, and
//          deletes the account after confirmation.
// CONNECTS TO:
//   - `lib/screens/auth/login_page.dart` -> receives `user` Map on login & returns here on logout/delete.
//   - `lib/screens/Profile/edit_page.dart` -> pushes `EditPage(user: user)` and awaits updated Map.
//   - `lib/database/db_helper.dart` -> calls `DbHelper.deleteUser(user['id'])`.
//   - `lib/app_theme.dart` -> uses `AppColors` and `ProfileInfoTile`.
// ============================================================================

import 'package:material_ui/material_ui.dart';

import 'package:assm_project/app_theme.dart';
import 'package:assm_project/database/db_helper.dart';
import 'package:assm_project/screens/Profile/edit_page.dart';
import 'package:assm_project/screens/auth/login_page.dart';

/// PROFILE page (READ + DELETE): displays the signed-in user's data and
/// lets them navigate to [EditPage], delete their account, or log out.
class ProfilePage extends StatefulWidget {
  /// User row Map passed from `LoginPage` (`{'id': ..., 'username': ..., 'email': ..., 'password': ...}`).
  final Map<String, dynamic> user;
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Mutable state copy of `widget.user`. Whenever `EditPage` pops back with
  // updated values, `setState(() => user = updated)` redraws this screen.
  late Map<String, dynamic> user;

  @override
  void initState() {
    super.initState();
    // Runs once when `ProfilePage` mounts: copies the initial user Map from `LoginPage`.
    user = widget.user;
  }

  /// Signs out by replacing `ProfilePage` with a fresh `LoginPage` so Back
  /// cannot return to the logged-out profile. Called by AppBar button and `_delete()`.
  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  /// Connects `ProfilePage` -> `EditPage` -> `ProfilePage`.
  /// Pushes `EditPage(user: user)` and waits (`await`) for the updated user Map
  /// returned by `Navigator.pop(context, {...})` in `EditPage._save()`.
  Future<void> _edit() async {
    final Map<String, dynamic>? updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditPage(user: user)),
    );

    // If the user tapped Cancel/Back (`updated == null`) or screen unmounted, do nothing.
    if (updated == null || !mounted) return;

    // Replace local `user` state with the updated data and rebuild the UI cards.
    setState(() {
      user = updated;
    });
  }

  /// Connects the "Delete account" button -> confirmation `AlertDialog` ->
  /// `DbHelper.deleteUser(user['id'])` -> `_logout()` back to `LoginPage`.
  Future<void> _delete() async {
    // Show a modal dialog and wait for `true` ("Yes, delete") or `false` ("No").
    final bool? sure = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.googleRed),
            child: const Text('Yes, delete'),
          ),
        ],
      ),
    );

    // Abort deletion if the user clicked "No" or dismissed the dialog.
    if (sure != true) return;

    // Delete this user's row from `users.db` using their primary key `id`.
    await DbHelper.deleteUser(user['id']);
    if (!mounted) return;

    // Notify the user and return to `LoginPage`.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account deleted')),
    );
    _logout();
  }

  /// Extracts the uppercase first letter of `user['username']` for the `CircleAvatar`.
  String _userInitial() {
    final name = (user['username'] ?? '').toString().trim();
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          // Top-right logout button connected to `_logout()`.
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: AppColors.textSecondary),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile header card showing avatar initial, greeting, and email.
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AppColors.googleBlueSoft,
                            child: Text(
                              _userInitial(),
                              style: const TextStyle(
                                color: AppColors.googleBlueDark,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome, ${user['username']}!',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontSize: 20),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${user['email']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      'Account details',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),

                  // Each `ProfileInfoTile` (from `lib/app_theme.dart`) reads one column
                  // from the `user` Map returned by SQLite (`id`, `username`, `email`).
                  ProfileInfoTile(
                    icon: Icons.badge_outlined,
                    label: 'User ID',
                    value: '${user['id']}',
                  ),
                  const SizedBox(height: 10),
                  ProfileInfoTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Username',
                    value: '${user['username']}',
                  ),
                  const SizedBox(height: 10),
                  ProfileInfoTile(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: '${user['email']}',
                  ),
                  const SizedBox(height: 26),

                  // Primary button connected to `_edit()` -> opens `EditPage`.
                  ElevatedButton.icon(
                    onPressed: _edit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit profile'),
                  ),
                  const SizedBox(height: 12),

                  // Outlined Google Red button connected to `_delete()`.
                  OutlinedButton.icon(
                    onPressed: _delete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.googleRed,
                      side: const BorderSide(
                        color: AppColors.outline,
                        width: 1,
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Delete account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
