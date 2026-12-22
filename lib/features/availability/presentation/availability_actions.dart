part of 'availability_screen.dart';

/// Page 67's state and the calls it makes — split out of the screen
/// (10-12-2026) so the file stays under 200 lines; the screen keeps the build.
mixin _AvailabilityActions on ConsumerState<AvailabilityScreen> {
  RangeDraft _draft = const RangeDraft();
  DraftErrors _errors = const DraftErrors();
  bool _seeded = false;
  bool _busy = false;
  String _status = '';

  AvailabilityController get _controller =>
      ref.read(availabilityControllerProvider.notifier);

  /// The From date starts at the API's own today — a handset clock is not the
  /// authority on what day it is in Asia/Kolkata.
  void _seed(AvailabilityMonth data) {
    if (_seeded || data.today == null) return;
    _seeded = true;
    _draft = const RangeDraft().withFromDate(data.today!);
  }

  /// Runs one of `draft_editing.dart`'s pickers; null means dismissed.
  Future<void> _edit(Future<RangeDraft?> Function() edit) async {
    final next = await edit();
    if (next == null || !mounted) return;
    setState(() => _draft = next);
  }

  Future<void> _save(AvailabilityMonth data) async {
    final errors = _draft.errors(limits: data.limits, today: data.today);
    setState(() {
      _errors = errors;
      _status = '';
    });
    if (errors.isNotEmpty) return;

    setState(() => _busy = true);
    final result = _draft.isBreakOnly
        ? await _controller.saveBreak(int.parse(_draft.sessionBreak!))
        : await _controller.save(_draft);
    if (!mounted) return;

    setState(() {
      _busy = false;
      switch (result) {
        case ApiSuccess(:final message):
          // A fresh draft, so a second press cannot add the same range twice.
          _draft = _draft.isBreakOnly
              ? _draft.withoutBreak()
              : const RangeDraft().withFromDate(data.today ?? DateTime.now());
          _errors = const DraftErrors();
          _status = message ?? 'Availability saved';
        case ApiFailure(:final message):
          _status = message;
      }
    });
  }

  Future<void> _remove(AvailabilityRange range) async {
    final ok = await confirmRemove(
      context,
      title: 'Remove this range?',
      subject: range.span,
    );
    if (!ok || !mounted) return;
    await _run(() => _controller.deleteRange(range.rangeId));
  }

  Future<void> _run(Future<ApiResult<void>> Function() call) async {
    setState(() => _busy = true);
    final result = await call();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = switch (result) {
        ApiSuccess(:final message) => message ?? '',
        ApiFailure(:final message) => message,
      };
    });
  }
}
