// Banking System OOP Challenge
// Problem Statement
// Design and implement a banking system in Dart that demonstrates all four pillars of ObjectOriented Programming. The system should support multiple account types with different
// rules and behaviors.
// Requirements
// 1. Create an abstract base class BankAccount that includes:
// • Private fields for account number, account holder name, and balance
// • Abstract methods for withdraw() and deposit()
// • A method to display account information
// • Proper encapsulation with getters/setters
// 2. Implement three types of accounts that inherit from BankAccount:
// SavingsAccount:
// • Minimum balance requirement of $500
// • 2% interest calculation method
// • Withdrawal limit of 3 transactions per month
// CheckingAccount:
// • No minimum balance
// • $35 overdraft fee if balance goes below $0
// • No withdrawal limits
// PremiumAccount:
// • Minimum balance of $10,000
// • 5% interest calculation
// • Unlimited free withdrawals
// 3. Create an interface/abstract class InterestBearing for accounts that earn interest
// 4. Implement a Bank class that can:
// • Create new accounts
// • Find accounts by account number
// • Transfer money between accounts
// • Generate reports of all accounts
// Expected Implementation Structure
// The complete implementation code is provided as a reference. Students should study this
// structure and understand how each OOP principle is demonstrated.

// Abstract base class demonstrating abstraction and encapsulation
abstract class BankAccount {
  final String _accountNumber;
  final String _accountHolder;
  double _balance;

  BankAccount(this._accountNumber, this._accountHolder, this._balance);

  // Getters and setters (Encapsulation)
  String get accountNumber => _accountNumber;
  String get accountHolder => _accountHolder;
  double get balance => _balance;

  set balance(double amount) {
    if (amount >= 0) {
      _balance = amount;
    } else {
      print("Balance cannot be negative.");
    }
  }

  // Abstract methods
  void deposit(double amount);
  void withdraw(double amount);

  // Display account info
  void displayInfo() {
    print('Account Number: $_accountNumber');
    print('Account Holder: $_accountHolder');
    print('Balance: \$$_balance');
  }

  // Transaction history
  List<String> transactionHistory = [];
}

// Interface for interest-bearing accounts
abstract class InterestBearing {
  double calculateInterest();
}

// Savings Account
class SavingsAccount extends BankAccount implements InterestBearing {
  static const double minBalance = 500;
  static const double interestRate = 0.02;
  int _monthlyWithdrawals = 0;
  static const int maxMonthlyWithdrawals = 3;

  SavingsAccount(String accNum, String holder, double balance)
    : super(accNum, holder, balance);

  @override
  void deposit(double amount) {
    if (amount <= 0) {
      print("Deposit must be positive.");
      return;
    }
    _balance += amount;
    transactionHistory.add('Deposited: \$${amount.toStringAsFixed(2)}');
  }

  @override
  void withdraw(double amount) {
    if (_monthlyWithdrawals >= maxMonthlyWithdrawals) {
      print("Monthly withdrawal limit reached.");
      return;
    }
    if (_balance - amount < minBalance) {
      print("Cannot withdraw. Minimum balance requirement of \$$minBalance.");
      return;
    }
    _balance -= amount;
    _monthlyWithdrawals++;
    transactionHistory.add('Withdrawn: \$${amount.toStringAsFixed(2)}');
  }

  @override
  double calculateInterest() {
    return _balance * interestRate;
  }
}

// Checking Account
class CheckingAccount extends BankAccount {
  static const double overdraftFee = 35;

  CheckingAccount(String accNum, String holder, double balance)
    : super(accNum, holder, balance);

  @override
  void deposit(double amount) {
    if (amount <= 0) {
      print("Deposit must be positive.");
      return;
    }
    _balance += amount;
    transactionHistory.add('Deposited: \$${amount.toStringAsFixed(2)}');
  }

  @override
  void withdraw(double amount) {
    _balance -= amount;
    if (_balance < 0) {
      _balance -= overdraftFee;
      print("Overdraft! Fee of \$$overdraftFee applied.");
    }
    transactionHistory.add('Withdrawn: \$${amount.toStringAsFixed(2)}');
  }
}

