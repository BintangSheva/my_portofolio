import '../models/transaction_model.dart';
import 'api_client.dart';

class TransactionService {
  const TransactionService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<TransactionModel>> getTransactions() async {
    final response = await _apiClient.get('/api/transactions');
    if (response is! List) return const [];
    return response
        .whereType<Map<String, dynamic>>()
        .map(TransactionModel.fromJson)
        .toList();
  }

  Future<TransactionModel> createTransaction({
    required String name,
    required double amount,
    required DateTime date,
    required String type,
    String? category,
  }) async {
    final payload = TransactionModel.toCreatePayload(
      name: name,
      amount: amount,
      date: date,
      type: type,
      category: category,
    );
    final response = await _apiClient.post('/api/transactions', body: payload);
    if (response is Map<String, dynamic>) {
      return TransactionModel.fromJson(response);
    }
    throw const ApiException('Respons pembuatan transaksi tidak valid.');
  }

  Future<void> deleteTransaction(String transactionId) async {
    await _apiClient.delete('/api/transactions/$transactionId');
  }
}
