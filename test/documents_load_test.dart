import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_client.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/core/widgets/hf_primary_button.dart';
import 'package:trainer_app/features/onboarding/presentation/documents_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/document_row.dart';
import 'package:trainer_app/features/profile/data/api_profile_repository.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';

import 'support/load_faults_harness.dart';

/// The server behind the real repository, with either read able to fail.
class _Api extends Fake implements ApiClient {
  bool profileDown = false;
  bool documentsDown = false;
  bool registered = false;
  List<String> missing = [];

  Map<String, dynamic> get _profile => {
    'name': 'Tejas Joshi',
    'experienceOption': 'PT_2Y_PLUS',
    'onboarding': {
      'stage': 'APPLIED',
      'registered': registered,
      'requiredDocuments': ['PAN'],
      'missingDocuments': missing,
    },
  };

  @override
  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    T Function(dynamic data)? parse,
    bool skipAuth = false,
  }) async {
    final documents = path.endsWith('/documents');
    if (documents ? documentsDown : profileDown) return lost();
    return ApiSuccess(
      parse!(
        documents
            ? [
                if (missing.isEmpty) {'id': 'd1', 'docType': 'PAN'},
              ]
            : _profile,
      ),
    );
  }

  @override
  Future<ApiResult<T>> patch<T>(
    String path, {
    Object? body,
    T Function(dynamic data)? parse,
  }) async => ApiSuccess(parse!(_profile));
}

/// Files that could not be read are not files that were never uploaded.
void main() {
  late _Api api;
  setUp(() => api = _Api());

  Future<void> open(WidgetTester t) => pumpRouted(t, const DocumentsScreen(), [
    profileRepositoryProvider.overrideWithValue(ApiProfileRepository(api)),
  ]);

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(ApiProfileRepository(api)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(profileControllerProvider, (_, _) {});
    return container;
  }

  testWidgets('a failed files read says so, and retry shows the file', (
    t,
  ) async {
    api.documentsDown = true;
    await open(t);

    expect(find.text(offline), findsOneWidget);
    expect(find.byType(DocumentRow), findsNothing);
    expect(find.text('Not uploaded'), findsNothing);

    api.documentsDown = false;
    await tryAgain(t);
    expect(find.text(offline), findsNothing);
    expect(find.text('Awaiting verification'), findsOneWidget);
  });

  testWidgets('it does not hold back someone the server says is complete', (
    t,
  ) async {
    api.documentsDown = true;
    await open(t);
    await t.tap(find.byType(HFPrimaryButton));
    await t.pumpAndSettle();
    expect(find.text('NEXT service-area'), findsOneWidget);
  });

  testWidgets('nor let past someone the server says is short', (t) async {
    api
      ..documentsDown = true
      ..missing = ['PAN'];
    await open(t);
    await t.tap(find.byType(HFPrimaryButton));
    await t.pumpAndSettle();
    expect(find.text('NEXT service-area'), findsNothing);
    expect(find.text('Please complete these fields'), findsOneWidget);
  });

  testWidgets('a failed profile read shows no rows and no button', (t) async {
    api.profileDown = true;
    await open(t);

    expect(find.text(offline), findsOneWidget);
    expect(find.byType(DocumentRow), findsNothing);
    expect(find.byType(HFPrimaryButton), findsNothing);

    api.profileDown = false;
    await tryAgain(t);
    expect(find.text('Awaiting verification'), findsOneWidget);
  });

  testWidgets('a re-read that fails after an upload claims nothing missing', (
    t,
  ) async {
    api.missing = ['PAN'];
    await open(t);
    expect(find.text('Not uploaded'), findsOneWidget);

    // Uploaded, and then the profile could not be read back.
    api
      ..missing = []
      ..profileDown = true;
    await ProviderScope.containerOf(
      t.element(find.byType(DocumentsScreen)),
    ).read(profileControllerProvider.notifier).refresh();
    await t.pumpAndSettle();
    expect(find.text('Not uploaded'), findsNothing);
    expect(find.byType(HFPrimaryButton), findsNothing);

    api.profileDown = false;
    await tryAgain(t);
    expect(find.text('Awaiting verification'), findsOneWidget);
  });

  test('a save does not turn unread files into none', () async {
    api.documentsDown = true;
    final box = container();
    await box.read(profileControllerProvider.future);
    await box.read(profileControllerProvider.notifier).save({'bio': 'x'});

    expect(box.read(profileControllerProvider).value?.documentsError, offline);
  });

  test('a registered trainer still lands home without the files', () async {
    api
      ..documentsDown = true
      ..registered = true;
    expect(await container().read(landingRouteProvider.future), '/');
  });
}
