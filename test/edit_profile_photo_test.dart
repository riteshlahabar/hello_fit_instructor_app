import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/photo_picker_row.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';
import 'package:trainer_app/features/profile/presentation/widgets/edit_profile_photo.dart';

/// A refused photo must not stay on screen looking uploaded (15-12-2026).
class _FakeController extends ProfileController {
  _FakeController(this.answer);

  final Completer<ApiResult<InstructorDocument>> answer;

  @override
  Future<InstructorProfile?> build() async => null;

  @override
  Future<ApiResult<InstructorDocument>> uploadDocument({
    required String filePath,
    required String docType,
    String? number,
    String? issueDate,
    String? expiryDate,
  }) => answer.future;
}

void main() {
  late Completer<ApiResult<InstructorDocument>> answer;
  late List<bool> busy;

  Future<void> pump(WidgetTester tester) async {
    answer = Completer();
    busy = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileControllerProvider.overrideWith(() => _FakeController(answer)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: EditProfilePhoto(busy: false, onBusy: busy.add),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  PhotoPickerRow row(WidgetTester tester) =>
      tester.widget<PhotoPickerRow>(find.byType(PhotoPickerRow));

  testWidgets('a refused upload puts the old photo back and says why', (
    tester,
  ) async {
    await pump(tester);
    row(tester).onPicked('new.jpg');
    await tester.pump();
    expect(row(tester).file?.path, 'new.jpg');

    answer.complete(const ApiFailure(code: 'X', message: 'Too large'));
    await tester.pump();
    await tester.pump();

    expect(row(tester).file, isNull);
    expect(row(tester).failed, isTrue);
    expect(find.text('Too large'), findsOneWidget);
    expect(busy, [true, false]);
  });

  testWidgets('an accepted upload keeps the new photo', (tester) async {
    await pump(tester);
    row(tester).onPicked('new.jpg');
    answer.complete(
      ApiSuccess(
        InstructorDocument.fromJson(const {
          'id': 'd1',
          'docType': 'PHOTO',
          'verifyStatus': 'PENDING',
        }),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(row(tester).file?.path, 'new.jpg');
    expect(row(tester).failed, isFalse);
    expect(find.text('Photo updated'), findsOneWidget);
  });
}
