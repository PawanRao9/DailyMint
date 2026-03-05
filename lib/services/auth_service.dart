import 'dart:math';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/kyc_model.dart';
import '../services/kyc_service.dart';

/// Authentication service — handles signup, login, OTP, KYC, and session management (simulated)

class _OtpEntry {
  final String code;
  final DateTime expiresAt;
  int attempts = 0;

  _OtpEntry({required this.code, required this.expiresAt});
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final List<UserModel> _users = [];
  UserModel? _currentUser;
  final _uuid = const Uuid();
  final _kycService = KycService();

  // userId → OTP entry
  final Map<String, _OtpEntry> _otpStore = {};

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // ─── Password Validation ───────────────────────────────────────────────────

  /// Returns null if valid, or an error message if invalid
  String? validatePasswordStrength(String password) {
    if (password.length < 8) return 'Password must be at least 8 characters';
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must include at least one uppercase letter';
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Password must include at least one lowercase letter';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must include at least one digit';
    }
    if (!password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      return 'Password must include at least one special character';
    }
    return null;
  }

  // ─── Registration ──────────────────────────────────────────────────────────

  /// Register a new user (does NOT log them in; OTP must be verified first)
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
  }) async {
    // Duplicate email check
    if (_users.any((u) => u.email == email)) {
      throw Exception('An account with this email already exists.');
    }

    // Password strength check
    final pwdError = validatePasswordStrength(password);
    if (pwdError != null) throw Exception(pwdError);

    final user = UserModel(
      id: _uuid.v4(),
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      role: role,
    );

    _users.add(user);
    return user;
  }

  // ─── OTP ───────────────────────────────────────────────────────────────────

  /// Generate and store a 6-digit OTP for the given user (expires in 5 minutes)
  String generateOtp(String userId) {
    final code = (100000 + Random().nextInt(900000)).toString();
    _otpStore[userId] = _OtpEntry(
      code: code,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
    // Prototype: log OTP to console instead of sending email
    // ignore: avoid_print
    print('🔐 OTP for user $userId: $code');
    return code;
  }

  /// Returns null on success, or an error string on failure
  String? verifyOtp(String userId, String enteredCode) {
    final entry = _otpStore[userId];
    if (entry == null) return 'No OTP found. Please request a new one.';

    if (DateTime.now().isAfter(entry.expiresAt)) {
      _otpStore.remove(userId);
      return 'OTP has expired. Please request a new one.';
    }

    if (entry.attempts >= 3) {
      return 'Maximum attempts exceeded. Please request a new OTP.';
    }

    entry.attempts++;

    if (entry.code != enteredCode) {
      final remaining = 3 - entry.attempts;
      return 'Incorrect OTP. $remaining attempt${remaining == 1 ? '' : 's'} remaining.';
    }

    // OTP verified — clear store
    _otpStore.remove(userId);
    return null; // success
  }

  /// Resend OTP (resets attempts)
  String resendOtp(String userId) {
    return generateOtp(userId);
  }

  /// Get remaining seconds on the current OTP
  int otpRemainingSeconds(String userId) {
    final entry = _otpStore[userId];
    if (entry == null) return 0;
    final remaining = entry.expiresAt.difference(DateTime.now()).inSeconds;
    return remaining < 0 ? 0 : remaining;
  }

  // ─── KYC ──────────────────────────────────────────────────────────────────

  /// Submit KYC for a user; updates their kycStatus to verified on success
  KycModel submitKyc({
    required String userId,
    required String aadhaar,
    required String pan,
  }) {
    final kyc = _kycService.submitKyc(
      userId: userId,
      aadhaar: aadhaar,
      pan: pan,
    );

    // Update the user's kycStatus
    updateUser(getUserById(userId)!.copyWith(kycStatus: KycStatus.verified));
    return kyc;
  }

  // ─── Login / Logout ────────────────────────────────────────────────────────

  /// Login with email and password
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final matches = _users.where(
      (u) => u.email == email && u.password == password,
    ).toList();

    if (matches.isEmpty) {
      throw Exception('Invalid email or password.');
    }

    _currentUser = matches.first;
    return matches.first;
  }

  /// Set a user as the currently logged-in session
  void setCurrentUser(String userId) {
    final user = getUserById(userId);
    if (user != null) _currentUser = user;
  }

  /// Logout current user
  void logout() {
    _currentUser = null;
  }

  /// Update user data (e.g., wallet balance, kycStatus)
  void updateUser(UserModel updatedUser) {
    final index = _users.indexWhere((u) => u.id == updatedUser.id);
    if (index != -1) {
      _users[index] = updatedUser;
      if (_currentUser?.id == updatedUser.id) {
        _currentUser = updatedUser;
      }
    }
  }

  /// Get a user by ID
  UserModel? getUserById(String id) {
    final matches = _users.where((u) => u.id == id).toList();
    return matches.isNotEmpty ? matches.first : null;
  }
}
