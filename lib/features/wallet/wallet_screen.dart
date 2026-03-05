import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../core/utils/app_utils.dart';
import '../../core/constants/app_strings.dart';
import '../../widgets/balance_card.dart';

/// Wallet screen for adding/viewing funds

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _addFunds() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    context.read<WalletProvider>().addFunds(user.id, amount);
    _amountController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppUtils.formatCurrency(amount)} added to wallet!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final walletProvider = context.watch<WalletProvider>();
    final balance = walletProvider.getBalance(user.id);
    final transactions = walletProvider.getTransactions(user.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BalanceCard(
              balance: balance,
              label: AppStrings.walletBalance,
              icon: Icons.account_balance_wallet,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 24),

            // Add funds
            Text(
              AppStrings.addFunds,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Enter amount',
                      prefixText: '₹ ',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _addFunds,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Quick add amounts
            Wrap(
              spacing: 8,
              children: [500, 1000, 2000, 3500, 5000].map((amt) {
                return ActionChip(
                  label: Text('₹$amt'),
                  onPressed: () {
                    _amountController.text = amt.toString();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Recent transactions
            Text(
              'Recent Transactions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            if (transactions.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      AppStrings.noTransactions,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
              )
            else
              ...transactions.take(10).map(
                (txn) => ListTile(
                  leading: Icon(
                    txn.isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                    color: txn.isCredit ? Colors.green : Colors.red,
                  ),
                  title: Text(txn.description),
                  subtitle: Text(AppUtils.formatDateTime(txn.createdAt)),
                  trailing: Text(
                    '${txn.isCredit ? '+' : '-'}${AppUtils.formatCurrency(txn.amount)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: txn.isCredit ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
