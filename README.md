  DailyMint – Peer-to-Peer Micro Financing App

DailyMint is a peer-to-peer micro-lending mobile application where investors can fund small loans and borrowers repay them through daily repayments over a fixed loan period.

The purpose of this project is to build a functional prototype demonstrating the micro-lending workflow before integrating real financial systems.

---

Project Goal

The goal of this project is to simulate a micro-financing platform where:

- Investors provide capital
- Borrowers receive small loans
- Repayments occur daily
- Investors earn proportional returns

This prototype focuses on workflow simulation, wallet transactions, and loan repayment logic.

No real payments or banking integrations are used in this prototype.

---

Core Concept

The application operates using a peer-to-peer lending model.

Investor → Funds Loan → Borrower
Borrower → Repays Daily → Investors receive returns

Loan duration is fixed at 100 days.

Repayments are deducted automatically once per day.

---

User Roles

Investor

Investors provide funds for loans and earn interest through daily repayments.

Capabilities:

- Create account
- Add funds to wallet (simulation)
- Browse available loans
- Invest in loan requests
- Track investments
- Receive daily repayment distributions
- View transaction history

---

Borrower

Borrowers request loans and repay them daily.

Capabilities:

- Create account
- Deposit a required security amount
- Request a loan
- Receive funds once loan is fully funded
- Track loan repayment progress
- Receive repayment notifications

---

Security Deposit Rule

Before requesting a loan, a borrower must deposit ₹3500 into their wallet.

Purpose:

- Acts as a repayment buffer
- Allows the system to deduct repayments automatically
- Prevents immediate default

If the wallet balance becomes low, the borrower receives a notification.

---

Loan Model

Example Loan:

Loan Amount: ₹10,000
Loan Duration: 100 Days

Daily repayment consists of:

Principal repayment = 1% of loan amount
Interest per day = 0.25% – 0.5%

Example Calculation:

Principal repayment
₹10,000 × 1% = ₹100

Interest repayment (0.25%)
₹10,000 × 0.25% = ₹25

Total daily repayment
₹125

Total paid over 100 days
₹12,500

---

Multi-Investor Funding

Loans can be funded by multiple investors.

Example:

Loan Request: ₹10,000

Investor A: ₹6,000
Investor B: ₹4,000

Daily repayment: ₹125

Distribution:

Investor A receives ₹75
Investor B receives ₹50

Repayments are distributed proportionally based on investment share.

---

Core System Workflow

1. Borrower creates loan request
2. Investors fund the loan
3. Loan becomes active
4. Daily repayment is deducted from borrower wallet
5. Repayment is distributed to investors
6. Transactions are recorded
7. Loan completes after 100 days

---

Prototype Limitations

This project is a simulation prototype.

The following are NOT included:

- Real bank payments
- UPI integrations
- KYC verification
- RBI compliance
- Escrow systems

These features will be added in later stages.

---

App Features

Authentication

- User signup
- Login
- Role selection (Investor or Borrower)

Investor Features

- Investor dashboard
- Wallet balance display
- Browse loan requests
- Invest in loans
- Investment tracking
- Earnings dashboard

Borrower Features

- Borrower dashboard
- Wallet management
- Loan request creation
- Repayment tracking

System Features

- Loan funding progress
- Daily repayment deduction
- Automatic investor distribution
- Transaction history
- Notification system

---

Tech Stack

Frontend
Flutter

State Management
Provider / Riverpod

Backend (Prototype Simulation)
Local service layer

Database
SQLite or Hive

Notifications
Firebase Cloud Messaging

---

Project Architecture

The project follows a modular feature-based architecture to maintain scalability.

Directory Structure:

lib/

core/
constants
themes
utilities

models/
user_model.dart
loan_model.dart
investment_model.dart
transaction_model.dart

services/
auth_service.dart
loan_service.dart
wallet_service.dart
repayment_service.dart

providers/
auth_provider.dart
loan_provider.dart
wallet_provider.dart

features/

auth/
investor/
borrower/
wallet/
loans/
transactions/

widgets/

---

Repayment Engine Logic

The application simulates a daily repayment engine.

Each day the system:

1. Identifies active loans
2. Deducts daily repayment from borrower wallet
3. Calculates investor shares
4. Distributes funds
5. Records transactions
6. Sends notifications

Pseudo Logic:

