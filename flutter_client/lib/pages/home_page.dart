import 'package:flutter/material.dart';

import '../models/goal_model.dart';
import '../models/transaction_model.dart';
import '../services/api_client.dart';
import '../state/auth_controller.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.authController,
    required this.apiClient,
  });

  final AuthController authController;
  final ApiClient apiClient;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isLoading = true;
  String? _errorMessage;
  List<GoalModel> _goals = const [];
  List<TransactionModel> _transactions = const [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        widget.apiClient.get('/api/goals'),
        widget.apiClient.get('/api/transactions'),
      ]);

      final rawGoals = results[0];
      final rawTransactions = results[1];

      final goals = rawGoals is List
          ? rawGoals
              .whereType<Map<String, dynamic>>()
              .map(GoalModel.fromJson)
              .toList()
          : <GoalModel>[];

      final transactions = rawTransactions is List
          ? rawTransactions
              .whereType<Map<String, dynamic>>()
              .map(TransactionModel.fromJson)
              .toList()
          : <TransactionModel>[];

      if (!mounted) return;
      setState(() {
        _goals = goals;
        _transactions = transactions;
      });
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data. Silakan coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _formatRupiah(double value) {
    final rounded = value.round();
    final absStr = rounded.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < absStr.length; i++) {
      if (i > 0 && (absStr.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(absStr[i]);
    }
    return rounded < 0 ? '-Rp ${buffer.toString()}' : 'Rp ${buffer.toString()}';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.authController.displayName;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          userName != null ? 'FinMate • $userName' : 'FinMate',
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadData,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () => widget.authController.logout(),
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Goals (${_goals.length})'),
          const SizedBox(height: 8),
          if (_goals.isEmpty)
            _buildEmptyCard('Belum ada goal.')
          else
            ..._goals.map(_buildGoalCard),
          const SizedBox(height: 24),
          _buildSectionHeader('Transactions (${_transactions.length})'),
          const SizedBox(height: 8),
          if (_transactions.isEmpty)
            _buildEmptyCard('Belum ada transaksi.')
          else
            ..._transactions.map(_buildTransactionTile),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(message),
            TextButton(
              onPressed: _loadData,
              child: const Text('Muat Ulang'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(GoalModel goal) {
    final percent = (goal.progress * 100).round();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    goal.title.isEmpty ? 'Tanpa Judul' : goal.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(goal.category.toUpperCase()),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${_formatRupiah(goal.currentAmount)} / ${_formatRupiah(goal.targetAmount)} ($percent%)',
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: goal.progress),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTile(TransactionModel transaction) {
    final color = transaction.isIncome ? Colors.green.shade700 : Colors.red.shade700;
    final prefix = transaction.isIncome ? '+' : '-';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(transaction.name.isEmpty ? 'Transaksi' : transaction.name),
        subtitle: Text('${transaction.category} • ${_formatDate(transaction.date)}'),
        trailing: Text(
          '$prefix ${_formatRupiah(transaction.amount)}',
          style: TextStyle(fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );
  }
}
