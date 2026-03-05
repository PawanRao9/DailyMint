/// Investment model tracking an investor's contribution to a specific loan
library;
class InvestmentModel {
  final String id;
  final String investorId;
  final String loanId;
  final double amount;
  final double totalEarnings;
  final DateTime createdAt;

  InvestmentModel({
    required this.id,
    required this.investorId,
    required this.loanId,
    required this.amount,
    this.totalEarnings = 0.0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  InvestmentModel copyWith({
    String? id,
    String? investorId,
    String? loanId,
    double? amount,
    double? totalEarnings,
    DateTime? createdAt,
  }) {
    return InvestmentModel(
      id: id ?? this.id,
      investorId: investorId ?? this.investorId,
      loanId: loanId ?? this.loanId,
      amount: amount ?? this.amount,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'investorId': investorId,
      'loanId': loanId,
      'amount': amount,
      'totalEarnings': totalEarnings,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory InvestmentModel.fromMap(Map<String, dynamic> map) {
    return InvestmentModel(
      id: map['id'],
      investorId: map['investorId'],
      loanId: map['loanId'],
      amount: (map['amount'] as num).toDouble(),
      totalEarnings: (map['totalEarnings'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
