import 'package:flutter/foundation.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  String _userRole = '';

  bool get isAuthenticated => _isAuthenticated;
  String get userRole => _userRole;

  Future<void> login(String email, String password) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // For demo purposes, we'll authenticate all users
    _isAuthenticated = true;
    _userRole = 'admin'; // Default to admin for demo
    notifyListeners();
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _userRole = '';
    notifyListeners();
  }
}
