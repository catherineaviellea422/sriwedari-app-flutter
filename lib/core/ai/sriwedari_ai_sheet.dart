import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/sw_status_badge.dart';
import 'ai_models.dart';
import 'ai_providers.dart';

const Set<String> _adminShellRootRoutes = {
  AppRoutes.adminDashboard,
  AppRoutes.adminGallery,
  AppRoutes.adminOrders,
  AppRoutes.adminUsers,
  AppRoutes.adminSettings,
};

const List<String> _userStarterPrompts = [
  'Ceritakan sejarah Taman Sriwedari 1899 & Dewan Kurator',
  'Rekomendasikan busana adat Jawa yang stoknya tersedia',
  'Jadwal Wayang Orang terdekat, tarif VIP & cara pesan kursi',
  'Cek status pesanan, e-tiket & Poin Budaya saya',
];

const List<String> _adminStarterPrompts = [
  'Ringkas kondisi operasional & prioritas kurator hari ini',
  'Kostum mana saja yang stoknya paling menipis?',
  'Buatkan draf deskripsi puitis untuk koleksi tari baru',
  'Evaluasi kanal pembayaran QRIS vs VA & okupansi teater',
];

Future<void> showUserAiAssistantModal(
  BuildContext context, {
  String? contextRoute,
  String? initialPrompt,
}) async {
  final activeRoute = contextRoute ?? GoRouterState.of(context).uri.path;
  await _showAdaptiveAssistantModal(
    context,
    builder: (ctx) => _UserAiAssistantSheet(
      contextRoute: activeRoute,
      initialPrompt: initialPrompt,
    ),
  );
}

Future<void> showAdminAiAssistantModal(
  BuildContext context, {
  String? contextRoute,
  bool autoBriefOnOpen = true,
}) async {
  final activeRoute = contextRoute ?? GoRouterState.of(context).uri.path;
  await _showAdaptiveAssistantModal(
    context,
    builder: (ctx) => _AdminAiAssistantSheet(
      contextRoute: activeRoute,
      autoBriefOnOpen: autoBriefOnOpen,
    ),
  );
}

Future<void> _showAdaptiveAssistantModal(
  BuildContext context, {
  required WidgetBuilder builder,
}) async {
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 760) {
    await showDialog<void>(
      context: context,
      barrierColor: AppColors.modalScrim,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580, maxHeight: 700),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusHero),
            child: Material(
              color: AppColors.surface,
              child: builder(dialogCtx),
            ),
          ),
        ),
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: AppColors.modalScrim,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
      return AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: FractionallySizedBox(
          heightFactor: 0.9,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusHero),
            ),
            child: Material(
              color: AppColors.surface,
              child: builder(sheetCtx),
            ),
          ),
        ),
      );
    },
  );
}

/// Tombol AI ringkas pada TopBar agar dapat diakses dari halaman mana saja
/// tanpa menutupi elemen konten di layar kecil.
class SriwedariAiTopBarChip extends StatelessWidget {
  const SriwedariAiTopBarChip({
    super.key,
    required this.label,
    required this.tooltip,
    required this.onPressed,
    this.darkSurface = true,
  });

  final String label;
  final String tooltip;
  final VoidCallback onPressed;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final bg = darkSurface
        ? AppColors.gold.withValues(alpha: 0.16)
        : AppColors.brandGreen;
    const fg = AppColors.goldLight;
    final border = darkSurface
        ? AppColors.gold.withValues(alpha: 0.55)
        : AppColors.gold.withValues(alpha: 0.75);

