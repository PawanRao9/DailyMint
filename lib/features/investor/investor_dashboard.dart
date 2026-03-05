import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loan_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/app_utils.dart';
import '../../widgets/balance_card.dart';
import '../wallet/wallet_screen.dart';
import '../transactions/transaction_history.dart';
import 'invest_screen.dart';


/// Investor dashboard showing wallet balance, investments, and available loans

class InvestorDashboard extends StatelessWidget {
  const InvestorDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final walletProvider = context.watch<WalletProvider>();
    final loanProvider = context.watch<LoanProvider>();

    final user = authProvider.currentUser;
    if (user == null) return const SizedBox.shrink();

    final balance = walletProvider.getBalance(user.id);
    final investments = loanProvider.getInvestmentsByInvestor(user.id);
    final totalInvested = investments.fold<double>(0, (sum, i) => sum + i.amount);
    final totalEarnings = investments.fold<double>(0, (sum, i) => sum + i.totalEarnings);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.investorDashboard),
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
            // Welcome message
            Text(
              'Hello, ${user.fullName}!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Balance card
            BalanceCard(
              balance: balance,
              label: AppStrings.walletBalance,
              icon: Icons.account_balance_wallet,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 12),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: BalanceCard(
                    balance: totalInvested,
                    label: AppStrings.totalInvested,
                    icon: Icons.trending_up,
                    color: Colors.orange,
                    compact: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BalanceCard(
                    balance: totalEarnings,
                    label: AppStrings.totalEarnings,
                    icon: Icons.emoji_events,
                    color: Colors.green,
                    compact: true,
                  ),
                ),
              ],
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
                _ActionButton(
                  icon: Icons.add,
                  label: AppStrings.addFunds,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WalletScreen()),
                  ),
                ),
                const SizedBox(width: 12),
                _ActionButton(
                  icon: Icons.search,
                  label: 'Browse Loans',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InvestScreen()),
                  ),
                ),
                const SizedBox(width: 12),
                _ActionButton(
                  icon: Icons.history,
                  label: 'History',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TransactionHistoryScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Available loans to invest
            Text(
              'Available Loan Requests',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            if (loanProvider.pendingLoans.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'No loan requests available',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...loanProvider.pendingLoans.map(
                (loan) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.request_page),
                    ),
                    title: Text(AppUtils.formatCurrency(loan.amount)),
                    subtitle: Text(
                      'Funded: ${loan.fundingPercentage.toStringAsFixed(0)}% • ${loan.durationDays} days',
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const InvestScreen()),
                      ),
                      child: const Text('Invest'),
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
