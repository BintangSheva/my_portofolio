import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/api_client.dart';
import '../services/transaction_service.dart';
import '../utils/formatters.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({
    super.key,
    required this.transactions,
    required this.transactionService,
    required this.onRefresh,
  });

  final List<TransactionModel> transactions;
  final TransactionService transactionService;
  final Future<void> Function() onRefresh;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  static const List<String> _expenseCategories = [
    'Makanan',
    'Transport',
    'Belanja',
    'Hiburan',
    'Tagihan',
    'Kesehatan',
    'Pendidikan',
    'Lainnya',
  ];

  static const List<String> _incomeCategories = [
    'Gaji',
    'Bonus',
    'Usaha',
    'Investasi',
    'Hadiah',
    'Lainnya',
  ];

  bool _isMutating = false;

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
  }

  void _handleApiError(ApiException error) {
    if (error.isUnauthorized) return;
    String message;
    switch (error.statusCode) {
      case 400:
        message = 'Validasi gagal (400): ${error.message}';
        break;
      case 403:
        message = 'Akses ditolak (403): ${error.message}';
        break;
      case 404:
        message = 'Data tidak ditemukan (404): ${error.message}';
        break;
      default:
        message = error.message;
    }
    _showSnack(message, isError: true);
  }

  Future<void> _openCreateDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    var type = 'expense';
    var category = _expenseCategories.first;
    var selectedDate = DateTime.now();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final categories =
                type == 'income' ? _incomeCategories : _expenseCategories;

            return AlertDialog(
              title: const Text('Tambah Transaksi'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration:
                            const InputDecoration(labelText: 'Keterangan'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Keterangan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration:
                            const InputDecoration(labelText: 'Nominal (Rp)'),
                        validator: (v) {
                          final amount = double.tryParse((v ?? '').trim());
                          if (amount == null || amount <= 0) {
                            return 'Nominal harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: type,
                        decoration: const InputDecoration(labelText: 'Tipe'),
                        items: const [
                          DropdownMenuItem(
                            value: 'expense',
                            child: Text('Pengeluaran'),
                          ),
                          DropdownMenuItem(
                            value: 'income',
                            child: Text('Pemasukan'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setDialogState(() {
                            type = value;
                            category = value == 'income'
                                ? _incomeCategories.first
                                : _expenseCategories.first;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        key: ValueKey('category_$type'),
                        initialValue: category,
                        decoration:
                            const InputDecoration(labelText: 'Kategori'),
                        items: categories
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tanggal: ${formatDate(selectedDate)}'),
                          TextButton(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: dialogContext,
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setDialogState(() => selectedDate = picked);
                              }
                            },
                            child: const Text('Pilih'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      await _createTransaction(
        name: nameController.text,
        amount: double.parse(amountController.text.trim()),
        date: selectedDate,
        type: type,
        category: category,
      );
    }

    nameController.dispose();
    amountController.dispose();
  }

  Future<void> _createTransaction({
    required String name,
    required double amount,
    required DateTime date,
    required String type,
    required String category,
  }) async {
    setState(() => _isMutating = true);
    try {
      await widget.transactionService.createTransaction(
        name: name,
        amount: amount,
        date: date,
        type: type,
        category: category,
      );
      _showSnack('Transaksi berhasil ditambahkan.');
      await widget.onRefresh();
    } on ApiException catch (e) {
      _handleApiError(e);
    } catch (_) {
      _showSnack('Gagal menambahkan transaksi.', isError: true);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _confirmDelete(TransactionModel trx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Transaksi'),
        content: Text('Yakin hapus transaksi "${trx.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isMutating = true);
    try {
      await widget.transactionService.deleteTransaction(trx.id);
      _showSnack('Transaksi berhasil dihapus.');
      await widget.onRefresh();
    } on ApiException catch (e) {
      _handleApiError(e);
    } catch (_) {
      _showSnack('Gagal menghapus transaksi.', isError: true);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transactions (${widget.transactions.length})',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: _isMutating ? null : _openCreateDialog,
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ],
          ),
        ),
        if (_isMutating) const LinearProgressIndicator(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: widget.transactions.isEmpty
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
                                onPressed: _isMutating
                                    ? null
                                    : () => widget.onRefresh(),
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
                    itemCount: widget.transactions.length,
                    itemBuilder: (context, index) {
                      final trx = widget.transactions[index];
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
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$prefix ${formatRupiah(trx.amount)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                              IconButton(
                                onPressed: _isMutating
                                    ? null
                                    : () => _confirmDelete(trx),
                                tooltip: 'Hapus',
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
