import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_exception.dart';
import '../providers/core_providers.dart';
import 'ai_models.dart';
import 'ai_repository.dart';

class AiSessionState {
  const AiSessionState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  final List<AiMessageTurn> messages;
  final bool isLoading;
  final String? error;

  AiSessionState copyWith({
    List<AiMessageTurn>? messages,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AiSessionState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class UserAiSessionNotifier extends Notifier<AiSessionState> {
  @override
  AiSessionState build() => const AiSessionState();

  void clearChat() {
    state = const AiSessionState();
  }

  Future<void> sendMessage(
    String message, {
    String contextRoute = '/dashboard',
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    final historySnapshot = List<AiMessageTurn>.from(state.messages);
    state = state.copyWith(
      messages: [
        ...state.messages,
        AiMessageTurn(role: 'user', text: trimmed),
      ],
      isLoading: true,
      clearError: true,
    );

    try {
      final response = await ref.read(aiRepositoryProvider).askUserAssistant(
            message: trimmed,
            history: historySnapshot,
            contextRoute: contextRoute,
          );
      state = state.copyWith(
        messages: [
          ...state.messages,
          AiMessageTurn(
            role: 'assistant',
            text: response.reply,
            source: response.source,
            recommendations: response.recommendations,
            followUps: response.followUps,
          ),
        ],
        isLoading: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal terhubung ke Empu Sriwedari AI. Periksa koneksi backend.',
      );
    }
  }
}

class AdminAiSessionNotifier extends Notifier<AiSessionState> {
  @override
  AiSessionState build() => const AiSessionState();

  void clearChat() {
    state = const AiSessionState();
  }

  Future<void> requestOperationalBrief({
    String contextRoute = '/admin/dashboard',
  }) async {
    if (state.isLoading) return;

    final historySnapshot = List<AiMessageTurn>.from(state.messages);
    state = state.copyWith(
      messages: [
        ...state.messages,
        const AiMessageTurn(
          role: 'user',
          text: 'Ringkas kondisi operasional & prioritas kurator hari ini',
        ),
      ],
      isLoading: true,
      clearError: true,
    );

    try {
      final response = await ref.read(aiRepositoryProvider).askAdminAssistant(
            mode: 'brief',
            history: historySnapshot,
            contextRoute: contextRoute,
          );
      state = state.copyWith(
        messages: [
          ...state.messages,
          AiMessageTurn(
            role: 'assistant',
            text: response.reply,
            source: response.source,
            highlights: response.highlights,
            actions: response.actions,
            followUps: response.followUps,
          ),
        ],
        isLoading: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat analisis Kurator AI. Pastikan sesi admin aktif.',
      );
    }
  }

  Future<void> sendMessage(
    String message, {
    String contextRoute = '/admin/dashboard',
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    final historySnapshot = List<AiMessageTurn>.from(state.messages);
    state = state.copyWith(
      messages: [
        ...state.messages,
        AiMessageTurn(role: 'user', text: trimmed),
      ],
      isLoading: true,
      clearError: true,
    );

    try {
      final response = await ref.read(aiRepositoryProvider).askAdminAssistant(
            mode: 'chat',
            message: trimmed,
            history: historySnapshot,
            contextRoute: contextRoute,
          );
      state = state.copyWith(
        messages: [
          ...state.messages,
          AiMessageTurn(
            role: 'assistant',
            text: response.reply,
            source: response.source,
            highlights: response.highlights,
            actions: response.actions,
            followUps: response.followUps,
          ),
        ],
        isLoading: false,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memproses instruksi Kurator AI. Coba lagi sebentar.',
      );
    }
  }
}

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepository(
    userApiClient: ref.watch(userApiClientProvider),
    adminApiClient: ref.watch(adminApiClientProvider),
  );
});

final userAiSessionProvider =
    NotifierProvider<UserAiSessionNotifier, AiSessionState>(
  UserAiSessionNotifier.new,
);

final adminAiSessionProvider =
    NotifierProvider<AdminAiSessionNotifier, AiSessionState>(
  AdminAiSessionNotifier.new,
);