// Premium Account
class PremiumAccount extends BankAccount implements InterestBearing {
  static const double minBalance = 10000;
  static const double interestRate = 0.05;

  PremiumAccount(String accNum, String holder, double balance)
    : super(accNum, holder, balance);

  @override
  void deposit(double amount) {
    if (amount <= 0) {
      print("Deposit must be positive.");
      return;
    }
    _balance += amount;
    transactionHistory.add('Deposited: \$${amount.toStringAsFixed(2)}');
  }

  @override
  void withdraw(double amount) {
    if (_balance - amount < minBalance) {
      print("Cannot withdraw. Minimum balance of \$$minBalance required.");
      return;
    }
    _balance -= amount;
    transactionHistory.add('Withdrawn: \$${amount.toStringAsFixed(2)}');
  }

  @override
  double calculateInterest() {
    return _balance * interestRate;
  }
}

// Student Account (extension)
class StudentAccount extends BankAccount implements InterestBearing {
  static const double maxBalance = 5000;
  static const double interestRate = 0.01;

  StudentAccount(String accNum, String holder, double balance)
    : super(accNum, holder, balance);

  @override
  void deposit(double amount) {
    if (_balance + amount > maxBalance) {
      print("Cannot exceed max balance of \$$maxBalance.");
      return;
    }
    _balance += amount;
    transactionHistory.add('Deposited: \$${amount.toStringAsFixed(2)}');
  }

  @override
  void withdraw(double amount) {
    if (_balance - amount < 0) {
      print("Insufficient funds.");
      return;
    }
    _balance -= amount;
    transactionHistory.add('Withdrawn: \$${amount.toStringAsFixed(2)}');
  }

  @override
  double calculateInterest() {
    return _balance * interestRate;
  }
}

// Bank Class
class Bank {
  List<BankAccount> accounts = [];

  void createAccount(BankAccount account) {
    accounts.add(account);
    print("Account ${account.accountNumber} created successfully.");
  }

  BankAccount? findAccount(String accNum) {
    try {
      return accounts.firstWhere((acc) => acc.accountNumber == accNum);
    } catch (e) {
      return null; // Return null if not found
    }
  }

  void transfer(String fromAccNum, String toAccNum, double amount) {
    var fromAccount = findAccount(fromAccNum);
    var toAccount = findAccount(toAccNum);

    if (fromAccount == null || toAccount == null) {
      print("One or both accounts not found.");
      return;
    }

    fromAccount.withdraw(amount);
    toAccount.deposit(amount);
    print("Transferred \$$amount from $fromAccNum to $toAccNum.");
  }

  void generateReport() {
    print("\n--- Bank Accounts Report ---");
    for (var acc in accounts) {
      acc.displayInfo();
      print('Transaction History: ${acc.transactionHistory}\n');
    }
  }

  void applyMonthlyInterest() {
    for (var acc in accounts) {
      if (acc is InterestBearing) {
        double interest = (acc as dynamic).calculateInterest();
        acc.deposit(interest);
        acc.transactionHistory.add(
          'Interest Applied: \$${interest.toStringAsFixed(2)}',
        );
      }
    }
  }
}

// Example Usage
void main() {
  Bank bank = Bank();

  var savings = SavingsAccount("SA001", "Ankit", 1000);
  var checking = CheckingAccount("CA001", "Binnol", 500);
  var premium = PremiumAccount("PA001", "Pratik", 20000);
  var student = StudentAccount("ST001", "Nirjal", 2000);

  bank.createAccount(savings);
  bank.createAccount(checking);
  bank.createAccount(premium);
  bank.createAccount(student);

  savings.withdraw(200);
  checking.withdraw(600);
  premium.deposit(5000);
  student.deposit(3500); // Exceeds max, should fail

  bank.transfer("PA001", "CA001", 3000);

  bank.applyMonthlyInterest(); // Apply interest to interest-bearing accounts

  bank.generateReport();
}
