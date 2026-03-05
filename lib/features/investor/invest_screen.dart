import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loan_provider.dart';
import '../../core/utils/app_utils.dart';

/// Screen for browsing and investing in available loans

class InvestScreen extends StatelessWidget {
  const InvestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loanProvider = context.watch<LoanProvider>();
    final pendingLoans = loanProvider.pendingLoans;

    return Scaffold(
      appBar: AppBar(title: const Text('Invest in Loans')),
      body: pendingLoans.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No loans available for investment',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pendingLoans.length,
              itemBuilder: (context, index) {
                final loan = pendingLoans[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppUtils.formatCurrency(loan.amount),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Chip(
                              label: Text('${loan.durationDays} days'),
                              backgroundColor: Colors.blue[50],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: loan.fundingProgress,
                          backgroundColor: Colors.grey[200],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(loan.fundingProgress * 100).toStringAsFixed(0)}% funded • ${AppUtils.formatCurrency(loan.amount - loan.fundedAmount)} remaining',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        Text('Daily return: ${AppUtils.formatCurrency(loan.dailyRepayment)}'),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _showInvestDialog(context, loan.id, loan.amount - loan.fundedAmount),
                            child: const Text('Invest Now'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showInvestDialog(BuildContext context, String loanId, double maxAmount) {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter Investment Amount'),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Max: ${AppUtils.formatCurrency(maxAmount)}',
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text);
              if (amount != null && amount > 0 && amount <= maxAmount) {
                final user = context.read<AuthProvider>().currentUser;
                if (user != null) {
                  context.read<LoanProvider>().investInLoan(
                    investorId: user.id,
                    loanId: loanId,
                    amount: amount,
                  );
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text('Invest'),
          ),
        ],
      ),
    );
  }
}
