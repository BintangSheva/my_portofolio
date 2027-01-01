import '../models/goal_model.dart';
import 'api_client.dart';

class GoalService {
  const GoalService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<GoalModel>> fetchGoals() async {
    final response = await _apiClient.get('/api/goals');
    if (response is! List) return const [];
    return response
        .whereType<Map<String, dynamic>>()
        .map(GoalModel.fromJson)
        .toList();
  }

  Future<GoalModel> createGoal({
    required String title,
    required double targetAmount,
    String? deadline,
    String? category,
    String? color,
    String? icon,
  }) async {
    final payload = GoalModel.toCreatePayload(
      title: title,
      targetAmount: targetAmount,
      deadline: deadline,
      category: category,
      color: color,
      icon: icon,
    );
    final response = await _apiClient.post('/api/goals', body: payload);
    if (response is Map<String, dynamic>) {
      return GoalModel.fromJson(response);
    }
    throw const ApiException('Respons pembuatan goal tidak valid.');
  }

  Future<GoalModel> addSavings({
    required String goalId,
    required double amount,
  }) async {
    final response = await _apiClient.put(
      '/api/goals/$goalId',
      body: {'addAmount': amount},
    );
    if (response is Map<String, dynamic>) {
      return GoalModel.fromJson(response);
    }
    throw const ApiException('Respons penambahan tabungan tidak valid.');
  }

  Future<void> deleteGoal(String goalId) async {
    await _apiClient.delete('/api/goals/$goalId');
  }
}
