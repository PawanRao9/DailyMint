/// Loan model representing a borrower's loan request
library;
enum LoanStatus { pending, funding, active, completed, defaulted, cancelled }

class LoanModel {
  final String id;
  final String borrowerId;
  final double amount;
  final double interestRate; // daily interest rate (e.g. 0.0025 = 0.25%)
  final int durationDays;
  final double fundedAmount;
  final LoanStatus status;
  final DateTime createdAt;
  final DateTime? startDate;
  final DateTime? endDate;
  final int repaymentsMade;

  LoanModel({
    required this.id,
    required this.borrowerId,
    required this.amount,
    this.interestRate = 0.0025,
    this.durationDays = 100,
    this.fundedAmount = 0.0,
    this.status = LoanStatus.pending,
    DateTime? createdAt,
    this.startDate,
    this.endDate,
    this.repaymentsMade = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Total amount of the loan (alias for amount)
  double get totalAmount => amount;

  /// Whether the loan has been fully funded by investors
  bool get isFullyFunded => fundedAmount >= amount;

  /// Remaining funding amount needed
  double get remainingAmount => amount - fundedAmount;

  /// Funding percentage calculation (0 to 100)
  double get fundingPercentage => amount > 0 ? (fundedAmount / amount) * 100 : 0.0;

  /// Funding progress as a fraction (0.0 to 1.0) for UI bars
  double get fundingProgress => amount > 0 ? (fundedAmount / amount).clamp(0.0, 1.0) : 0.0;

  /// Daily repayment = principal (1%) + interest
  double get dailyRepayment => (amount * 0.01) + (amount * interestRate);

  /// Repayments completion
  int get totalDays => durationDays;
  int get daysCompleted => repaymentsMade;

  /// Total amount to be repaid over the loan duration
  double get totalRepayment => dailyRepayment * totalDays;

  /// Accumulated repaid amount
  double get totalRepaid => daysCompleted * dailyRepayment;

  /// Remaining balance to be paid back
  double get remainingBalance => totalAmount - (daysCompleted * (totalAmount * 0.01));

  /// Remaining repayments count
  int get remainingRepayments => totalDays - daysCompleted;

  /// Repayment progress as a fraction (0.0 to 1.0) for UI bars
  double get repaymentProgress => totalDays > 0 ? (daysCompleted / totalDays).clamp(0.0, 1.0) : 0.0;

  LoanModel copyWith({
    String? id,
    String? borrowerId,
    double? amount,
    double? interestRate,
    int? durationDays,
    double? fundedAmount,
    LoanStatus? status,
    DateTime? createdAt,
    DateTime? startDate,
    DateTime? endDate,
    int? repaymentsMade,
  }) {
    return LoanModel(
      id: id ?? this.id,
      borrowerId: borrowerId ?? this.borrowerId,
      amount: amount ?? this.amount,
      interestRate: interestRate ?? this.interestRate,
      durationDays: durationDays ?? this.durationDays,
      fundedAmount: fundedAmount ?? this.fundedAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      repaymentsMade: repaymentsMade ?? this.repaymentsMade,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'borrowerId': borrowerId,
      'amount': amount,
      'interestRate': interestRate,
      'durationDays': durationDays,
      'fundedAmount': fundedAmount,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'repaymentsMade': repaymentsMade,
    };
  }

  factory LoanModel.fromMap(Map<String, dynamic> map) {
    return LoanModel(
      id: map['id'],
      borrowerId: map['borrowerId'],
      amount: (map['amount'] as num).toDouble(),
      interestRate: (map['interestRate'] as num).toDouble(),
      durationDays: map['durationDays'],
      fundedAmount: (map['fundedAmount'] as num).toDouble(),
      status: LoanStatus.values.firstWhere((s) => s.name == map['status']),
      createdAt: DateTime.parse(map['createdAt']),
      startDate: map['startDate'] != null ? DateTime.parse(map['startDate']) : null,
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      repaymentsMade: map['repaymentsMade'] ?? 0,
    );
  }
}