for each active loan
 deduct repayment from borrower wallet
 calculate investor share
 credit investor wallets
 log transaction

---

UI Components

The app uses a fintech dashboard design with:

- balance cards
- loan progress bars
- earnings charts
- transaction lists
- wallet interface

Material Design guidelines are followed.

---

Future Improvements

After prototype validation the following will be added:

- Payment gateway integration
- UPI autopay
- Aadhaar KYC verification
- Credit scoring system
- Fraud detection
- RBI compliance

---

Purpose of This Repository

This repository exists to:

- demonstrate a micro-lending workflow
- simulate a P2P lending system
- test financial transaction logic
- prototype a fintech startup idea

---

License

This project is currently for research and prototype development purposes.


----
Project Structure :- 


lib/

main.dart

core/
  constants/
  theme/
  utils/

models/
  user_model.dart
  loan_model.dart
  investment_model.dart
  transaction_model.dart

services/
  auth_service.dart
  loan_service.dart
  wallet_service.dart
  repayment_service.dart

providers/
  auth_provider.dart
  loan_provider.dart
  wallet_provider.dart

features/

  auth/
    login_screen.dart
    signup_screen.dart

  investor/
    investor_dashboard.dart
    invest_screen.dart
    earnings_screen.dart

  borrower/
    borrower_dashboard.dart
    loan_request_screen.dart
    repayment_screen.dart

  wallet/
    wallet_screen.dart

  transactions/
    transaction_history.dart

widgets/
  balance_card.dart
  loan_card.dart
  transaction_tile.dart

# FEATURES ADDED NOW 
# feature no 1
FEATURE: Loan Status System

Add a loan lifecycle management system for the DailyMint application.

Each loan must have a status field that tracks the current stage of the loan.

Loan Status Types:

Pending
Funding
Active
Completed
Defaulted
Cancelled

Status Definitions:

Pending
The borrower has created a loan request but it has not yet been approved or published.

Funding
The loan request is visible in the loan marketplace and investors can fund it.

Active
The loan is fully funded and the repayment cycle has started.

Completed
The borrower has successfully repaid the loan after the full repayment duration.

Defaulted
The borrower failed to repay the loan after missing payments for more than 7 days.

Cancelled
The borrower cancelled the loan request before funding was completed.

Model Updates:

Update the Loan model with:

status
created_date
start_date
end_date

System Behavior:

When a borrower creates a loan request → status = Pending

When the loan is visible to investors → status = Funding

When total funding reaches the required loan amount → status = Active

When repayment days reach the full duration (100 days) → status = Completed

If borrower misses repayments for more than 7 days → status = Defaulted

If borrower cancels request before funding completion → status = Cancelled

UI Behavior:

Display loan status badges on:

Loan marketplace cards
Investor dashboard
Borrower dashboard
Loan detail screen

Example:

Status: Funding
Status: Active
Status: Completed

# feature no 2
FEATURE: Loan Funding Progress

Implement a loan funding progress tracking system in the DailyMint application.

This feature allows investors to see how much of a loan has already been funded.

Model Updates:

Add the following fields to the Loan model:

total_amount
funded_amount
remaining_amount
funding_percentage

Funding Logic:

funded_amount increases when investors invest in the loan.

remaining_amount = total_amount - funded_amount

funding_percentage = (funded_amount / total_amount) × 100

Example:

Loan amount = ₹10,000

Investor A invests ₹4,000
Investor B invests ₹2,000

funded_amount = ₹6,000
remaining_amount = ₹4,000
funding_percentage = 60%

System Behavior:

When funding_percentage reaches 100%:

Loan status automatically changes from Funding → Active.

UI Requirements:

Loan marketplace cards must display:

Loan amount
Funded amount
Remaining amount
Funding progress bar
Funding percentage

Example card layout:

Loan Amount: ₹10,000
Funded: ₹6,000
Remaining: ₹4,000
Progress: 60%

Include a horizontal progress bar that visually represents the funding percentage.


# feature no 3
FEATURE: Repayment Progress Tracking

Add repayment progress tracking for active loans in the DailyMint application.

Loan duration is fixed at 100 days.

The system automatically deducts a daily repayment from the borrower wallet.

Model Updates:

Add the following fields to the Loan model:

total_days
days_completed
daily_repayment
total_repaid
remaining_balance

Repayment Logic:

Each day when the repayment engine runs:

