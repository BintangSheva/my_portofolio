import 'package:flutter/material.dart';

import '../models/goal_model.dart';
import '../services/api_client.dart';
import '../services/goal_service.dart';
import '../utils/formatters.dart';

class PlannerPage extends StatefulWidget {
  const PlannerPage({
    super.key,
    required this.goals,
    required this.goalService,
    required this.onRefresh,
  });

  final List<GoalModel> goals;
  final GoalService goalService;
  final Future<void> Function() onRefresh;

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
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

  Future<void> _openCreateDialog() async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    final deadlineController = TextEditingController();
    final colorController = TextEditingController();
    final iconController = TextEditingController();
    var category = 'lifestyle';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Goal Baru'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(labelText: 'Judul'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Judul wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: targetController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Target Nominal (Rp)',
                        ),
                        validator: (v) {
                          final amount = double.tryParse((v ?? '').trim());
                          if (amount == null || amount < 1) {
                            return 'Masukkan angka minimal 1';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        decoration:
                            const InputDecoration(labelText: 'Kategori'),
                        items: const [
                          DropdownMenuItem(
                            value: 'lifestyle',
                            child: Text('Lifestyle'),
                          ),
                          DropdownMenuItem(
                            value: 'emergency',
                            child: Text('Emergency'),
                          ),
                          DropdownMenuItem(
                            value: 'future',
                            child: Text('Future'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: deadlineController,
                        decoration: const InputDecoration(
                          labelText: 'Deadline (opsional, mis. 2027-12-31)',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: colorController,
                        decoration: const InputDecoration(
                          labelText: 'Warna (opsional, mis. #3b82f6)',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: iconController,
                        decoration: const InputDecoration(
                          labelText: 'Icon (opsional)',
                        ),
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
      await _createGoal(
        title: titleController.text,
        targetAmount: double.parse(targetController.text.trim()),
        deadline: deadlineController.text,
        category: category,
        color: colorController.text,
        icon: iconController.text,
      );
    }

    titleController.dispose();
    targetController.dispose();
    deadlineController.dispose();
    colorController.dispose();
    iconController.dispose();
  }

  Future<void> _createGoal({
    required String title,
    required double targetAmount,
    required String deadline,
    required String category,
    required String color,
    required String icon,
  }) async {
    setState(() => _isMutating = true);
    try {
      await widget.goalService.createGoal(
        title: title,
        targetAmount: targetAmount,
        deadline: deadline,
        category: category,
        color: color,
        icon: icon,
      );
      _showSnack('Goal berhasil ditambahkan.');
      await widget.onRefresh();
    } on ApiException catch (e) {
      if (e.isUnauthorized) return;
      _showSnack(e.message, isError: true);
    } catch (_) {
      _showSnack('Gagal menambahkan goal.', isError: true);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _openAddSavingsDialog(GoalModel goal) async {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Tabung: ${goal.title}'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Nominal Tambahan (Rp)',
              ),
              validator: (v) {
                final amount = double.tryParse((v ?? '').trim());
                if (amount == null || amount < 0.01) {
                  return 'Nominal minimal 0.01';
                }
                return null;
              },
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
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final parsed = double.parse(amountController.text.trim());
      setState(() => _isMutating = true);
      try {
        await widget.goalService.addSavings(goalId: goal.id, amount: parsed);
        _showSnack('Tabungan berhasil ditambahkan.');
        await widget.onRefresh();
      } on ApiException catch (e) {
        if (e.isUnauthorized) return;
        _showSnack(e.message, isError: true);
      } catch (_) {
        _showSnack('Gagal menambah tabungan.', isError: true);
      } finally {
        if (mounted) setState(() => _isMutating = false);
      }
    }

    amountController.dispose();
  }

  Future<void> _confirmDelete(GoalModel goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Goal'),
        content: Text('Yakin hapus goal "${goal.title}"?'),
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
      await widget.goalService.deleteGoal(goal.id);
      _showSnack('Goal berhasil dihapus.');
      await widget.onRefresh();
    } on ApiException catch (e) {
      if (e.isUnauthorized) return;
      _showSnack(e.message, isError: true);
    } catch (_) {
      _showSnack('Gagal menghapus goal.', isError: true);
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
                'Planner / Goals (${widget.goals.length})',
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
            child: widget.goals.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Belum ada goal.'),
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
                    itemCount: widget.goals.length,
                    itemBuilder: (context, index) {
                      final goal = widget.goals[index];
                      final percent = (goal.progress * 100).round();
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      goal.title.isEmpty
                                          ? 'Tanpa Judul'
                                          : goal.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Chip(
                                    label: Text(goal.category.toUpperCase()),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${formatRupiah(goal.currentAmount)} / ${formatRupiah(goal.targetAmount)} ($percent%)',
                              ),
                              if (goal.deadline.isNotEmpty)
                                Text(
                                  'Deadline: ${goal.deadline}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              if (goal.color.isNotEmpty || goal.icon.isNotEmpty)
                                Text(
                                  'Meta: ${[
                                    if (goal.color.isNotEmpty) 'color=${goal.color}',
                                    if (goal.icon.isNotEmpty) 'icon=${goal.icon}',
                                  ].join(', ')}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(value: goal.progress),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: _isMutating
                                        ? null
                                        : () => _openAddSavingsDialog(goal),
                                    icon: const Icon(Icons.savings_outlined),
                                    label: const Text('Tabung'),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    onPressed: _isMutating
                                        ? null
                                        : () => _confirmDelete(goal),
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('Hapus'),
                                  ),
                                ],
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
