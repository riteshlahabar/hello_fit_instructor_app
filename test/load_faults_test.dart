import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/widgets/hf_primary_button.dart';
import 'package:trainer_app/features/bookings/data/bookings_providers.dart';
import 'package:trainer_app/features/bookings/domain/booking_models.dart';
import 'package:trainer_app/features/bookings/presentation/bookings_screen.dart';
import 'package:trainer_app/features/clients/data/clients_providers.dart';
import 'package:trainer_app/features/clients/domain/client_models.dart';
import 'package:trainer_app/features/clients/presentation/clients_screen.dart';
import 'package:trainer_app/features/onboarding/data/service_location_providers.dart';
import 'package:trainer_app/features/onboarding/domain/service_location.dart';
import 'package:trainer_app/features/onboarding/presentation/bank_account_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/service_area_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/wizard_field.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/bank_account.dart';

import 'support/load_faults_harness.dart';
import 'support/refresh_harness.dart';

/// A failed read must never look like an empty answer.
void main() {
  const noAreas =
      'No areas added yet. Search above and tap an address to add it.';
  const kothrud = ServiceLocation(
    id: 'a1',
    formattedAddress: 'Kothrud, Pune 411038',
    area: 'Kothrud',
    isBase: true,
    searchable: true,
  );

  group('bank', () {
    Future<FlakyProfile> open(WidgetTester t, {BankAccount? account}) async {
      final repo = FlakyProfile(bankAccount: account);
      await pumpRouted(t, const BankAccountScreen(), [
        profileRepositoryProvider.overrideWithValue(repo),
      ]);
      return repo;
    }

    testWidgets('a failed read offers no form to save over the account', (
      t,
    ) async {
      final repo = await open(
        t,
        account: const BankAccount(
          payoutMethod: 'BANK',
          verified: true,
          holderName: 'Tejas Joshi',
          accountNumber: '50100123456789',
        ),
      );

      expect(find.text(offline), findsOneWidget);
      expect(find.byType(WizardInput), findsNothing);
      expect(find.byType(HFPrimaryButton), findsNothing);

      repo.down = false;
      await tryAgain(t);
      expect(find.text(offline), findsNothing);
      expect(find.text('Account on file: 50100123456789'), findsOneWidget);
      expect(find.text('Tejas Joshi'), findsOneWidget);
    });

    testWidgets('no account saved still opens the empty form', (t) async {
      final repo = await open(t);
      repo.down = false;
      await tryAgain(t);

      expect(find.byType(WizardInput), findsWidgets);
      expect(find.byType(HFPrimaryButton), findsOneWidget);
      expect(find.textContaining('Account on file'), findsNothing);
    });

    testWidgets('a failed pull keeps what is typed and says why', (t) async {
      final repo = await open(t);
      repo.down = false;
      await tryAgain(t);
      await t.enterText(find.byType(WizardInput).first, 'Half typed');

      repo.down = true;
      await pullDown(t);
      expect(find.text('Half typed'), findsOneWidget);
      expect(find.text(offline), findsOneWidget);
    });
  });

  group('service areas', () {
    Future<FlakyAreas> open(WidgetTester t, List<ServiceLocation> rows) async {
      final repo = FlakyAreas(rows);
      await pumpRouted(t, const ServiceAreaScreen(), [
        profileRepositoryProvider.overrideWithValue(FlakyProfile(down: false)),
        serviceLocationRepositoryProvider.overrideWithValue(repo),
      ]);
      return repo;
    }

    testWidgets('a failed read is not "no areas", and retry recovers', (
      t,
    ) async {
      final repo = await open(t, const [kothrud]);

      expect(find.text(offline), findsOneWidget);
      expect(find.text(noAreas), findsNothing);

      // Nor does the button ask for an area that may already be there.
      await t.tap(find.byType(HFPrimaryButton));
      await t.pumpAndSettle();
      expect(find.text('Add at least one service area'), findsNothing);
      expect(
        find.text('Your service areas could not be loaded'),
        findsOneWidget,
      );

      repo.down = false;
      await tryAgain(t);
      expect(find.text(offline), findsNothing);
      expect(find.textContaining('Kothrud'), findsWidgets);
    });

    testWidgets('none saved still shows the empty state', (t) async {
      final repo = await open(t, const []);
      repo.down = false;
      await tryAgain(t);

      expect(find.text(noAreas), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  });

  group('number tiles', () {
    testWidgets('bookings: no 0 on a failure, and a pull recovers', (t) async {
      final repo = FlakyBookings()
        ..summary = const BookingSummary(
          total: 9,
          pending: 2,
          upcoming: 4,
          completed: 3,
          cancelled: 0,
        );
      await pumpRouted(t, const BookingsScreen(), [
        bookingsRepositoryProvider.overrideWithValue(repo),
      ]);
      expect(find.text('0'), findsNothing);
      expect(find.text('—'), findsNWidgets(3));
      expect(find.text(offline), findsOneWidget);

      repo.down = false;
      await pullDown(t);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('—'), findsNothing);
      expect(find.text(offline), findsNothing);
    });

    testWidgets('clients: no 0 on a failure, and a pull recovers', (t) async {
      final repo = FlakyClients()
        ..summary = const ClientSummary(all: 7, active: 5, inactive: 2);
      await pumpRouted(t, const ClientsScreen(), [
        clientsRepositoryProvider.overrideWithValue(repo),
      ]);
      expect(find.text('0'), findsNothing);
      expect(find.text('—'), findsNWidgets(3));
      expect(find.text(offline), findsOneWidget);

      repo.down = false;
      await pullDown(t);
      expect(find.text('7'), findsOneWidget);
      expect(find.text(offline), findsNothing);
    });

    testWidgets('bookings: a real nothing is still 0', (t) async {
      final bookings = FlakyBookings()..down = false;
      await pumpRouted(t, const BookingsScreen(), [
        bookingsRepositoryProvider.overrideWithValue(bookings),
      ]);
      expect(find.text('0'), findsNWidgets(3));
    });

    testWidgets('clients: a real nothing is still 0', (t) async {
      final clients = FlakyClients()..down = false;
      await pumpRouted(t, const ClientsScreen(), [
        clientsRepositoryProvider.overrideWithValue(clients),
      ]);
      expect(find.text('0'), findsNWidgets(3));
    });
  });
}
