import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';
import '../services/wallet_service.dart';

/// Provider for wallet state management

class WalletProvider extends ChangeNotifier {
  final WalletService _walletService = WalletService();
  final _uuid = const Uuid();

  // userId → WalletModel
  final Map<String, WalletModel> _wallets = {};

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // ─── Balance (delegates to WalletService for backwards-compat) ────────────

  double getBalance(String userId) => _walletService.getBalance(userId);

  List<TransactionModel> getTransactions(String userId) =>
      _walletService.getTransactions(userId);

  void addFunds(String userId, double amount) {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _walletService.addFunds(userId, amount);
      // Keep WalletModel balance in sync
      if (_wallets.containsKey(userId)) {
        _wallets[userId] = _wallets[userId]!.copyWith(
          balance: _walletService.getBalance(userId),
        );
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Wallet Model ──────────────────────────────────────────────────────────

  /// Create a new wallet for a user (called after KYC verification)
  WalletModel createWallet(String userId) {
    final wallet = WalletModel(
      walletId: _uuid.v4(),
      userId: userId,
      balance: 0.0,
    );
    _wallets[userId] = wallet;
    notifyListeners();
    return wallet;
  }

  /// Get the WalletModel for a user (null if not yet created)
  WalletModel? getWallet(String userId) => _wallets[userId];

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
