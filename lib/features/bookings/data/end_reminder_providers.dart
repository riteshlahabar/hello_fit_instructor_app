import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/push/push_providers.dart';
import '../../../core/storage/token_store.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/end_reminder.dart';

/// The time. A provider so that a test can move it.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// True while page 32's End OTP boxes are open. The popup waits for them.
final endStepOpenProvider = Provider<ValueNotifier<bool>>(
  (ref) => ValueNotifier(false),
);

/// The link of a tapped push. On its own so that a test needs no Firebase.
final pushLinksProvider = Provider<Stream<String>>(
  (ref) => ref.watch(pushServiceProvider).deepLinks,
);

/// The last [ReminderMark], kept on the phone. Losing it costs one early
/// popup, so a storage that fails is not an error.
class ReminderMarks {
  ReminderMarks(this._tokens);

  final TokenStore _tokens;

  static const _key = 'hf_end_reminder';

  ReminderMark? _last;
  bool _loaded = false;

  ReminderMark? get last => _last;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    try {
      if (await _tokens.readValue(_key) case final saved?) {
        _last = ReminderMark.fromJson(
          jsonDecode(saved) as Map<String, dynamic>,
        );
      }
    } catch (error) {
      debugPrint('ReminderMarks: not read — $error');
    }
    _loaded = true;
  }

  Future<void> save(ReminderMark mark) async {
    _last = mark;
    try {
      await _tokens.writeValue(_key, jsonEncode(mark.toJson()));
    } catch (error) {
      debugPrint('ReminderMarks: not saved — $error');
    }
  }
}

final reminderMarksProvider = Provider<ReminderMarks>(
  (ref) => ReminderMarks(ref.watch(tokenStoreProvider)),
);
