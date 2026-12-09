// ============================================================================
// FILE: lib/database/db_helper.dart
// PURPOSE: Local SQLite persistence layer. Manages the `users.db` database and
//          provides the 4 CRUD (Create, Read, Update, Delete) methods.
// CONNECTS TO:
//   - `lib/screens/auth/register_page.dart` -> calls `DbHelper.addUser(...)`
//   - `lib/screens/auth/login_page.dart`    -> calls `DbHelper.login(...)`
//   - `lib/screens/Profile/edit_page.dart`  -> calls `DbHelper.updateUser(...)`
//   - `lib/screens/Profile/profile_page.dart` -> calls `DbHelper.deleteUser(...)`
// ============================================================================

// `join()` safely builds file paths across Android, iOS, and macOS.
import 'package:path/path.dart';
// `sqflite` provides `openDatabase`, `getDatabasesPath`, and SQLite CRUD APIs.
import 'package:sqflite/sqflite.dart';

/// Central SQLite database helper for the entire application.
/// All methods are `static`, so any screen can call `DbHelper.methodName(...)`
/// without creating a `DbHelper` object first.
class DbHelper {
  // Singleton database handle cached in memory so `users.db` is only opened once.
  static Database? _db;

  /// Returns the open SQLite [Database] instance (`users.db`).
  /// Every CRUD method (`addUser`, `login`, `updateUser`, `deleteUser`) calls
  /// `getDb()` first to ensure the database and `users` table exist.
  static Future<Database> getDb() async {
    // If already opened earlier in this app session, reuse the existing connection.
    if (_db != null) return _db!;

    // Ask the OS for the app's private database folder and append `users.db`.
    final path = join(await getDatabasesPath(), 'users.db');

    // Open the database file (or create it if this is the first launch).
    _db = await openDatabase(
      path,
      version: 1,
      // `onCreate` runs automatically ONLY the very first time `users.db` is created.
      onCreate: (db, version) async {
        // Create the `users` table with 4 columns:
        // - `id`: auto-incremented unique integer primary key
        // - `username`: required display name
        // - `email`: required and UNIQUE so duplicate emails are rejected by SQLite
        // - `password`: required password string
        await db.execute('''
          CREATE TABLE users (
            id       INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL,
             email    TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  /// C = CREATE: inserts a new user row into the `users` table.
  /// Connected to `RegisterPage._register()`.
  /// Returns `true` if inserted, or `false` if [email] violates the `UNIQUE` rule.
  static Future<bool> addUser(
    String username,
    String email,
    String password,
  ) async {
    // Ensure `users.db` is open.
    final db = await getDb();
    try {
      // Insert a key-value Map matching the `users` table column names; `id` is auto-generated.
      await db.insert('users', {
        'username': username,
        'email': email,
        'password': password,
      });
      return true;
    } on DatabaseException {
      // SQLite throws `DatabaseException` when `email` already exists in another row.
      return false;
    }
  }

  /// R = READ: searches the `users` table for a row matching [email] and [password].
  /// Connected to `LoginPage._login()`.
  /// Returns the user row as `Map<String, dynamic>` (keys: `id`, `username`, `email`, `password`),
  /// or `null` if the credentials do not match any row.
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    final db = await getDb();
    // `?` placeholders bind `whereArgs` safely so user input cannot break the SQL query.
    final rows = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    // No matching user found -> return null so `LoginPage` shows an error SnackBar.
    if (rows.isEmpty) return null;
    // Match found -> return the first (and only) user Map to `LoginPage`.
    return rows.first;
  }

  /// U = UPDATE: updates `username`, `email`, and `password` for the row matching [id].
  /// Connected to `EditPage._save()`.
  /// Returns `true` on success, or `false` if [email] belongs to a different user row.
  static Future<bool> updateUser(
    int id,
    String username,
    String email,
    String password,
  ) async {
    final db = await getDb();
    try {
      // Update only the row whose `id` matches the logged-in user's `id`.
      await db.update(
        'users',
        {'username': username, 'email': email, 'password': password},
        where: 'id = ?',
        whereArgs: [id],
      );
      return true;
    } on DatabaseException {
      // Fails if the user changed their email to one already used by another account.
      return false;
    }
  }

  /// D = DELETE: permanently removes the row with [id] from the `users` table.
  /// Connected to `ProfilePage._delete()`.
  static Future<void> deleteUser(int id) async {
    final db = await getDb();
    // Delete the exact row matching the user's primary key `id`.
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }
}
