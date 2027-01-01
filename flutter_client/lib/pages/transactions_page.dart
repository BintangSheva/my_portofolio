import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../utils/formatters.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({
    super.key,
    required this.transactions,
    required this.onRefresh,
  });

  final List<TransactionModel> transactions;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: transactions.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Belum ada transaksi.'),
                        TextButton(
                          onPressed: onRefresh,
                          child: const Text('Muat Ulang'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final trx = transactions[index];
                final color = trx.isIncome
                    ? Colors.green.shade700
                    : Colors.red.shade700;
                final prefix = trx.isIncome ? '+' : '-';

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(trx.name.isEmpty ? 'Transaksi' : trx.name),
                    subtitle: Text(
                      '${trx.category} • ${formatDate(trx.date)}',
                    ),
                    trailing: Text(
                      '$prefix ${formatRupiah(trx.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
