import 'package:uuid/uuid.dart';
import '../models/loan_model.dart';
import '../models/investment_model.dart';

/// Loan service — manages loan requests, funding, and tracking

class LoanService {
  static final LoanService _instance = LoanService._internal();
  factory LoanService() => _instance;
  LoanService._internal();

  final List<LoanModel> _loans = [];
  final List<InvestmentModel> _investments = [];
  final _uuid = const Uuid();

  List<LoanModel> get allLoans => List.unmodifiable(_loans);

  /// Get all published loans available for investment
  List<LoanModel> get pendingLoans =>
      _loans.where((l) => l.status == LoanStatus.funding).toList();

  /// Get all active loans
  List<LoanModel> get activeLoans =>
      _loans.where((l) => l.status == LoanStatus.active).toList();

  /// Get loans by borrower ID
  List<LoanModel> getLoansByBorrower(String borrowerId) =>
      _loans.where((l) => l.borrowerId == borrowerId).toList();

  /// Get investments by investor ID
  List<InvestmentModel> getInvestmentsByInvestor(String investorId) =>
      _investments.where((i) => i.investorId == investorId).toList();

  /// Get investments for a specific loan
  List<InvestmentModel> getInvestmentsByLoan(String loanId) =>
      _investments.where((i) => i.loanId == loanId).toList();

  /// Create a new loan request
  LoanModel createLoan({
    required String borrowerId,
    required double amount,
    double interestRate = 0.0025,
  }) {
    final loan = LoanModel(
      id: _uuid.v4(),
      borrowerId: borrowerId,
      amount: amount,
      interestRate: interestRate,
    );
    _loans.add(loan);
    return loan;
  }

  /// Publish a pending loan to make it available for funding
  void publishLoan(String loanId) {
    final loanIndex = _loans.indexWhere((l) => l.id == loanId);
    if (loanIndex == -1) throw Exception('Loan not found.');

    final loan = _loans[loanIndex];
    if (loan.status != LoanStatus.pending) {
      throw Exception('Only pending loans can be published.');
    }

    _loans[loanIndex] = loan.copyWith(status: LoanStatus.funding);
  }

  /// Invest in a loan
  InvestmentModel investInLoan({
    required String investorId,
    required String loanId,
    required double amount,
  }) {
    final loanIndex = _loans.indexWhere((l) => l.id == loanId);
    if (loanIndex == -1) throw Exception('Loan not found.');

    final loan = _loans[loanIndex];
    final remainingFunding = loan.amount - loan.fundedAmount;

    if (amount > remainingFunding) {
      throw Exception('Investment exceeds remaining funding needed.');
    }

    final investment = InvestmentModel(
      id: _uuid.v4(),
      investorId: investorId,
      loanId: loanId,
      amount: amount,
    );
    _investments.add(investment);

    // Update loan funded amount
    final updatedLoan = loan.copyWith(
      fundedAmount: loan.fundedAmount + amount,
    );

    // If fully funded, activate the loan
    if (updatedLoan.isFullyFunded) {
      final now = DateTime.now();
      _loans[loanIndex] = updatedLoan.copyWith(
        status: LoanStatus.active,
        startDate: now,
        endDate: now.add(Duration(days: updatedLoan.durationDays)),
      );
    } else {
      _loans[loanIndex] = updatedLoan;
    }

    return investment;
  }

  /// Record a repayment for a loan
  void recordRepayment(String loanId) {
    final loanIndex = _loans.indexWhere((l) => l.id == loanId);
    if (loanIndex == -1) return;

    final loan = _loans[loanIndex];
    final newRepaymentsMade = loan.repaymentsMade + 1;

    _loans[loanIndex] = loan.copyWith(
      repaymentsMade: newRepaymentsMade,
      status: newRepaymentsMade >= loan.durationDays
          ? LoanStatus.completed
          : LoanStatus.active,
    );
  }

  /// Update an investment's earnings
  void updateInvestmentEarnings(String investmentId, double additionalEarnings) {
    final index = _investments.indexWhere((i) => i.id == investmentId);
    if (index == -1) return;

    _investments[index] = _investments[index].copyWith(
      totalEarnings: _investments[index].totalEarnings + additionalEarnings,
    );
  }

  /// Get a specific loan by ID
  LoanModel? getLoanById(String loanId) {
    final matches = _loans.where((l) => l.id == loanId).toList();
    return matches.isNotEmpty ? matches.first : null;
  }
}
