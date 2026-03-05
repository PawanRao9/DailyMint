import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import 'auth_service.dart';

/// Wallet service — manages balance operations and transaction recording

class WalletService {
  static final WalletService _instance = WalletService._internal();
  factory WalletService() => _instance;
  WalletService._internal();

  final List<TransactionModel> _transactions = [];
  final _uuid = const Uuid();
  final _authService = AuthService();

  /// Get all transactions for a specific user
  List<TransactionModel> getTransactions(String userId) =>
      _transactions.where((t) => t.userId == userId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Add funds to a user's wallet (simulation)
  TransactionModel addFunds(String userId, double amount) {
    final user = _authService.getUserById(userId);
    if (user == null) throw Exception('User not found.');

    _authService.updateUser(
      user.copyWith(walletBalance: user.walletBalance + amount),
    );

    final txn = TransactionModel(
      id: _uuid.v4(),
      userId: userId,
      type: TransactionType.deposit,
      amount: amount,
      description: 'Added funds to wallet',
    );
    _transactions.add(txn);
    return txn;
  }

  /// Deduct funds from a user's wallet
  TransactionModel deductFunds({
    required String userId,
    required double amount,
    required TransactionType type,
    required String description,
    String? relatedLoanId,
  }) {
    final user = _authService.getUserById(userId);
    if (user == null) throw Exception('User not found.');
    if (user.walletBalance < amount) throw Exception('Insufficient balance.');

    _authService.updateUser(
      user.copyWith(walletBalance: user.walletBalance - amount),
    );

    final txn = TransactionModel(
      id: _uuid.v4(),
      userId: userId,
      type: type,
      amount: amount,
      description: description,
      relatedLoanId: relatedLoanId,
    );
    _transactions.add(txn);
    return txn;
  }

  /// Credit funds to a user's wallet
  TransactionModel creditFunds({
    required String userId,
    required double amount,
    required TransactionType type,
    required String description,
    String? relatedLoanId,
  }) {
    final user = _authService.getUserById(userId);
    if (user == null) throw Exception('User not found.');

    _authService.updateUser(
      user.copyWith(walletBalance: user.walletBalance + amount),
    );

    final txn = TransactionModel(
      id: _uuid.v4(),
      userId: userId,
      type: type,
      amount: amount,
      description: description,
      relatedLoanId: relatedLoanId,
    );
    _transactions.add(txn);
    return txn;
  }

  /// Get wallet balance for a user
  double getBalance(String userId) {
    return _authService.getUserById(userId)?.walletBalance ?? 0.0;
  }
}
