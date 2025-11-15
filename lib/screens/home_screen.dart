import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import 'add_transaction_screen.dart';
import 'chart_screen.dart';
import 'report_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final walletProvider = Provider.of<WalletProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo-duek-ku-tok-removebg.png',
              height: 32,
            ),
            const SizedBox(width: 10),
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
