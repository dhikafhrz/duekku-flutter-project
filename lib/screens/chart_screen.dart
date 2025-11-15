import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/wallet_provider.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  String selectedRange = 'Bulanan'; // default pilihan

  Map<String, double> getData(WalletProvider wp) {
    switch (selectedRange) {
      case 'Harian':
        return wp.dailyBalances();
      case 'Mingguan':
        return wp.weeklyBalances();
      case 'Tahunan':
        return wp.yearlyBalances();
      case 'Bulanan':
      default:
        return wp.monthlyBalances();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wp = Provider.of<WalletProvider>(context);
    final dataMap = getData(wp);

    if (dataMap.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Grafik Tabungan')),
        body: const Center(child: Text('Belum ada data transaksi.')),
      );
    }

    // Sort key
    final sortedKeys = dataMap.keys.toList()..sort();
    final values = sortedKeys.map((k) => dataMap[k] ?? 0.0).toList();

    final labels = sortedKeys.map((k) {
      switch (selectedRange) {
        case 'Harian':
          // format: "dd-MM-yyyy"
          final parts = k.split('-');
          return parts.length == 3 ? parts[0] : k;
        case 'Mingguan':
          return 'Minggu ${k.split('-')[0]}';
        case 'Tahunan':
          return k; // misal "2025"
        case 'Bulanan':
        default:
          final parts = k.split('-');
          final m = int.tryParse(parts[0]) ?? 1;
          return DateFormat.MMM().format(DateTime(2020, m));
      }
    }).toList();

    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grafik Tabungan'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: DropdownButton<String>(
              value: selectedRange,
              underline: const SizedBox(),
              dropdownColor: Color(0xFF131425),
              items: const [
                DropdownMenuItem(value: 'Harian', child: Text('Harian')),
                DropdownMenuItem(value: 'Mingguan', child: Text('Mingguan')),
                DropdownMenuItem(value: 'Bulanan', child: Text('Bulanan')),
                DropdownMenuItem(value: 'Tahunan', child: Text('Tahunan')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => selectedRange = val);
              },
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: LineChart(
          LineChartData(
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= labels.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(labels[idx], style: const TextStyle(fontSize: 11)),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            ),
            minY: minY * 0.9,
            maxY: (maxY == minY) ? maxY + 1 : maxY * 1.1,
            gridData: FlGridData(show: true),
            borderData: FlBorderData(show: true),
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i])),
                isCurved: true,
                barWidth: 3,
                color: Colors.blue,
                dotData: FlDotData(show: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
