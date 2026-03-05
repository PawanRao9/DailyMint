import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loan_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../models/loan_model.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import '../../widgets/balance_card.dart';
import '../wallet/wallet_screen.dart';
import '../transactions/transaction_history.dart';
import 'loan_request_screen.dart';
import 'repayment_screen.dart';

/// Borrower dashboard showing wallet, active loan, and repayment progress

class BorrowerDashboard extends StatelessWidget {
  const BorrowerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final walletProvider = context.watch<WalletProvider>();
    final loanProvider = context.watch<LoanProvider>();

    final user = authProvider.currentUser;
    if (user == null) return const SizedBox.shrink();

    final balance = walletProvider.getBalance(user.id);
    final loans = loanProvider.getLoansByBorrower(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.borrowerDashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authProvider.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user.fullName}!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Wallet balance
            BalanceCard(
              balance: balance,
              label: AppStrings.walletBalance,
              icon: Icons.account_balance_wallet,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 12),

            // Security deposit notice
            if (balance < AppConstants.securityDepositAmount)
              Card(
                color: Colors.orange[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.orange[800]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Deposit at least ${AppUtils.formatCurrency(AppConstants.securityDepositAmount)} to request a loan.',
                          style: TextStyle(color: Colors.orange[800]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // Quick actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildAction(context, Icons.add, AppStrings.addFunds, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()));
                }),
                const SizedBox(width: 12),
                _buildAction(context, Icons.request_page, 'Request Loan', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const LoanRequestScreen()));
                }),
                const SizedBox(width: 12),
                _buildAction(context, Icons.history, 'History', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionHistoryScreen()));
                }),
              ],
            ),
            const SizedBox(height: 24),

            // Active loans
            Text(
              'Your Loans',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            if (loans.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text('No loans yet', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...loans.map(
                (loan) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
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
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Chip(
                              label: Text(loan.status.name.toUpperCase()),
                              backgroundColor: loan.status.name == 'active'
                                  ? Colors.green[50]
                                  : Colors.grey[100],
                            ),
                          ],
                        ),
                        if (loan.status == LoanStatus.active) ...[
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: loan.repaymentProgress),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${loan.daysCompleted}/${loan.totalDays} Days',
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                              ),
                              Text(
                                '${(loan.repaymentProgress * 100).toStringAsFixed(1)}%',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Total Repaid: ${AppUtils.formatCurrency(loan.totalRepaid)}',
                            style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            'Remaining Balance: ${AppUtils.formatCurrency(loan.remainingBalance)}',
                            style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Daily: ${AppUtils.formatCurrency(loan.dailyRepayment)}/day',
                            style: TextStyle(color: Colors.grey[500], fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const RepaymentScreen()),
                              ),
                              child: const Text('View Repayments'),
                            ),
                          ),
                        ] else if (loan.status == LoanStatus.pending) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                loanProvider.publishLoan(loan.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Loan published to marketplace!')),
                                );
                              },
                              child: const Text('Publish to Marketplace'),
                            ),
                          ),
                        ] else if (loan.status == LoanStatus.funding) ...[
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: loan.fundingProgress,
                            color: Colors.orange,
                            backgroundColor: Colors.grey[200],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Funded: ${AppUtils.formatCurrency(loan.fundedAmount)} / ${AppUtils.formatCurrency(loan.amount)}',
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAction(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).primaryColor),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
