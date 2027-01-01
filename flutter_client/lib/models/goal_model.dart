class GoalHistoryEntry {
  const GoalHistoryEntry({required this.amount, this.date});

  final double amount;
  final DateTime? date;

  factory GoalHistoryEntry.fromJson(Map<String, dynamic> json) {
    return GoalHistoryEntry(
      amount: _toDouble(json['amount']),
      date: _toDate(json['date']),
    );
  }
}

class GoalModel {
  const GoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
    required this.category,
    required this.color,
    required this.icon,
    required this.history,
  });

  final String id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final String deadline;
  final String category;
  final String color;
  final String icon;
  final List<GoalHistoryEntry> history;

  double get progress {
    if (targetAmount <= 0) return 0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  static Map<String, dynamic> toCreatePayload({
    required String title,
    required double targetAmount,
    String? deadline,
    String? category,
    String? color,
    String? icon,
  }) {
    final payload = <String, dynamic>{
      'title': title.trim(),
      'targetAmount': targetAmount,
    };

    final cleanDeadline = deadline?.trim() ?? '';
    if (cleanDeadline.isNotEmpty) payload['deadline'] = cleanDeadline;

    final cleanCategory = category?.trim() ?? '';
    if (cleanCategory.isNotEmpty) payload['category'] = cleanCategory;

    final cleanColor = color?.trim() ?? '';
    if (cleanColor.isNotEmpty) payload['color'] = cleanColor;

    final cleanIcon = icon?.trim() ?? '';
    if (cleanIcon.isNotEmpty) payload['icon'] = cleanIcon;

    return payload;
  }

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    final rawHistory = json['history'];
    final historyItems = rawHistory is List
        ? rawHistory
            .whereType<Map<String, dynamic>>()
            .map(GoalHistoryEntry.fromJson)
            .toList()
        : <GoalHistoryEntry>[];

    final rawCategory = json['category']?.toString().trim() ?? '';

    return GoalModel(
      id: (json['_id'] ?? json['id'] ?? '').toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      targetAmount: _toDouble(json['targetAmount']),
      currentAmount: _toDouble(json['currentAmount']),
      deadline: (json['deadline'] ?? '').toString().trim(),
      category: rawCategory.isEmpty ? 'lifestyle' : rawCategory,
      color: (json['color'] ?? '').toString().trim(),
      icon: (json['icon'] ?? '').toString().trim(),
      history: historyItems,
    );
  }
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? 0;
  return 0;
}

DateTime? _toDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim());
  }
  return null;
}
