import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _currentUser != null;

  void setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void setError(String? val) {
    _errorMessage = val;
    notifyListeners();
  }

  Future<bool> register(String name, String email, String password, String role) async {
    setLoading(true);
    setError(null);
    try {
      _currentUser = await _authService.registerWithEmail(name, email, password, role);
      setLoading(false);
      return _currentUser != null;
    } catch (e) {
      setError(e.toString());
      setLoading(false);
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);
    setError(null);
    try {
      _currentUser = await _authService.loginWithEmail(email, password);
      setLoading(false);
      return _currentUser != null;
    } catch (e) {
      setError(e.toString());
      setLoading(false);
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    setLoading(true);
    setError(null);
    try {
      await _authService.sendPasswordReset(email);
      setLoading(false);
      return true;
    } catch (e) {
      setError(e.toString());
      setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }
}
