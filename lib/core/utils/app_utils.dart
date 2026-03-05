import 'package:intl/intl.dart';

/// Utility helpers used across the app

class AppUtils {
  AppUtils._();

  /// Format a number as Indian currency: ₹1,000.00
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  /// Format a date as 'dd MMM yyyy'
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  /// Format a date as 'dd MMM yyyy, hh:mm a'
  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  /// Calculate daily repayment amount
  static double calculateDailyRepayment({
    required double loanAmount,
    double interestRate = 0.0025,
  }) {
    final principal = loanAmount * 0.01; // 1% per day
    final interest = loanAmount * interestRate;
    return principal + interest;
  }

  /// Calculate investor share of daily repayment based on their funding proportion
  static double calculateInvestorShare({
    required double dailyRepayment,
    required double investedAmount,
    required double totalLoanAmount,
  }) {
    if (totalLoanAmount == 0) return 0;
    return dailyRepayment * (investedAmount / totalLoanAmount);
  }

  /// Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Validate password (min 6 characters)
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }
}
