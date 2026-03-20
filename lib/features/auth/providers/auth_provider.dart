import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._authService) {
    _init();
  }

  // Getters
  User? get user => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  // Real-time auth state updates
  void _init() {
    _authService.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  // Sign up
  Future<bool> signUp(String email, String password) async {
    return _handleAuthAction(() => _authService.signUp(email, password));
  }

  // Login
  Future<bool> login(String email, String password) async {
    return _handleAuthAction(() => _authService.login(email, password));
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _authService.logout();
    _isLoading = false;
    notifyListeners();
  }

  // Helper for duplicate logic
  Future<bool> _handleAuthAction(Future<UserCredential> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await action();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
