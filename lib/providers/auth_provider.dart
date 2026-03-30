import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database_helper.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  User? _currentUser;
  bool _isLoading = true;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isStudent => _currentUser?.isStudent ?? false;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('current_user_id');

    if (userId != null) {
      final userMap = await _dbHelper.getUserById(userId);
      if (userMap != null) {
        _currentUser = User.fromMap(userMap);
      } else {
        await prefs.remove('current_user_id');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> login(String username, String password) async {
    try {
      final userMap = await _dbHelper.authenticateUser(username, password);
      if (userMap != null) {
        _currentUser = User.fromMap(userMap);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('current_user_id', _currentUser!.id!);
        notifyListeners();
        return null; // No error
      }
      return 'Invalid username or password';
    } catch (e) {
      return 'Login failed: $e';
    }
  }

  Future<String?> register(
    String username,
    String email,
    String password,
  ) async {
    try {
      final exists = await _dbHelper.usernameOrEmailExists(username, email);
      if (exists) {
        return 'Username or email already taken!';
      }

      await _dbHelper.registerUser(username, email, password);
      return null; // Success
    } catch (e) {
      return 'Registration failed: $e';
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
    _currentUser = null;
    notifyListeners();
  }
}
