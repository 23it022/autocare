import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';

/// Authentication state: holds the currently logged-in user (or null).
class AuthState {
  final AppUser? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isAuthenticated => user != null;

  AuthState copyWith({AppUser? user, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Auth notifier managing login, signup, logout, and session persistence.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState(isLoading: true)) {
    _loadSession();
  }

  static const String _usersKey = 'registered_users';
  static const String _sessionKey = 'current_session';

  /// Load existing session on app start
  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionData = prefs.getString(_sessionKey);

    if (sessionData != null) {
      try {
        final user = AppUser.fromJson(json.decode(sessionData));
        state = AuthState(user: user);
      } catch (_) {
        state = const AuthState();
      }
    } else {
      state = const AuthState();
    }
  }

  /// Get all registered users
  Future<List<Map<String, dynamic>>> _getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_usersKey);
    if (data == null) return [];
    return (json.decode(data) as List<dynamic>)
        .map((e) => e as Map<String, dynamic>)
        .toList();
  }

  /// Save registered users list
  Future<void> _saveRegisteredUsers(
      List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, json.encode(users));
  }

  /// Save current session
  Future<void> _saveSession(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, json.encode(user.toJson()));
  }

  /// Clear current session
  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  /// Sign up with email and password
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final users = await _getRegisteredUsers();

      // Check if email already exists
      final exists = users.any((u) => u['email'] == email.toLowerCase());
      if (exists) {
        state = AuthState(
          error: 'An account with this email already exists',
        );
        return false;
      }

      // Create new user
      final user = AppUser(
        id: const Uuid().v4(),
        name: name.trim(),
        email: email.toLowerCase().trim(),
        createdAt: DateTime.now(),
      );

      // Store user with password hash (simple for demo)
      users.add({
        ...user.toJson(),
        'password': password, // In production, use bcrypt/hash
      });

      await _saveRegisteredUsers(users);
      await _saveSession(user);

      state = AuthState(user: user);
      return true;
    } catch (e) {
      state = AuthState(error: 'Sign up failed: ${e.toString()}');
      return false;
    }
  }

  /// Log in with email and password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final users = await _getRegisteredUsers();

      // Find matching user
      final match = users.where(
        (u) =>
            u['email'] == email.toLowerCase().trim() &&
            u['password'] == password,
      );

      if (match.isEmpty) {
        state = const AuthState(
          error: 'Invalid email or password',
        );
        return false;
      }

      final userData = match.first;
      final user = AppUser(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
        createdAt: DateTime.parse(userData['createdAt']),
      );

      await _saveSession(user);
      state = AuthState(user: user);
      return true;
    } catch (e) {
      state = AuthState(error: 'Login failed: ${e.toString()}');
      return false;
    }
  }

  /// Continue as guest (no account needed)
  Future<void> continueAsGuest() async {
    final guest = AppUser(
      id: 'guest',
      name: 'Guest User',
      email: 'guest@autocare.app',
      createdAt: DateTime.now(),
    );
    await _saveSession(guest);
    state = AuthState(user: guest);
  }

  /// Log out
  Future<void> logout() async {
    await _clearSession();
    state = const AuthState();
  }
}

/// Provider for authentication state
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
