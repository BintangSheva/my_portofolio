import 'package:flutter/material.dart';

import '../models/goal_model.dart';
import '../models/transaction_model.dart';
import '../utils/formatters.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.goals,
    required this.transactions,
    required this.onRefresh,
  });

  final List<GoalModel> goals;
  final List<TransactionModel> transactions;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    double totalIncome = 0;
    double totalExpense = 0;
    for (final trx in transactions) {
      if (trx.isIncome) {
        totalIncome += trx.amount;
      } else {
        totalExpense += trx.amount;
      }
    }
    final balance = totalIncome - totalExpense;
    final totalSavings =
        goals.fold<double>(0, (sum, goal) => sum + goal.currentAmount);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryCard(
            label: 'Saldo Bersih',
            value: formatRupiah(balance),
            color: balance >= 0 ? Colors.green.shade700 : Colors.red.shade700,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Pemasukan',
                  value: formatRupiah(totalIncome),
                  color: Colors.green.shade700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryCard(
                  label: 'Pengeluaran',
                  value: formatRupiah(totalExpense),
                  color: Colors.red.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _SummaryCard(
            label: 'Total Tabungan Goals (${goals.length})',
            value: formatRupiah(totalSavings),
            color: Colors.blue.shade700,
          ),
          const SizedBox(height: 20),
          const Text(
            'Ringkasan Goal Teratas',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (goals.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada goal. Tambahkan di tab Planner/Goals.'),
              ),
            )
          else
            ...goals.take(3).map((goal) {
              final percent = (goal.progress * 100).round();
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(goal.title.isEmpty ? 'Tanpa Judul' : goal.title),
                  subtitle: Text(
                    '${formatRupiah(goal.currentAmount)} / ${formatRupiah(goal.targetAmount)}',
                  ),
                  trailing: Text('$percent%'),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
