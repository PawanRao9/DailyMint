import 'package:flutter/material.dart';
import '../core/utils/app_utils.dart';
import '../models/transaction_model.dart';

/// Reusable transaction list tile used in transaction history and wallet screens

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: (isCredit ? Colors.green : Colors.red).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          _getIcon(transaction.type),
          color: isCredit ? Colors.green : Colors.red,
          size: 22,
        ),
      ),
      title: Text(
        transaction.description,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        AppUtils.formatDateTime(transaction.createdAt),
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      trailing: Text(
        '${isCredit ? '+' : '-'}${AppUtils.formatCurrency(transaction.amount)}',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: isCredit ? Colors.green[700] : Colors.red[700],
        ),
      ),
    );
  }

  IconData _getIcon(TransactionType type) {
    switch (type) {
      case TransactionType.deposit:
        return Icons.arrow_downward;
      case TransactionType.withdrawal:
        return Icons.arrow_upward;
      case TransactionType.investment:
        return Icons.trending_up;
      case TransactionType.repayment:
        return Icons.payment;
      case TransactionType.earnings:
        return Icons.emoji_events;
      case TransactionType.securityDeposit:
        return Icons.shield;
      case TransactionType.loanDisbursement:
        return Icons.account_balance;
    }
  }
}
