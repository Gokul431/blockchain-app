import 'package:flutter/foundation.dart';
import 'dart:math';

class Transaction {
  final String hash;
  final String receiver;
  final double amount;
  final DateTime timestamp;
  final String status;
  final String confirmations;

  Transaction({
    required this.hash,
    required this.receiver,
    required this.amount,
    required this.timestamp,
    required this.status,
    required this.confirmations,
  });
}

class WalletProvider with ChangeNotifier {
  double _balance = 10;  // Initial balance, can be fetched from an API
  final List<Transaction> _transactions = [];

  double get balance => _balance;
  List<Transaction> get transactions => List.unmodifiable(_transactions);

  // Simulate refreshing the balance (e.g., fetching it from an API or other source)
  void refreshBalance() {
    _balance = double.parse((_balance + Random().nextDouble() * 0.01).toStringAsFixed(8));
    notifyListeners();  // Notify listeners to update UI
  }

  // Simulate sending a transaction
  Future<void> sendTransaction(String receiver, double amount) async {
    if (amount <= 0 || amount > _balance) {
      throw Exception('Invalid amount or insufficient balance');
    }

    // Generate transaction hash
    final hash = _generateHash();

    // Create a pending transaction
    final transaction = Transaction(
      hash: hash,
      receiver: receiver,
      amount: -amount,
      timestamp: DateTime.now(),
      status: 'Pending',
      confirmations: '0/6',
    );

    // Add the transaction to the transaction list (at the end of the list)
    _transactions.add(transaction);
    notifyListeners();  // Notify listeners to update UI

    // Simulate the confirmation process
    for (int i = 1; i <= 6; i++) {
      await Future.delayed(const Duration(seconds: 2));

      final updatedTransaction = Transaction(
        hash: hash,
        receiver: receiver,
        amount: -amount,
        timestamp: transaction.timestamp,
        status: i == 6 ? 'Confirmed' : 'Pending',
        confirmations: '$i/6',
      );

      // Update the transaction's status in the list
      final index = _transactions.indexWhere((t) => t.hash == hash);
      if (index != -1) {
        _transactions[index] = updatedTransaction;
      }

      notifyListeners();  // Notify listeners to update UI
    }

    // Update balance after confirmation
    _balance -= amount;
    notifyListeners();  // Notify listeners to update UI
  }

  // Helper function to generate a random hash (simulating a transaction hash)
  String _generateHash() {
    const chars = '0123456789abcdef';
    final random = Random();
    return List.generate(64, (index) => chars[random.nextInt(chars.length)]).join();
  }
}
