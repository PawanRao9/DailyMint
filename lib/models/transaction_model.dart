/// Transaction model recording all wallet movements
library;
enum TransactionType {
  deposit,
  withdrawal,
  investment,
  repayment,
  earnings,
  securityDeposit,
  loanDisbursement,
}

class TransactionModel {
  final String id;
  final String userId;
  final TransactionType type;
  final double amount;
  final String description;
  final DateTime createdAt;
  final String? relatedLoanId;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    DateTime? createdAt,
    this.relatedLoanId,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Whether this transaction adds money to the wallet
  bool get isCredit => [
    TransactionType.deposit,
    TransactionType.earnings,
    TransactionType.loanDisbursement,
  ].contains(type);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'amount': amount,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'relatedLoanId': relatedLoanId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      userId: map['userId'],
      type: TransactionType.values.firstWhere((t) => t.name == map['type']),
      amount: (map['amount'] as num).toDouble(),
      description: map['description'],
      createdAt: DateTime.parse(map['createdAt']),
      relatedLoanId: map['relatedLoanId'],
    );
  }
}
