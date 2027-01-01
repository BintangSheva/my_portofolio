import 'package:flutter/material.dart';

import '../models/goal_model.dart';
import '../models/transaction_model.dart';
import '../services/api_client.dart';
import '../services/goal_service.dart';
import '../services/transaction_service.dart';
import '../state/auth_controller.dart';
import 'dashboard_page.dart';
import 'planner_page.dart';
import 'settings_page.dart';
import 'transactions_page.dart';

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
  late final GoalService _goalService;
  late final TransactionService _transactionService;

  int _selectedIndex = 0;
  bool _isLoading = true;
  String? _errorMessage;
  List<GoalModel> _goals = const [];
  List<TransactionModel> _transactions = const [];

  @override
  void initState() {
    super.initState();
    _goalService = GoalService(widget.apiClient);
    _transactionService = TransactionService(widget.apiClient);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _goalService.fetchGoals(),
        _transactionService.getTransactions(),
      ]);

      final goals = results[0] as List<GoalModel>;
      final transactions = results[1] as List<TransactionModel>;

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

  String get _pageTitle {
    switch (_selectedIndex) {
      case 0:
        return 'Dashboard';
      case 1:
        return 'Planner / Goals';
      case 2:
        return 'Transactions';
      case 3:
        return 'Settings';
      default:
        return 'FinMate';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pageTitle),
        actions: [
          if (_selectedIndex != 3)
            IconButton(
              onPressed: _isLoading ? null : _loadData,
              tooltip: 'Muat ulang',
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 3) {
      return SettingsPage(authController: widget.authController);
    }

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
              Text(_errorMessage!, textAlign: TextAlign.center),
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

    switch (_selectedIndex) {
      case 0:
        return DashboardPage(
          goals: _goals,
          transactions: _transactions,
          onRefresh: _loadData,
        );
      case 1:
        return PlannerPage(
          goals: _goals,
          goalService: _goalService,
          onRefresh: _loadData,
        );
      case 2:
        return TransactionsPage(
          transactions: _transactions,
          transactionService: _transactionService,
          onRefresh: _loadData,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
