import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Riverpod 3 exports `Override` from `misc.dart`, not the main library.
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/bookings/domain/booking_models.dart';
import 'package:trainer_app/features/clients/domain/client_models.dart';
import 'package:trainer_app/features/onboarding/data/service_location_providers.dart';
import 'package:trainer_app/features/onboarding/domain/service_location.dart';
import 'package:trainer_app/features/profile/domain/bank_account.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';

import 'fake_profile_repository.dart';
import 'fake_tab_repositories.dart';

const offline = 'No connection. Check your network and try again.';

ApiFailure<T> lost<T>() =>
    ApiFailure<T>(code: ApiErrorCode.network, message: offline);

/// Repositories whose read fails while [down] is true, so a test can fail the
/// first read and let the retry through.
class FlakyProfile extends FakeProfileRepository {
  FlakyProfile({super.stage, super.bankAccount, this.down = true});

  bool down;

  @override
  Future<ApiResult<InstructorProfile>> load() async =>
      down ? lost() : super.load();

  @override
  Future<ApiResult<BankAccount?>> loadBankAccount() async =>
      down ? lost() : super.loadBankAccount();
}

class FlakyAreas extends Fake implements ServiceLocationRepository {
  FlakyAreas(this.rows, {this.down = true});

  final List<ServiceLocation> rows;
  bool down;

  @override
  Future<ApiResult<List<ServiceLocation>>> list() async =>
      down ? lost() : ApiSuccess(rows);
}

class FlakyBookings extends FakeBookingsRepository {
  bool down = true;
  BookingSummary summary = BookingSummary.empty;

  @override
  Future<ApiResult<BookingPage>> list({
    BookingFilter filter = BookingFilter.all,
    String? query,
  }) async =>
      down ? lost() : ApiSuccess(BookingPage(rows: const [], summary: summary));
}

class FlakyClients extends FakeClientsRepository {
  bool down = true;
  ClientSummary summary = ClientSummary.empty;

  @override
  Future<ApiResult<ClientPage>> list({
    ClientFilter filter = ClientFilter.all,
    String? query,
  }) async =>
      down ? lost() : ApiSuccess(ClientPage(rows: const [], summary: summary));
}

/// One screen behind a router, tall enough to show it, short enough to pull.
Future<void> pumpRouted(
  WidgetTester tester,
  Widget screen,
  List<Override> overrides, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(540, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: screen),
      ),
      GoRoute(
        path: '/onboarding/:step',
        builder: (_, state) => Text('NEXT ${state.pathParameters['step']}'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> tryAgain(WidgetTester tester) async {
  await tester.tap(find.text('Try again'));
  await tester.pumpAndSettle();
}
