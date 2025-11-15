// ...existing code...
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';

class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});
  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final _ctrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final wp = Provider.of<WalletProvider>(context);
    _ctrl.text = wp.target.toString();
    final progress = wp.target > 0 ? (wp.currentBalance / wp.target).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Target Tabungan')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Text('Target: ${wp.target.toStringAsFixed(0)}  - Saldo saat ini: ${wp.currentBalance.toStringAsFixed(0)}'),
            const SizedBox(height: 12),
            TextField(
              controller: _ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Atur target tabungan'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(_ctrl.text) ?? 0;
                wp.setTarget(val);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Target disimpan')));
              },
              child: const Text('Simpan'),
            )
          ],
        ),
      ),
    );
  }
}
// ...existing code...