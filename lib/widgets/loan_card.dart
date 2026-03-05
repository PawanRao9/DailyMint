import 'package:flutter/material.dart';
import '../core/utils/app_utils.dart';
import '../models/loan_model.dart';

/// Reusable loan card widget showing loan details and funding progress

class LoanCard extends StatelessWidget {
  final LoanModel loan;
  final VoidCallback? onTap;

  const LoanCard({
    super.key,
    required this.loan,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Amount and status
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
                  _statusChip(loan.status),
                ],
              ),
              const SizedBox(height: 12),

              // Funding / repayment progress
              if (loan.status == LoanStatus.funding) ...[
                const Text('Funding Progress', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: loan.fundingProgress,
                  backgroundColor: Colors.grey[200],
                  color: Colors.orange,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Funded: ${AppUtils.formatCurrency(loan.fundedAmount)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      '${loan.fundingPercentage.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Remaining: ${AppUtils.formatCurrency(loan.remainingAmount)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ] else if (loan.status == LoanStatus.active) ...[
                const Text('Repayment Progress', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: loan.repaymentProgress,
                  backgroundColor: Colors.grey[200],
                  color: Colors.green,
                ),
                const SizedBox(height: 4),
                Text(
                  '${loan.repaymentsMade} / ${loan.durationDays} days',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],

              const SizedBox(height: 8),
              Text(
                'Daily: ${AppUtils.formatCurrency(loan.dailyRepayment)} • Created: ${AppUtils.formatDate(loan.createdAt)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(LoanStatus status) {
    Color color;
    switch (status) {
      case LoanStatus.pending:
        color = Colors.grey;
        break;
      case LoanStatus.funding:
        color = Colors.orange;
        break;
      case LoanStatus.active:
        color = Colors.green;
        break;
      case LoanStatus.completed:
        color = Colors.blue;
        break;
      case LoanStatus.defaulted:
        color = Colors.red;
        break;
      case LoanStatus.cancelled:
        color = Colors.grey;
        break;
    }

    return Chip(
      label: Text(
        status.name.toUpperCase(),
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide.none,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
