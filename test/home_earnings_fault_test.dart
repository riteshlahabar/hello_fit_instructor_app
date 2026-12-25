import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/dashboard/data/dashboard_providers.dart';
import 'package:trainer_app/features/dashboard/data/design_dashboard_repository.dart';
import 'package:trainer_app/features/dashboard/domain/dashboard_repository.dart';
import 'package:trainer_app/features/dashboard/domain/dashboard_summary.dart';
import 'package:trainer_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:trainer_app/features/earnings/data/earnings_providers.dart';
import 'package:trainer_app/features/earnings/domain/earnings_models.dart';
import 'package:trainer_app/features/earnings/presentation/earnings_screen.dart';

import 'support/fake_tab_repositories.dart';
import 'support/load_faults_harness.dart';
import 'support/refresh_harness.dart';

class _FlakyDashboard implements DashboardRepository {
  bool down = true;
  int reads = 0;

  @override
  Future<DashboardSummary> load() async {
    reads++;
    if (down) throw Exception(offline);
    return const DesignDashboardRepository().load();
  }
}

class _FlakyEarnings extends FakeEarningsRepository {
  bool down = true;
  int reads = 0;

  @override
  Future<ApiResult<EarningsSummary>> summary(EarningsPeriod period) async {
    reads++;
    return down ? lost() : super.summary(period);
  }
}

/// A failed read shows at once and waits for a pull, like Bookings.
void main() {
  Future<void> openFailed(
    WidgetTester t,
    Widget screen,
    Override override,
  ) async {
    await pumpRouted(t, screen, [override], settle: false);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text(offline), findsOneWidget);
    // Longer than Riverpod's own retries would run.
    await t.pump(const Duration(minutes: 1));
  }

  testWidgets('Home', (t) async {
    final repo = _FlakyDashboard();
    await openFailed(
      t,
      const DashboardScreen(),
      dashboardRepositoryProvider.overrideWithValue(repo),
    );
    expect(repo.reads, 1);

    repo.down = false;
    await pullDown(t);
    expect(repo.reads, 2);
    expect(find.text(offline), findsNothing);
    expect(find.text('Your overview'), findsOneWidget);
  });

  testWidgets('Earnings', (t) async {
    final repo = _FlakyEarnings();
    await openFailed(
      t,
      const EarningsScreen(),
      earningsRepositoryProvider.overrideWithValue(repo),
    );
    expect(repo.reads, 1);

    repo.down = false;
    await pullDown(t);
    expect(repo.reads, 2);
    expect(find.text(offline), findsNothing);
    expect(find.text('Monthly earnings'), findsOneWidget);
  });
}