    return Tooltip(
      message: tooltip,
      child: ScaleOnTap(
        pressedScale: 0.96,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome_rounded, size: 14, color: fg),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: AppTypography.labelSm(color: fg).copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu ajakan ringkas di Beranda User agar fitur Empu AI mudah ditemukan.
class SriwedariUserAiPromptBanner extends StatelessWidget {
  const SriwedariUserAiPromptBanner({
    super.key,
    required this.onOpenAi,
    required this.onQuickAsk,
  });

  final VoidCallback onOpenAi;
  final ValueChanged<String> onQuickAsk;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandGreenDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: AppColors.heroGreenGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: AppColors.goldLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Empu Sriwedari AI • Pemandu Budaya',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd(color: AppColors.brandGreenDark),
                    ),
                    Text(
                      'Tanya filosofi tari, rekomendasi kostum siap sewa, atau jadwal Wayang Orang.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMd(color: AppColors.textSubtle)
                          .copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const ValueKey('dash-open-empu-ai-btn'),
                onPressed: onOpenAi,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 15),
                label: const Text('Tanya AI'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandGreen,
                  side: BorderSide(color: AppColors.gold.withValues(alpha: 0.7)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _AiStarterChip(
                  label: 'Rekomendasi kostum acara',
                  onTap: () => onQuickAsk(_userStarterPrompts[0]),
                ),
                const SizedBox(width: 8),
                _AiStarterChip(
                  label: 'Jadwal & harga tiket VIP',
                  onTap: () => onQuickAsk(_userStarterPrompts[1]),
                ),
                const SizedBox(width: 8),
                _AiStarterChip(
                  label: 'Filosofi Bedhaya Ketawang',
                  onTap: () => onQuickAsk(_userStarterPrompts[2]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserAiAssistantSheet extends ConsumerStatefulWidget {
  const _UserAiAssistantSheet({
    required this.contextRoute,
    this.initialPrompt,
  });

  final String contextRoute;
  final String? initialPrompt;

  @override
  ConsumerState<_UserAiAssistantSheet> createState() =>
      _UserAiAssistantSheetState();
}

class _UserAiAssistantSheetState extends ConsumerState<_UserAiAssistantSheet> {
  @override
  void initState() {
    super.initState();
    final prompt = widget.initialPrompt?.trim();
    if (prompt != null && prompt.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(userAiSessionProvider.notifier)
            .sendMessage(prompt, contextRoute: widget.contextRoute);
      });
    }
  }

  void _navigateRecommendation(UserAiRecommendation rec) {
    Navigator.of(context).pop();
    if (rec.type == 'costume' ||
        rec.type == 'gallery' ||
        rec.route == AppRoutes.userBooking ||
        rec.route.startsWith('${AppRoutes.blog}/') ||
        rec.route == AppRoutes.aboutHistory ||
        rec.route == AppRoutes.aboutCurators) {
      context.push(rec.route);
    } else {
      context.go(rec.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(userAiSessionProvider);
    final notifier = ref.read(userAiSessionProvider.notifier);

    return _SharedAiSheetScaffold(
      badgeText: 'EMPU SRIWEDARI AI',
      title: 'Pemandu Lengkap Portal Pengunjung',
      subtitle: 'Tanya tarian, pentas, sejarah 1899, warta budaya, busana & akun Anda',
      emptyTitle: 'Sugeng Rawuh di Empu Sriwedari AI',
      emptyDescription:
          'Tanyakan apa saja di Galeri Sriwedari: arsip tari & filosofi, gending pengiring, sejarah 1899, Dewan Kurator, jadwal Wayang Orang, sewa busana, hingga status pesanan & tiket Anda.',
      inputHint: 'Tanya tarian, jadwal pentas, sejarah, sewa, atau pesanan...',
      starterPrompts: _userStarterPrompts,
      session: session,
      onSend: (msg) =>
          notifier.sendMessage(msg, contextRoute: widget.contextRoute),
      onClear: notifier.clearChat,
      assistantExtrasBuilder: (turn) {
        if (turn.recommendations.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rekomendasi Langsung',
                style: AppTypography.labelSm(color: AppColors.brandGreen)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              ...turn.recommendations.map(
                (rec) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _UserRecommendationTile(
                    rec: rec,
                    onTap: () => _navigateRecommendation(rec),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AdminAiAssistantSheet extends ConsumerStatefulWidget {
  const _AdminAiAssistantSheet({
    required this.contextRoute,
    required this.autoBriefOnOpen,
  });

  final String contextRoute;
  final bool autoBriefOnOpen;

  @override
  ConsumerState<_AdminAiAssistantSheet> createState() =>
      _AdminAiAssistantSheetState();
}

class _AdminAiAssistantSheetState extends ConsumerState<_AdminAiAssistantSheet> {
  @override
  void initState() {
    super.initState();
    if (widget.autoBriefOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final current = ref.read(adminAiSessionProvider);
        if (current.messages.isEmpty && !current.isLoading) {
          ref
              .read(adminAiSessionProvider.notifier)
              .requestOperationalBrief(contextRoute: widget.contextRoute);
        }
      });
    }
  }

  void _navigateAdminRoute(String route) {
    Navigator.of(context).pop();
    if (_adminShellRootRoutes.contains(route)) {
      context.go(route);
    } else {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(adminAiSessionProvider);
    final notifier = ref.read(adminAiSessionProvider.notifier);

    return _SharedAiSheetScaffold(
      badgeText: 'KURATOR SRIWEDARI AI',
      title: 'Intelijen Sanggar & Kurasi',
      subtitle: 'Ringkasan omzet, antrean QC deposit, stok kritis, & draf narasi',
      emptyTitle: 'Asisten Kurator Siap Membantu',
      emptyDescription:
          'Klik "Ringkas Hari Ini" untuk analisis kondisi sanggar real-time atau ajukan pertanyaan terkait stok kostum, tiket, dan narasi galeri.',
      inputHint: 'Tanya metrik sanggar, stok rendah, atau minta draf narasi...',
      starterPrompts: _adminStarterPrompts,
      session: session,
      onSend: (msg) =>
          notifier.sendMessage(msg, contextRoute: widget.contextRoute),
      onClear: notifier.clearChat,
      headerAction: OutlinedButton.icon(
        key: const ValueKey('admin-ai-brief-btn'),
        onPressed: session.isLoading
            ? null
            : () => notifier.requestOperationalBrief(
                  contextRoute: widget.contextRoute,
                ),
        icon: const Icon(Icons.summarize_outlined, size: 15),
        label: const Text('Ringkas Kondisi Hari Ini'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brandGreenDark,
          backgroundColor: AppColors.surfaceContainerLow,
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.55)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          visualDensity: VisualDensity.compact,
        ),
      ),
      assistantExtrasBuilder: (turn) {
        if (turn.highlights.isEmpty && turn.actions.isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (turn.highlights.isNotEmpty) ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: turn.highlights.map((h) {
                    final tone = switch (h.tone) {
                      'warning' => SwBadgeTone.warning,
                      'success' => SwBadgeTone.success,
                      _ => SwBadgeTone.info,
                    };
                    return SwStatusBadge(
                      label: '${h.title}: ${h.value}',
                      tone: tone,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
              ],
              if (turn.actions.isNotEmpty) ...[
                Text(
                  'Tindakan Cepat Kurator',
                  style: AppTypography.labelSm(color: AppColors.brandGreen)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                ...turn.actions.map(
                  (action) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _AdminActionTile(
                      action: action,
                      onTap: () => _navigateAdminRoute(action.route),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SharedAiSheetScaffold extends StatefulWidget {
  const _SharedAiSheetScaffold({
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.emptyTitle,
    required this.emptyDescription,
    required this.inputHint,
    required this.starterPrompts,
    required this.session,
    required this.onSend,
    required this.onClear,
    required this.assistantExtrasBuilder,
    this.headerAction,
  });

  final String badgeText;
  final String title;
  final String subtitle;
  final String emptyTitle;
  final String emptyDescription;
  final String inputHint;
  final List<String> starterPrompts;
  final AiSessionState session;
  final ValueChanged<String> onSend;
  final VoidCallback onClear;
  final Widget Function(AiMessageTurn turn) assistantExtrasBuilder;
  final Widget? headerAction;

  @override
  State<_SharedAiSheetScaffold> createState() => _SharedAiSheetScaffoldState();
}

class _SharedAiSheetScaffoldState extends State<_SharedAiSheetScaffold> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _SharedAiSheetScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.messages.length != widget.session.messages.length ||
        oldWidget.session.isLoading != widget.session.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollCtrl.hasClients) return;
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  void _submitInput([String? overrideText]) {
    final text = (overrideText ?? _inputCtrl.text).trim();
    if (text.isEmpty || widget.session.isLoading) return;
    if (overrideText == null) {
      _inputCtrl.clear();
    }
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.session.messages;
    final lastAssistant = messages.reversed
        .where((m) => m.role == 'assistant')
        .firstOrNull;
    final followUps = lastAssistant?.followUps ?? const <String>[];

    return Column(
      children: [
        // Heritage AI Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          decoration: BoxDecoration(
            gradient: AppColors.heroGreenGradient,
            border: Border(
              bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.goldLight,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.badgeText,
                      style: AppTypography.labelSm(color: AppColors.goldLight)
                          .copyWith(fontSize: 9, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.title,
                      style: AppTypography.headlineMd(color: Colors.white),
                    ),
                    Text(
                      widget.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMd(
                        color: AppColors.canvas.withValues(alpha: 0.8),
                      ).copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (messages.isNotEmpty)
                IconButton(
                  tooltip: 'Mulai obrolan baru',
                  onPressed: widget.session.isLoading ? null : widget.onClear,
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.goldLight,
                    size: 20,
                  ),
                ),
              IconButton(
                tooltip: 'Tutup',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
        if (widget.headerAction != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: AppColors.parchment,
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  'Analisis Cepat Sanggar',
                  style: AppTypography.labelSm(color: AppColors.textSubtle),
                ),
                widget.headerAction!,
              ],
            ),
          ),

        // Chat Body
        Expanded(
          child: ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            children: [
              if (messages.isEmpty && !widget.session.isLoading) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.parchment,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.emptyTitle,
                        style: AppTypography.titleMd(
                          color: AppColors.brandGreenDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.emptyDescription,
                        style: AppTypography.bodyMd(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Coba tanyakan:',
                        style: AppTypography.labelMd(
                          color: AppColors.brandGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.starterPrompts
                            .map(
                              (prompt) => _AiStarterChip(
                                label: prompt,
                                onTap: () => _submitInput(prompt),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
              ...messages.asMap().entries.map((entry) {
                final idx = entry.key;
                final turn = entry.value;
                final isUser = turn.role == 'user';
                return FadeSlideEntrance(
                  key: ValueKey('ai-msg-$idx'),
                  index: 0,
                  onceKey: 'ai_msg_$idx',
                  slideOffset: 8,
                  child: Align(
                    alignment:
                        isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(13),
                      constraints: const BoxConstraints(maxWidth: 460),
                      decoration: BoxDecoration(
                        color: isUser
                            ? AppColors.brandGreen
                            : AppColors.parchment,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(14),
                          topRight: const Radius.circular(14),
                          bottomLeft: Radius.circular(isUser ? 14 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 14),
                        ),
                        border: Border.all(
                          color: isUser
                              ? AppColors.brandGreen
                              : AppColors.divider,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isUser) ...[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 13,
                                  color: AppColors.goldDark,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  turn.source == 'fallback'
                                      ? 'Mode Katalog Lokal'
                                      : 'Gemini AI • Terintegrasi Data',
                                  style: AppTypography.labelSm(
                                    color: AppColors.goldDark,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],
                          SelectableText(
                            turn.text,
                            style: AppTypography.bodyMd(
                              color:
                                  isUser ? Colors.white : AppColors.textPrimary,
                            ).copyWith(height: 1.45),
                          ),
                          if (!isUser) widget.assistantExtrasBuilder(turn),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              if (widget.session.isLoading)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.parchment,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.brandGreen,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'AI sedang menganalisis data Sriwedari...',
                          style: AppTypography.bodyMd(
                            color: AppColors.textSubtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (widget.session.error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.session.error!,
                    style: AppTypography.bodyMd(color: AppColors.onErrorContainer),
                  ),
                ),
              if (followUps.isNotEmpty && !widget.session.isLoading) ...[
                const SizedBox(height: 4),
                Text(
                  'Pertanyaan Lanjutan:',
                  style: AppTypography.labelSm(color: AppColors.textSubtle),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: followUps
                      .map(
                        (q) => _AiStarterChip(
                          label: q,
                          onTap: () => _submitInput(q),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),

        // Input Composer
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: const BoxDecoration(
              color: AppColors.parchment,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('ai-chat-input'),
                    controller: _inputCtrl,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitInput(),
                    style: AppTypography.bodyLg(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: widget.inputHint,
                      hintStyle: AppTypography.bodyMd(
                        color: AppColors.textSubtle,
                      ),
                      filled: true,
                      fillColor: AppColors.ivory,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.brandGreen,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 44,
                  width: 44,
                  child: Material(
                    color: widget.session.isLoading
                        ? AppColors.surfaceContainerHigh
                        : AppColors.brandGreen,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      key: const ValueKey('ai-chat-send-btn'),
                      onTap: widget.session.isLoading
                          ? null
                          : () => _submitInput(),
                      borderRadius: BorderRadius.circular(12),
                      child: Icon(
                        Icons.send_rounded,
                        size: 20,
                        color: widget.session.isLoading
                            ? AppColors.textSubtle
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AiStarterChip extends StatelessWidget {
  const _AiStarterChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleOnTap(
      pressedScale: 0.97,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 12,
                color: AppColors.goldDark,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMd(color: AppColors.brandGreenDark)
                      .copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserRecommendationTile extends StatelessWidget {
  const _UserRecommendationTile({
    required this.rec,
    required this.onTap,
  });

  final UserAiRecommendation rec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (rec.type) {
      'costume' => Icons.checkroom_rounded,
      'event' => Icons.theater_comedy_rounded,
      'page' => rec.route.startsWith('/warta')
          ? Icons.menu_book_rounded
          : rec.route.startsWith('/profil')
              ? Icons.receipt_long_rounded
              : Icons.museum_outlined,
      _ => Icons.photo_library_rounded,
    };

    return ScaleOnTap(
      pressedScale: 0.985,
      child: Material(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.metricMint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: AppColors.brandGreen),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rec.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (rec.subtitle.isNotEmpty)
                        Text(
                          rec.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm(
                            color: AppColors.brandGreen,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      if (rec.reason.isNotEmpty)
                        Text(
                          rec.reason,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm(
                            color: AppColors.textSubtle,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textSubtle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminActionTile extends StatelessWidget {
  const _AdminActionTile({
    required this.action,
    required this.onTap,
  });

  final AdminAiAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleOnTap(
      pressedScale: 0.985,
      child: Material(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryFixed,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    size: 18,
                    color: AppColors.goldDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        action.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        action.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm(
                          color: AppColors.textSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.brandGreen,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
