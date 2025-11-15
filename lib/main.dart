import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Import file lokal
import 'models/transaction.dart';
import 'providers/wallet_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/chart_screen.dart';
import 'screens/report_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔹 Inisialisasi Hive
  await Hive.initFlutter();
  Hive.registerAdapter(TransactionModelAdapter());

  // 🔹 Jalankan app
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WalletProvider()..loadData()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DUEK-KU',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme, // ⬅️ Gunakan tema global
      home: const SplashScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final walletProvider = Provider.of<WalletProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // LOGO di sebelah kiri
            Image.asset(
              'assets/images/logo-duek-ku-tok-removebg.png',
              height: 32, // ukuran logo di AppBar
            ),
            const SizedBox(width: 10),

            // TEKS di sebelah kanan logo
            const Text(
              'DUEK-KU',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChartScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await walletProvider.loadData();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Saldo Saat Ini:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Rp ${walletProvider.balance.toStringAsFixed(0)}',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: Colors.green),
            ),
            const SizedBox(height: 20),
            Text(
              'Riwayat Transaksi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            if (walletProvider.transactions.isEmpty)
              const Text('Belum ada transaksi.')
            else
              Column(
                children: walletProvider.transactions.reversed.map((tx) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: Icon(
                        tx.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                        color: tx.isIncome ? Colors.green : Colors.red,
                      ),
                      title: Text(
                        tx.note.isNotEmpty
                            ? tx.note
                            : (tx.isIncome ? 'Pemasukan' : 'Pengeluaran'),
                      ),
                      subtitle: Text(
                        '${tx.date.day}/${tx.date.month}/${tx.date.year}',
                      ),
                      trailing: Text(
                        (tx.isIncome ? '+ ' : '- ') +
                            'Rp ${tx.amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: tx.isIncome ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
