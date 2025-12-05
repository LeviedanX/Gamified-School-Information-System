import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AppUser? _user;
  bool _isLoading = true; // Default loading saat cek sesi
  String? _errorMessage;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  AuthProvider() {
    _init();
  }

  // Cek sesi saat aplikasi baru dibuka
  void _init() {
    _authService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser == null) {
        _user = null;
        _isLoading = false;
        notifyListeners();
      } else {
        await _loadUserData(firebaseUser.uid);
      }
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      _user = await _authService.getUserData(uid);
    } catch (e) {
      _errorMessage = "Gagal memuat data user";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.login(email, password);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Wrapper untuk fungsi register by admin
  Future<bool> registerUser(
    String email,
    String password,
    String role,
    String? refId,
  ) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.registerUserByAdmin(
        email: email,
        password: password,
        role: role,
        refId: refId,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }
}
