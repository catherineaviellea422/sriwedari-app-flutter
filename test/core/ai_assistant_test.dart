import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sriwedari_app/app.dart';
import 'package:sriwedari_app/core/network/api_client.dart';
import 'package:sriwedari_app/core/providers/core_providers.dart';
import 'package:sriwedari_app/core/router/app_router.dart';
import 'package:sriwedari_app/core/router/app_routes.dart';
import 'package:sriwedari_app/features/admin/domain/models/admin_account_model.dart';
import 'package:sriwedari_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:sriwedari_app/features/user/domain/models/user_account_model.dart';

class _AiFakeAdapter implements HttpClientAdapter {
  int userAiCalls = 0;
  int adminAiCalls = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    Map<String, dynamic> payload;

    if (path.endsWith('/user/ai/assistant')) {
      userAiCalls += 1;
      payload = {
        'success': true,
        'data': {
          'source': 'gemini',
          'model': 'gemini-2.5-flash',
          'persona': 'Empu Sriwedari AI',
          'reply':
              'Untuk acara formal keraton, kami sarankan Busana Ksatria Topeng Malangan yang stoknya siap sewa.',
          'recommendations': [
            {
              'type': 'costume',
              'id': 'costume-topeng',
              'title': 'Busana Ksatria Topeng Malangan',
              'subtitle': 'Rp 250.000/hari • Stok 4 (S, M, L)',
              'reason': 'Elegan & siap disewa untuk panggung formal',
              'route': '/kostum/costume-topeng',
            },
          ],
          'followUps': ['Cek syarat deposit sewa', 'Jadwal pentas terdekat'],
        },
      };
    } else if (path.endsWith('/admin/ai/assistant')) {
      adminAiCalls += 1;
      payload = {
        'success': true,
        'data': {
          'source': 'gemini',
          'model': 'gemini-2.5-flash',
          'persona': 'Kurator Sriwedari AI',
          'reply':
              'Kondisi sanggar sehat: omzet terjaga, terdapat 1 busana dengan stok kritis untuk segera dicek.',
          'highlights': [
            {'title': 'Total Omzet', 'value': 'Rp 1.850.000', 'tone': 'success'},
            {'title': 'Stok Rendah', 'value': '1 busana', 'tone': 'warning'},
          ],
          'actions': [
            {
              'label': 'Cek Stok Kostum',
              'route': '/admin/kostum',
              'description': 'Kelola mutasi stok busana yang menipis',
            },
          ],
          'followUps': ['Buat draf deskripsi tarian baru'],
        },
      };
    } else if (path.endsWith('/admin/analytics')) {
      payload = {'success': true, 'data': <String, dynamic>{}};
    } else if (path.endsWith('/user/costumes/costume-topeng') ||
        path.endsWith('/costumes')) {
      payload = {
        'success': true,
        'data': [
          {
            'id': 'costume-topeng',
            'name': 'Busana Ksatria Topeng Malangan',
            'category': 'Jawa Timuran',
            'price': 250000,
            'rating': 4.9,
            'stock': 4,
            'sizes': ['S', 'M', 'L'],
            'image': '/images/tari-topeng-malangan.png',
            'description': 'Busana tari lengkap berornamen emas.',
          },
        ],
      };
    } else {
      payload = {'success': true, 'data': <dynamic>[]};
    }

    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

class _TestUserAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
        status: AuthStatus.authenticatedUser,
        userAccount: UserAccountModel(
          id: 'usr-user-1',
          name: 'Oliv Satoro',
          email: 'oliv@example.com',
          phone: '081234567890',
        ),
        isInitialized: true,
      );
}

class _TestAdminAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => const AuthState(
        status: AuthStatus.authenticatedAdmin,
        adminAccount: AdminAccountModel(
          id: 'usr-admin-1',
          name: 'Kurator Sriwedari',
          email: 'admin@galerisriwedari.id',
          phone: '081122334455',
        ),
        isInitialized: true,
      );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  ApiClient buildClient(_AiFakeAdapter adapter, ApiScope scope) {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api'))
      ..httpClientAdapter = adapter;
    return ApiClient(
      baseUrl: 'http://localhost:5000',
      scope: scope,
      readToken: () async => 'test-token',
      dioOverride: dio,
    );
  }

  testWidgets(
    'User AI (Empu Sriwedari AI) terbuka dari Beranda & membalas rekomendasi klikable',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.view.physicalSize = const Size(1280, 800);

      final adapter = _AiFakeAdapter();
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(_TestUserAuthNotifier.new),
          userApiClientProvider.overrideWithValue(
            buildClient(adapter, ApiScope.user),
          ),
          adminApiClientProvider.overrideWithValue(
            buildClient(adapter, ApiScope.admin),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SriwedariApp(autoRestoreSession: false),
        ),
      );
      container.read(appRouterProvider).go(AppRoutes.userDashboard);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('user-ai-fab')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('dash-open-empu-ai-btn')));
      await tester.pumpAndSettle();

      expect(find.text('Pemandu Lengkap Portal Pengunjung'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('ai-chat-input')),
        'Rekomendasikan busana adat',
      );
      await tester.tap(find.byKey(const ValueKey('ai-chat-send-btn')));
      await tester.pumpAndSettle();

      expect(adapter.userAiCalls, 1);
      expect(find.textContaining('Busana Ksatria Topeng Malangan'), findsWidgets);

      await tester.tap(find.text('Busana Ksatria Topeng Malangan').last);
      await tester.pumpAndSettle();
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/kostum/costume-topeng',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Admin AI (Kurator Sriwedari AI) memuat ringkasan otomatis & shortcut navigasi (mobile)',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.view.physicalSize = const Size(390, 844);

      final adapter = _AiFakeAdapter();
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(_TestAdminAuthNotifier.new),
          userApiClientProvider.overrideWithValue(
            buildClient(adapter, ApiScope.user),
          ),
          adminApiClientProvider.overrideWithValue(
            buildClient(adapter, ApiScope.admin),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SriwedariApp(autoRestoreSession: false),
        ),
      );
      container.read(appRouterProvider).go(AppRoutes.adminDashboard);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('admin-ai-fab')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('admin-ai-fab')));
      await tester.pumpAndSettle();

      expect(adapter.adminAiCalls, 1);
      expect(find.text('Intelijen Sanggar & Kurasi'), findsOneWidget);
      expect(find.textContaining('Kondisi sanggar sehat'), findsOneWidget);
      expect(find.text('Cek Stok Kostum'), findsOneWidget);

      await tester.tap(find.text('Cek Stok Kostum'));
      await tester.pumpAndSettle();
      expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.adminCostumes,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
