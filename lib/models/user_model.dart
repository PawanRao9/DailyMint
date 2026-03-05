/// User model representing both Investor and Borrower roles
library;

import 'kyc_model.dart';

enum UserRole { investor, borrower }

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final UserRole role;
  final double walletBalance;
  final KycStatus kycStatus;
  final String? walletId;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    this.walletBalance = 0.0,
    this.kycStatus = KycStatus.pending,
    this.walletId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Whether KYC is completed — required before investing or borrowing
  bool get isKycVerified => kycStatus == KycStatus.verified;

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? password,
    UserRole? role,
    double? walletBalance,
    KycStatus? kycStatus,
    String? walletId,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      walletBalance: walletBalance ?? this.walletBalance,
      kycStatus: kycStatus ?? this.kycStatus,
      walletId: walletId ?? this.walletId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role.name,
      'walletBalance': walletBalance,
      'kycStatus': kycStatus.name,
      'walletId': walletId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      fullName: map['fullName'],
      email: map['email'],
      phone: map['phone'] ?? '',
      password: map['password'],
      role: UserRole.values.firstWhere((r) => r.name == map['role']),
      walletBalance: (map['walletBalance'] as num).toDouble(),
      kycStatus: KycStatus.values.firstWhere(
        (s) => s.name == (map['kycStatus'] ?? 'pending'),
        orElse: () => KycStatus.pending,
      ),
      walletId: map['walletId'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