days_completed increases by 1
total_repaid increases by the daily repayment amount

remaining_balance = loan_amount - principal_repaid

Example:

Loan Amount: ₹10,000

Daily repayment: ₹125

After 25 days:

days_completed = 25
total_repaid = ₹3,125
remaining_balance = ₹6,875

UI Requirements:

Borrower Dashboard must display:

Active loan amount
Daily repayment amount
Days completed
Remaining days
Repayment progress bar

Example display:

Loan: ₹10,000
Day: 25 / 100
Total Repaid: ₹3,125
Remaining Balance: ₹6,875

Investor Dashboard must display:

Active investments
Repayment received
Loan completion progress

Use a progress bar showing percentage of loan completion.

repayment_progress = (days_completed / total_days) × 100


# feature 4:-
FEATURE: Secure Account Creation with Wallet and KYC Verification

Implement a secure account creation system for the DailyMint application.
The goal is to allow users to create an account, complete identity verification (KYC), and automatically generate a wallet that will be used for all financial transactions within the platform.

---

ACCOUNT CREATION FLOW

Step 1 – User Registration

Users must create an account using the following information:

• Full Name
• Email Address
• Phone Number
• Password
• User Role (Investor or Borrower)

Password must follow strong security rules:

• Minimum 8 characters
• Include uppercase and lowercase letters
• Include numbers and special characters

---

Step 2 – Email OTP Verification

After the user submits the registration form:

• Generate a One-Time Password (OTP)
• Send OTP to the registered email address
• The user must enter the OTP to verify their email

Rules:

• OTP should expire in 5 minutes
• Maximum 3 attempts allowed
• If verification fails, the user must request a new OTP

Once OTP is verified, proceed to KYC verification.

---

Step 3 – KYC Verification

Users must complete identity verification before accessing financial features.

Required KYC documents:

• Aadhaar Number
• PAN Card Number

Validation rules:

• Aadhaar must be a valid 12-digit number
• PAN must follow Indian PAN format (ABCDE1234F)

The system should verify the format and store the encrypted values securely.

Optional future integration:

• Aadhaar verification API
• PAN verification service

Once KYC is completed, mark user status as:

KYC_STATUS = VERIFIED

Users cannot invest or borrow until KYC is verified.

---

Step 4 – Wallet Account Creation

After successful KYC verification, automatically create a digital wallet for the user.

Wallet properties:

• wallet_id
• user_id
• wallet_balance
• wallet_status
• created_date

Initial wallet balance:

₹0

Wallet Purpose:

Investor

• Add funds to wallet
• Invest in loans
• Receive repayment earnings

Borrower

• Maintain security deposit (₹3500 minimum)
• Repay daily loan installments
• Track repayment deductions

All financial transactions must pass through the wallet system.

---

WALLET OPERATIONS

The wallet should support the following actions:

Add Funds (simulation or payment gateway later)
Deduct Repayments
Transfer Earnings to Investor
Transaction Logging

Transaction history should record:

• transaction_id
• user_id
• amount
• transaction_type
• timestamp

Transaction types:

DEPOSIT
INVESTMENT
LOAN_DISBURSEMENT
REPAYMENT
EARNINGS

---

SECURITY REQUIREMENTS

Implement strong security measures:

• Password hashing using bcrypt
• Encrypted storage for Aadhaar and PAN data
• OTP verification before account activation
• JWT-based authentication for login sessions

Session timeout:

30 minutes of inactivity.

---

DATABASE MODELS

User Table

id
name
email
phone
password_hash
role (investor / borrower)
kyc_status
created_at

Wallet Table

wallet_id
user_id
wallet_balance
wallet_status
created_at

KYC Table

kyc_id
user_id
aadhaar_number
pan_number
verification_status

Transaction Table

transaction_id
wallet_id
amount
transaction_type
timestamp

---

USER EXPERIENCE REQUIREMENTS

Create the following UI screens:

Signup Screen
OTP Verification Screen
KYC Verification Screen
Wallet Created Confirmation Screen

Once completed, redirect user to the appropriate dashboard:

Investor → Investor Dashboard
Borrower → Borrower Dashboard

---

GOAL

This feature should ensure:

• secure user registration
• verified identity through KYC
• automatic wallet creation
• safe financial transactions

This system forms the foundation for all lending and investment operations within the DailyMint platform.
