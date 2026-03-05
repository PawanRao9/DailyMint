import '../models/loan_model.dart';
import '../models/transaction_model.dart';
import 'loan_service.dart';
import 'wallet_service.dart';

/// Repayment engine — processes daily repayments from borrower to investors

class RepaymentService {
  static final RepaymentService _instance = RepaymentService._internal();
  factory RepaymentService() => _instance;
  RepaymentService._internal();

  final _loanService = LoanService();
  final _walletService = WalletService();

  /// Process daily repayments for all active loans
  ///
  /// For each active loan:
  /// 1. Deduct daily repayment from borrower wallet
  /// 2. Calculate each investor's proportional share
  /// 3. Credit investor wallets
  /// 4. Record all transactions
  /// 5. Update repayment count
  Future<void> processDailyRepayments() async {
    final activeLoans = _loanService.activeLoans;

    for (final loan in activeLoans) {
      try {
        final dailyRepayment = loan.dailyRepayment;

        // 1. Deduct from borrower
        _walletService.deductFunds(
          userId: loan.borrowerId,
          amount: dailyRepayment,
          type: TransactionType.repayment,
          description: 'Daily loan repayment (Day ${loan.repaymentsMade + 1}/${loan.durationDays})',
          relatedLoanId: loan.id,
        );

        // 2. Distribute to investors proportionally
        final investments = _loanService.getInvestmentsByLoan(loan.id);
        for (final investment in investments) {
          final share = dailyRepayment * (investment.amount / loan.amount);

          // Credit investor wallet
          _walletService.creditFunds(
            userId: investment.investorId,
            amount: share,
            type: TransactionType.earnings,
            description: 'Earnings from loan repayment',
            relatedLoanId: loan.id,
          );

          // Update investment earnings
          _loanService.updateInvestmentEarnings(investment.id, share);
        }

        // 3. Record repayment
        _loanService.recordRepayment(loan.id);
      } catch (e) {
        // If borrower has insufficient balance, log but continue
        print('Repayment failed for loan ${loan.id}: $e');
      }
    }
  }

  /// Process repayment for a single loan (manual trigger)
  Future<void> processLoanRepayment(String loanId) async {
    final loan = _loanService.getLoanById(loanId);
    if (loan == null) throw Exception('Loan not found.');
    if (loan.status != LoanStatus.active) throw Exception('Loan is not active.');

    final dailyRepayment = loan.dailyRepayment;

    _walletService.deductFunds(
      userId: loan.borrowerId,
      amount: dailyRepayment,
      type: TransactionType.repayment,
      description: 'Daily loan repayment (Day ${loan.repaymentsMade + 1}/${loan.durationDays})',
      relatedLoanId: loan.id,
    );

    final investments = _loanService.getInvestmentsByLoan(loan.id);
    for (final investment in investments) {
      final share = dailyRepayment * (investment.amount / loan.amount);

      _walletService.creditFunds(
        userId: investment.investorId,
        amount: share,
        type: TransactionType.earnings,
        description: 'Earnings from loan repayment',
        relatedLoanId: loan.id,
      );

      _loanService.updateInvestmentEarnings(investment.id, share);
    }

    _loanService.recordRepayment(loan.id);
  }
}
