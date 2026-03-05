import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/kyc_model.dart';
import '../services/auth_service.dart';

/// Provider for authentication state management

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? get currentUser => _authService.currentUser;
  bool get isLoggedIn => _authService.isLoggedIn;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // ─── Registration ────────────────────────────────────────────────────────

  /// Register user — returns the created UserModel on success (OTP not yet verified)
  Future<UserModel?> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authService.signUp(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );
      _isLoading = false;
      notifyListeners();
      return user;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ─── OTP ─────────────────────────────────────────────────────────────────

  /// Generate OTP for user; returns the OTP string (for debug/display in prototype)
  String generateOtp(String userId) => _authService.generateOtp(userId);

  /// Verify OTP; returns null on success, error message on failure
  String? verifyOtp(String userId, String code) =>
      _authService.verifyOtp(userId, code);

  /// Resend OTP
  String resendOtp(String userId) => _authService.resendOtp(userId);

  /// Remaining OTP validity in seconds
  int otpRemainingSeconds(String userId) =>
      _authService.otpRemainingSeconds(userId);

  // ─── KYC ─────────────────────────────────────────────────────────────────

  /// Submit KYC; returns null on success, error message on failure
  Future<String?> submitKyc({
    required String userId,
    required String aadhaar,
    required String pan,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _authService.submitKyc(userId: userId, aadhaar: aadhaar, pan: pan);
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      _error = msg;
      _isLoading = false;
      notifyListeners();
      return msg;
    }
  }

  // ─── Session ──────────────────────────────────────────────────────────────

  /// Mark the user as the current logged-in session after OTP + KYC
  void setCurrentUser(String userId) {
    _authService.setCurrentUser(userId);
    notifyListeners();
  }

  /// Check if the current user's KYC is verified
  bool get isKycVerified => _authService.currentUser?.isKycVerified ?? false;

  /// Get KYC status of current user
  KycStatus get kycStatus =>
      _authService.currentUser?.kycStatus ?? KycStatus.pending;

  /// Login with email and password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.login(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _authService.logout();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Password strength validation (delegates to service)
  String? validatePasswordStrength(String password) =>
      _authService.validatePasswordStrength(password);
}
