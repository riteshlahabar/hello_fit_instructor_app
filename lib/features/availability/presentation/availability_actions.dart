part of 'availability_screen.dart';

/// Page 67's state and the calls it makes — split out of the screen
/// (10-12-2026) so the file stays under 200 lines; the screen keeps the build.
mixin _AvailabilityActions on ConsumerState<AvailabilityScreen> {
  RangeDraft _draft = const RangeDraft();
  DraftErrors _errors = const DraftErrors();
  bool _seeded = false;
  bool _busy = false;
  String _status = '';

  /// Why `+ Add slot` added nothing. Gone with the next change to the draft.
  String? _addProblem;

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
    _change(next);
  }

  void _change(RangeDraft next) => setState(() {
    _draft = next;
    _addProblem = null;
  });

  void _addSlot(AvailabilityMonth data) {
    final gap = _draft.sessionBreak ?? data.sessionGapMin ?? 0;
    final (:slot, :problem) = nextSlot(_draft, data.limits, gap);
    if (slot == null) return setState(() => _addProblem = problem);
    _change(_draft.copyWith(slots: [..._draft.slots, slot]));
  }

  Future<void> _save(AvailabilityMonth data) async {
    final errors = _draft.errors(limits: data.limits, today: data.today);
    setState(() {
      _errors = errors;
      _addProblem = null;
      _status = '';
    });
    if (errors.isNotEmpty) return;

    setState(() => _busy = true);
    final gapOnly = _draft.isBreakOnly;
    final result = gapOnly
        ? await _controller.saveBreak(_draft.sessionBreak!)
        : await _controller.save(_draft);
    if (!mounted) return;

    setState(() {
      _busy = false;
      switch (result) {
        case ApiSuccess(:final message):
          // A fresh draft, so a second press cannot add the same range twice.
          _draft = gapOnly
              ? _draft.withoutBreak()
              : const RangeDraft().withFromDate(data.today ?? DateTime.now());
          _errors = const DraftErrors();
          _status = gapOnly
              ? 'Gap between slots saved'
              : message ?? 'Availability saved';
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
