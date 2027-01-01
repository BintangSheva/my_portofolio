class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
  });

  final String id;
  final String name;
  final double amount;
  final DateTime? date;
  final String type;
  final String category;

  bool get isIncome =>
      type == 'income' || category == 'income' || category == 'Pemasukan';

  static Map<String, dynamic> toCreatePayload({
    required String name,
    required double amount,
    required DateTime date,
    required String type,
    String? category,
  }) {
    final formattedDate =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final payload = <String, dynamic>{
      'name': name.trim(),
      'amount': amount,
      'date': formattedDate,
      'type': type,
    };

    final cleanCategory = category?.trim() ?? '';
    if (cleanCategory.isNotEmpty) {
      payload['category'] = cleanCategory;
    }

    return payload;
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawType = json['type']?.toString().trim() ?? '';
    final rawCategory = json['category']?.toString().trim() ?? '';

    return TransactionModel(
      id: (json['_id'] ?? json['id'] ?? '').toString().trim(),
      name: (json['name'] ?? '').toString().trim(),
      amount: _toDouble(json['amount']),
      date: _toDate(json['date']),
      type: rawType.isEmpty ? 'expense' : rawType,
      category: rawCategory.isEmpty ? 'Lainnya' : rawCategory,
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
