import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loan_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';

/// Screen for borrowers to create a new loan request

class LoanRequestScreen extends StatefulWidget {
  const LoanRequestScreen({super.key});

  @override
  State<LoanRequestScreen> createState() => _LoanRequestScreenState();
}

class _LoanRequestScreenState extends State<LoanRequestScreen> {
  final _amountController = TextEditingController();
  double _interestRate = AppConstants.defaultInterestRate;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submitRequest() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid loan amount')),
      );
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final balance = context.read<WalletProvider>().getBalance(user.id);
    if (balance < AppConstants.securityDepositAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You need at least ${AppUtils.formatCurrency(AppConstants.securityDepositAmount)} in your wallet.',
          ),
        ),
      );
      return;
    }

    context.read<LoanProvider>().createLoan(
      borrowerId: user.id,
      amount: amount,
      interestRate: _interestRate,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Loan request created successfully!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final dailyRepayment = AppUtils.calculateDailyRepayment(
      loanAmount: amount,
      interestRate: _interestRate,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Request a Loan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How much do you need?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Amount input
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Loan Amount',
                prefixText: '₹ ',
                hintText: 'e.g. 10000',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),

            // Interest rate slider
            Text(
              'Interest Rate: ${(_interestRate * 100).toStringAsFixed(2)}% per day',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Slider(
              value: _interestRate,
              min: AppConstants.minInterestRate,
              max: AppConstants.maxInterestRate,
              divisions: 10,
              label: '${(_interestRate * 100).toStringAsFixed(2)}%',
              onChanged: (value) => setState(() => _interestRate = value),
            ),
            const SizedBox(height: 24),

            // Summary card
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _summaryRow('Loan Amount', AppUtils.formatCurrency(amount)),
                    _summaryRow('Duration', '${AppConstants.loanDurationDays} days'),
                    _summaryRow('Daily Repayment', AppUtils.formatCurrency(dailyRepayment)),
                    _summaryRow('Total to Repay', AppUtils.formatCurrency(dailyRepayment * AppConstants.loanDurationDays)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Info notice
            Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange[800]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'A security deposit of ${AppUtils.formatCurrency(AppConstants.securityDepositAmount)} is required in your wallet.',
                        style: TextStyle(color: Colors.orange[800], fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitRequest,
                child: const Text('Submit Loan Request'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
