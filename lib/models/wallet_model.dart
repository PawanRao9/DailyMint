/// Wallet model representing a user's digital wallet
library;

enum WalletStatus { active, frozen, closed }

class WalletModel {
  final String walletId;
  final String userId;
  final double balance;
  final WalletStatus status;
  final DateTime createdAt;

  WalletModel({
    required this.walletId,
    required this.userId,
    this.balance = 0.0,
    this.status = WalletStatus.active,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  WalletModel copyWith({
    String? walletId,
    String? userId,
    double? balance,
    WalletStatus? status,
    DateTime? createdAt,
  }) {
    return WalletModel(
      walletId: walletId ?? this.walletId,
      userId: userId ?? this.userId,
      balance: balance ?? this.balance,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'walletId': walletId,
      'userId': userId,
      'balance': balance,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WalletModel.fromMap(Map<String, dynamic> map) {
    return WalletModel(
      walletId: map['walletId'],
      userId: map['userId'],
      balance: (map['balance'] as num).toDouble(),
      status: WalletStatus.values.firstWhere((s) => s.name == map['status']),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
