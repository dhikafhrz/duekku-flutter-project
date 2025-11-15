import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/transaction.dart'; // pastikan path sesuai (misal: lib/models/transaction.dart)

class WalletProvider with ChangeNotifier {
  // === VARIABEL ===
  double _balance = 0;
  double _target = 0;
  List<TransactionModel> _transactions = [];

  // Hive box name
  static const String txBoxName = 'transactionsBox';
  static const String balanceBoxName = 'walletBox';

  // === GETTER ===
  double get balance => _balance;
  double get currentBalance => _balance;
  double get target => _target;
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);

  // === INISIALISASI DARI HIVE ===
  Future<void> loadData() async {
    final txBox = await Hive.openBox<TransactionModel>(txBoxName);
    final balanceBox = await Hive.openBox(balanceBoxName);

    _transactions = txBox.values.toList();
    _balance = balanceBox.get('balance', defaultValue: 0.0);
    _target = balanceBox.get('target', defaultValue: 0.0);

    notifyListeners();
  }

  // === SIMPAN KE HIVE ===
  Future<void> _saveAll() async {
    final txBox = await Hive.openBox<TransactionModel>(txBoxName);
    final balanceBox = await Hive.openBox(balanceBoxName);

    // Simpan semua transaksi ulang (bisa dioptimalkan jika perlu)
    await txBox.clear();
    await txBox.addAll(_transactions);

    await balanceBox.put('balance', _balance);
    await balanceBox.put('target', _target);
  }

  // === TARGET ===
  void setTarget(double newTarget) {
    _target = newTarget;
    _saveAll();
    notifyListeners();
  }

  // === TAMBAH / KURANG SALDO ===
  void addAmount(double amount, {String note = ''}) {
    _balance += amount;
    _transactions.add(
      TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        amount: amount,
        isIncome: true,
        date: DateTime.now(),
        note: note,
      ),
    );
    _saveAll();
    notifyListeners();
  }

  void subtractAmount(double amount, {String note = ''}) {
    if (amount <= _balance) {
      _balance -= amount;
      _transactions.add(
        TransactionModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          amount: amount,
          isIncome: false,
          date: DateTime.now(),
          note: note,
        ),
      );
      _saveAll();
      notifyListeners();
    }
  }

  // === VERSI UMUM (bisa dipanggil dari add_transaction_screen) ===
  void addTransaction(String type, double amount, {String note = ''}) {
    if (type == 'income') {
      addAmount(amount, note: note);
    } else if (type == 'expense') {
      subtractAmount(amount, note: note);
    }
  }

  // === DATA GRAFIK ===

  // Total saldo bulanan
  Map<String, double> monthlyBalances() {
    final Map<String, double> result = {};
    for (var tx in _transactions) {
      final month = "${tx.date.month}-${tx.date.year}";
      result[month] = (result[month] ?? 0) +
          (tx.isIncome ? tx.amount : -tx.amount);
    }
    return result;
  }

  /// Total saldo harian
  Map<String, double> dailyBalances() {
    final Map<String, double> result = {};
    for (var tx in _transactions) {
      final key = "${tx.date.day}-${tx.date.month}-${tx.date.year}";
      result[key] = (result[key] ?? 0) + (tx.isIncome ? tx.amount : -tx.amount);
    }
    return result;
  }

  /// Total saldo mingguan
  Map<String, double> weeklyBalances() {
    final Map<String, double> result = {};
    for (var tx in _transactions) {
      final weekOfYear = _getWeekOfYear(tx.date);
      final key = "$weekOfYear-${tx.date.year}";
      result[key] = (result[key] ?? 0) + (tx.isIncome ? tx.amount : -tx.amount);
    }
    return result;
  }

  /// Total saldo tahunan
  Map<String, double> yearlyBalances() {
    final Map<String, double> result = {};
    for (var tx in _transactions) {
      final key = tx.date.year.toString();
      result[key] = (result[key] ?? 0) + (tx.isIncome ? tx.amount : -tx.amount);
    }
    return result;
  }

  /// Helper untuk menghitung minggu ke berapa dalam tahun
  int _getWeekOfYear(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysOffset = firstDayOfYear.weekday - 1;
    final firstMonday = firstDayOfYear.subtract(Duration(days: daysOffset));
    final difference = date.difference(firstMonday).inDays;
    return (difference / 7).ceil();
  }


  // === RESET SEMUA DATA ===
  Future<void> reset() async {
    _balance = 0;
    _target = 0;
    _transactions.clear();

    final txBox = await Hive.openBox<TransactionModel>(txBoxName);
    final balanceBox = await Hive.openBox(balanceBoxName);

    await txBox.clear();
    await balanceBox.clear();

    notifyListeners();
  }
}
