import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loan_provider.dart';
import '../../core/utils/app_utils.dart';

/// Screen showing borrower's repayment details for active loans

class RepaymentScreen extends StatelessWidget {
  const RepaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final loanProvider = context.watch<LoanProvider>();
    final loans = loanProvider.getLoansByBorrower(user.id);
    final activeLoans = loans.where((l) => l.status.name == 'active').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Repayment Details')),
      body: activeLoans.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No active loans', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activeLoans.length,
              itemBuilder: (context, index) {
                final loan = activeLoans[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Loan: ${AppUtils.formatCurrency(loan.amount)}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Progress ring
                        Center(
                          child: SizedBox(
                            height: 120,
                            width: 120,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CircularProgressIndicator(
                                  value: loan.repaymentProgress,
                                  strokeWidth: 10,
                                  backgroundColor: Colors.grey[200],
                                ),
                                Center(
                                  child: Text(
                                    '${(loan.repaymentProgress * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        _detailRow('Daily Repayment', AppUtils.formatCurrency(loan.dailyRepayment)),
                        _detailRow('Repayments Made', '${loan.repaymentsMade} / ${loan.durationDays}'),
                        _detailRow('Remaining', '${loan.remainingRepayments} days'),
                        _detailRow('Total to Repay', AppUtils.formatCurrency(loan.totalRepayment)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
