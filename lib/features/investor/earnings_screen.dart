import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loan_provider.dart';
import '../../core/utils/app_utils.dart';

/// Earnings screen showing investor's investment returns

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final loanProvider = context.watch<LoanProvider>();
    final investments = loanProvider.getInvestmentsByInvestor(user.id);
    final totalEarnings = investments.fold<double>(0, (sum, i) => sum + i.totalEarnings);

    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total earnings card
            Card(
              color: Colors.green[50],
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Icon(Icons.emoji_events, size: 48, color: Colors.green[700]),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Earnings',
                            style: TextStyle(fontSize: 14, color: Colors.grey)),
                        Text(
                          AppUtils.formatCurrency(totalEarnings),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Investment Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            if (investments.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No investments yet',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
              )
            else
              ...investments.map(
                (investment) {
                  final loan = loanProvider.getLoanById(investment.loanId);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue[100],
                        child: const Icon(Icons.trending_up, color: Colors.blue),
                      ),
                      title: Text('Invested: ${AppUtils.formatCurrency(investment.amount)}'),
                      subtitle: Text(
                        'Earned: ${AppUtils.formatCurrency(investment.totalEarnings)} • Loan: ${loan != null ? AppUtils.formatCurrency(loan.amount) : "N/A"}',
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
