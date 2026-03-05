import 'package:flutter/material.dart';
import '../models/loan_model.dart';
import '../models/investment_model.dart';
import '../services/loan_service.dart';

/// Provider for loan state management

class LoanProvider extends ChangeNotifier {
  final LoanService _loanService = LoanService();

  List<LoanModel> get allLoans => _loanService.allLoans;
  List<LoanModel> get pendingLoans => _loanService.pendingLoans;
  List<LoanModel> get activeLoans => _loanService.activeLoans;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  List<LoanModel> getLoansByBorrower(String borrowerId) =>
      _loanService.getLoansByBorrower(borrowerId);

  List<InvestmentModel> getInvestmentsByInvestor(String investorId) =>
      _loanService.getInvestmentsByInvestor(investorId);

  LoanModel? getLoanById(String loanId) => _loanService.getLoanById(loanId);

  void createLoan({
    required String borrowerId,
    required double amount,
    double interestRate = 0.0025,
  }) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _loanService.createLoan(
        borrowerId: borrowerId,
        amount: amount,
        interestRate: interestRate,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void publishLoan(String loanId) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _loanService.publishLoan(loanId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void investInLoan({
    required String investorId,
    required String loanId,
    required double amount,
  }) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _loanService.investInLoan(
        investorId: investorId,
        loanId: loanId,
        amount: amount,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
