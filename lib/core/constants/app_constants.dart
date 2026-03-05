/// App-wide constant values for DailyMint
library;

class AppConstants {
  AppConstants._();

  // Loan configuration
  static const int loanDurationDays = 100;
  static const double principalRepaymentRate = 0.01; // 1% per day
  static const double minInterestRate = 0.0025; // 0.25% per day
  static const double maxInterestRate = 0.005; // 0.5% per day
  static const double defaultInterestRate = 0.0025;

  // Security deposit
  static const double securityDepositAmount = 3500.0;

  // Wallet
  static const double initialWalletBalance = 0.0;

  // App info
  static const String appName = 'DailyMint';
  static const String appVersion = '1.0.0';
  static const String currencySymbol = '₹';
}
