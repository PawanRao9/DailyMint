/// String constants used across the app
library;

class AppStrings {
  AppStrings._();

  // Auth
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String fullName = 'Full Name';
  static const String selectRole = 'Select Role';
  static const String investor = 'Investor';
  static const String borrower = 'Borrower';

  // Dashboard
  static const String investorDashboard = 'Investor Dashboard';
  static const String borrowerDashboard = 'Borrower Dashboard';
  static const String walletBalance = 'Wallet Balance';
  static const String totalInvested = 'Total Invested';
  static const String totalEarnings = 'Total Earnings';
  static const String activeLoan = 'Active Loan';
  static const String repaymentProgress = 'Repayment Progress';

  // Loan
  static const String requestLoan = 'Request Loan';
  static const String investInLoan = 'Invest in Loan';
  static const String loanAmount = 'Loan Amount';
  static const String loanDuration = 'Loan Duration (100 days)';
  static const String dailyRepayment = 'Daily Repayment';
  static const String fundingProgress = 'Funding Progress';

  // Wallet
  static const String addFunds = 'Add Funds';
  static const String withdrawFunds = 'Withdraw Funds';
  static const String securityDeposit = 'Security Deposit';

  // Transactions
  static const String transactionHistory = 'Transaction History';
  static const String noTransactions = 'No transactions yet';

  // Notifications
  static const String lowBalanceWarning = 'Your wallet balance is running low. Please add funds to avoid missed repayments.';
  static const String loanFunded = 'Your loan has been fully funded!';
  static const String repaymentDeducted = 'Daily repayment has been deducted.';
}
