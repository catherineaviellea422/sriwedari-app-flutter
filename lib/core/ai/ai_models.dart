class AiMessageTurn {
  const AiMessageTurn({
    required this.role,
    required this.text,
    this.source,
    this.recommendations = const [],
    this.highlights = const [],
    this.actions = const [],
    this.followUps = const [],
  });

  final String role; // 'user' | 'assistant'
  final String text;
  final String? source; // 'gemini' | 'fallback'
  final List<UserAiRecommendation> recommendations;
  final List<AdminAiHighlight> highlights;
  final List<AdminAiAction> actions;
  final List<String> followUps;

  Map<String, dynamic> toHistoryJson() => {
        'role': role,
        'text': text,
      };
}

class UserAiRecommendation {
  const UserAiRecommendation({
    required this.type,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.reason,
    required this.route,
  });

  final String type; // 'costume' | 'gallery' | 'event'
  final String id;
  final String title;
  final String subtitle;
  final String reason;
  final String route;

  factory UserAiRecommendation.fromJson(Map<String, dynamic> json) {
    return UserAiRecommendation(
      type: (json['type'] ?? 'costume').toString(),
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
      route: (json['route'] ?? '/dashboard').toString(),
    );
  }
}

class UserAiResponse {
  const UserAiResponse({
    required this.source,
    required this.model,
    required this.persona,
    required this.reply,
    required this.recommendations,
    required this.followUps,
  });

  final String source;
  final String model;
  final String persona;
  final String reply;
  final List<UserAiRecommendation> recommendations;
  final List<String> followUps;

  factory UserAiResponse.fromJson(Map<String, dynamic> json) {
    final recsRaw = json['recommendations'];
    final followRaw = json['followUps'];
    return UserAiResponse(
      source: (json['source'] ?? 'gemini').toString(),
      model: (json['model'] ?? 'gemini-2.5-flash').toString(),
      persona: (json['persona'] ?? 'Empu Sriwedari AI').toString(),
      reply: (json['reply'] ?? '').toString(),
      recommendations: recsRaw is List
          ? recsRaw
              .whereType<Map<String, dynamic>>()
              .map(UserAiRecommendation.fromJson)
              .toList()
          : const [],
      followUps: followRaw is List
          ? followRaw.map((e) => e.toString()).toList()
          : const [],
    );
  }
}

class AdminAiHighlight {
  const AdminAiHighlight({
    required this.title,
    required this.value,
    required this.tone,
  });

  final String title;
  final String value;
  final String tone; // 'info' | 'warning' | 'success'

  factory AdminAiHighlight.fromJson(Map<String, dynamic> json) {
    return AdminAiHighlight(
      title: (json['title'] ?? '').toString(),
      value: (json['value'] ?? '').toString(),
      tone: (json['tone'] ?? 'info').toString(),
    );
  }
}

class AdminAiAction {
  const AdminAiAction({
    required this.label,
    required this.route,
    required this.description,
  });

  final String label;
  final String route;
  final String description;

  factory AdminAiAction.fromJson(Map<String, dynamic> json) {
    return AdminAiAction(
      label: (json['label'] ?? '').toString(),
      route: (json['route'] ?? '/admin/dashboard').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class AdminAiResponse {
  const AdminAiResponse({
    required this.source,
    required this.model,
    required this.persona,
    required this.reply,
    required this.highlights,
    required this.actions,
    required this.followUps,
  });

  final String source;
  final String model;
  final String persona;
  final String reply;
  final List<AdminAiHighlight> highlights;
  final List<AdminAiAction> actions;
  final List<String> followUps;

  factory AdminAiResponse.fromJson(Map<String, dynamic> json) {
    final hlRaw = json['highlights'];
    final actRaw = json['actions'];
    final followRaw = json['followUps'];
    return AdminAiResponse(
      source: (json['source'] ?? 'gemini').toString(),
      model: (json['model'] ?? 'gemini-2.5-flash').toString(),
      persona: (json['persona'] ?? 'Kurator Sriwedari AI').toString(),
      reply: (json['reply'] ?? '').toString(),
      highlights: hlRaw is List
          ? hlRaw
              .whereType<Map<String, dynamic>>()
              .map(AdminAiHighlight.fromJson)
              .toList()
          : const [],
      actions: actRaw is List
          ? actRaw
              .whereType<Map<String, dynamic>>()
              .map(AdminAiAction.fromJson)
              .toList()
          : const [],
      followUps: followRaw is List
          ? followRaw.map((e) => e.toString()).toList()
          : const [],
    );
  }
}
