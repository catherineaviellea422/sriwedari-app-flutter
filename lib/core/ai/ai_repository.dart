import '../network/api_client.dart';
import 'ai_models.dart';

class AiRepository {
  const AiRepository({
    required ApiClient userApiClient,
    required ApiClient adminApiClient,
  })  : _userApi = userApiClient,
        _adminApi = adminApiClient;

  final ApiClient _userApi;
  final ApiClient _adminApi;

  Future<UserAiResponse> askUserAssistant({
    required String message,
    List<AiMessageTurn> history = const [],
    String contextRoute = '/dashboard',
  }) async {
    final res = await _userApi.post(
      '/user/ai/assistant',
      data: {
        'message': message,
        'contextRoute': contextRoute,
        'history': history.map((e) => e.toHistoryJson()).toList(),
      },
    );
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return UserAiResponse.fromJson(data);
    }
    return const UserAiResponse(
      source: 'fallback',
      model: 'gemini-2.5-flash',
      persona: 'Empu Sriwedari AI',
      reply: 'Maaf, data asisten belum tersedia saat ini.',
      recommendations: [],
      followUps: [],
    );
  }

  Future<AdminAiResponse> askAdminAssistant({
    String message = '',
    String mode = 'chat',
    List<AiMessageTurn> history = const [],
    String contextRoute = '/admin/dashboard',
  }) async {
    final res = await _adminApi.post(
      '/admin/ai/assistant',
      data: {
        'mode': mode,
        'message': message,
        'contextRoute': contextRoute,
        'history': history.map((e) => e.toHistoryJson()).toList(),
      },
    );
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      return AdminAiResponse.fromJson(data);
    }
    return const AdminAiResponse(
      source: 'fallback',
      model: 'gemini-2.5-flash',
      persona: 'Kurator Sriwedari AI',
      reply: 'Maaf, ringkasan asisten kurator belum tersedia saat ini.',
      highlights: [],
      actions: [],
      followUps: [],
    );
  }
}
