import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../models/transaction.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final walletProvider = Provider.of<WalletProvider>(context);
    final transactions = walletProvider.transactions;
    final formatter = NumberFormat('#,###', 'id_ID');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Transaksi'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Saldo Saat Ini:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Rp ${formatter.format(walletProvider.balance)}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.green),
            ),
            const SizedBox(height: 16),
            const Text('Riwayat Transaksi:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Expanded(
              child: transactions.isEmpty
                  ? const Center(child: Text('Belum ada transaksi', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        // show newest first
                        final tx = transactions[transactions.length - 1 - index];
                        final isIncome = tx.isIncome;
                        final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(tx.date);
                        final title = tx.note.isNotEmpty ? tx.note : (isIncome ? 'Pemasukan' : 'Pengeluaran');

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                          child: ListTile(
                            leading: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                                color: isIncome ? Colors.green : Colors.red),
                            title: Text(title),
                            subtitle: Text(formattedDate),
                            trailing: Text(
                              '${isIncome ? '+ Rp ' : '- Rp '}${formatter.format(tx.amount)}',
                              style: TextStyle(color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
