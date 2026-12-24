import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/app/router.dart';
import 'package:trainer_app/core/dates/app_clock.dart';
import 'package:trainer_app/core/dates/app_date.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/core/storage/token_store.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/features/auth/data/auth_providers.dart';
import 'package:trainer_app/features/auth/domain/auth_repository.dart';
import 'package:trainer_app/features/bookings/data/bookings_providers.dart';
import 'package:trainer_app/features/bookings/data/end_reminder_providers.dart';
import 'package:trainer_app/features/bookings/domain/booking_models.dart';
import 'package:trainer_app/features/bookings/domain/booking_request.dart';
import 'package:trainer_app/features/bookings/domain/open_session.dart';
import 'package:trainer_app/features/bookings/presentation/end_reminder_host.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';

import 'fake_tab_repositories.dart';

/// A one-hour session of Priya's that ends at [endsAt].
OpenSession openSession(String id, DateTime endsAt) {
  final ist = endsAt.toUtc().add(const Duration(hours: 5, minutes: 30));
  final end = ist.hour * 60 + ist.minute;
  return OpenSession(
    sessionId: id,
    client: const ClientRef(id: 'c', name: 'Priya S.', initials: 'PS'),
    service: 'Yoga',
    slot: SessionSlot(
      date: formatDdMmYyyy(endsAt.toUtc()),
      time: formatClockMinutes(end - 60),
      clock: '',
      meridiem: '',
      range: formatClockRangeMinutes(end - 60, end),
      durationMin: 60,
    ),
    endsAt: endsAt,
  );
}

/// The API: which sessions are open, and whether it can be reached.
class FakeOpenSessions extends FakeBookingsRepository {
  FakeOpenSessions();

  final open = <OpenSession>[];
  bool offline = false;
  int reads = 0;

  @override
  Future<ApiResult<OpenSessions>> openSessions() async {
    reads += 1;
    if (offline) {
      return const ApiFailure(code: ApiErrorCode.network, message: 'offline');
    }
    return ApiSuccess(
      OpenSessions(rows: [...open], remindEvery: const Duration(minutes: 30)),
    );
  }

  @override
  Future<ApiResult<BookingDetail>> detail(String sessionId) async {
    final running = open.any((s) => s.sessionId == sessionId);
    return ApiSuccess(
      BookingDetail.fromJson({
        'sessionId': sessionId,
        'status': running ? 'IN_PROGRESS' : 'COMPLETED',
        'canComplete': running,
      }),
    );
  }

  @override
  Future<ApiResult<void>> complete(String id, {required String otp}) async {
    open.removeWhere((s) => s.sessionId == id);
    return const ApiSuccess(null);
  }
}

/// The phone's storage. Hand the same one to a second [startApp] for a
/// restart of the app.
class MemoryStore extends TokenStore {
  final values = <String, String>{};

  @override
  Future<String?> readValue(String key) async => values[key];

  @override
  Future<void> writeValue(String key, String value) async =>
      values[key] = value;
}

class _Auth implements AuthRepository {
  const _Auth(this.signedIn);

  final bool signedIn;

  @override
  Future<bool> hasStoredSession() async => signedIn;

  @override
  Future<void> logout() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The app as it starts on a phone, up to its first screen.
class ReminderApp {
  ReminderApp(this.tester, this.api, this.store);

  final WidgetTester tester;
  final FakeOpenSessions api;
  final MemoryStore store;
  final pushTaps = StreamController<String>.broadcast();
  late ProviderContainer container;

  GoRouter get router => container.read(routerProvider);
  DateTime get now => tester.binding.clock.now();

  /// A session that ends [minutes] from now; negative for one already over.
  void addSession(String id, int minutes) =>
      api.open.add(openSession(id, now.add(Duration(minutes: minutes))));

  Future<void> start({String landing = '/', bool signedIn = true}) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ...tabOverrides,
          bookingsRepositoryProvider.overrideWithValue(api),
          authRepositoryProvider.overrideWithValue(_Auth(signedIn)),
          landingRouteProvider.overrideWith((ref) async => landing),
          tokenStoreProvider.overrideWithValue(store),
          pushLinksProvider.overrideWithValue(pushTaps.stream),
          nowProvider.overrideWithValue(() => tester.binding.clock.now()),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            final router = ref.watch(routerProvider);
            return MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
              builder: (_, child) =>
                  EndReminderHost(router: router, child: child!),
            );
          },
        ),
      ),
    );
  }

  /// Past the splash.
  Future<void> open({String landing = '/'}) async {
    await start(landing: landing);
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
  }

  Future<void> wait(int minutes) async {
    await tester.pump(Duration(minutes: minutes));
    await tester.pumpAndSettle();
  }

  Future<void> tap(String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  /// To another app and back, as Android reports it.
  Future<void> background(int minutes) async {
    const away = [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ];
    away.forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pump(Duration(minutes: minutes));
  }

  Future<void> foreground() async {
    const back = [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ];
    back.forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
  }
}
