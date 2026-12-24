import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/widgets/hf_card.dart';
import '../../data/bookings_providers.dart';
import '../../data/end_reminder_providers.dart';
import '../../domain/booking_request.dart';
import 'booking_close_steps.dart';

/// Page 32's session card — **Start session**, then **End session** (client,
/// 24-12-2026), and **Cancel** (client, 23-11-2026).
///
/// Every answer is given on this screen rather than a new one: an invented
/// page is exactly what rule 2 forbids. So each button opens its own step in
/// place — the OTP boxes to start or end, the reason list for a cancellation —
/// and the card returns to the buttons if the trainer backs out. The steps
/// themselves are in `booking_close_steps.dart`.
enum _Step { choose, starting, ending, cancelling }

class BookingCloseActions extends ConsumerStatefulWidget {
  const BookingCloseActions({
    super.key,
    required this.sessionId,
    required this.detail,
  });

  final String sessionId;
  final BookingDetail detail;

  @override
  ConsumerState<BookingCloseActions> createState() => _State();
}

class _State extends ConsumerState<BookingCloseActions> {
  final _note = TextEditingController();
  late final ValueNotifier<bool> _endStep;
  _Step _step = _Step.choose;
  String _code = '';
  String? _reason;
  String _status = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _endStep = ref.read(endStepOpenProvider);
  }

  @override
  void dispose() {
    _endStep.value = false;
    _note.dispose();
    super.dispose();
  }

  void _to(_Step step) {
    _endStep.value = step == _Step.ending;
    setState(() {
      _step = step;
      _status = '';
      _code = '';
    });
  }

  bool get _starting => _step == _Step.starting;
  String get _otpName => _starting ? 'Start OTP' : 'End OTP';

  Future<void> _submitOtp() async {
    if (_busy) return;

    if (_code.length != 4) {
      setState(() => _status = 'Enter the four-digit $_otpName.');
      return;
    }

    final sessions = ref.read(sessionCloseControllerProvider.notifier);
    await _send(
      () => _starting
          ? sessions.start(widget.sessionId, otp: _code)
          : sessions.complete(widget.sessionId, otp: _code),
    );
  }

  Future<void> _cancel() async {
    if (_busy) return;

    final reason = _reason;
    if (reason == null) {
      setState(() => _status = 'Choose a reason before cancelling.');
      return;
    }

    final other = reason == cancellationReasons.last;
    if (other && _note.text.trim().isEmpty) {
      setState(() => _status = 'Describe the reason in the box below.');
      return;
    }

    await _send(
      () => ref
          .read(sessionCloseControllerProvider.notifier)
          .cancel(
            widget.sessionId,
            reason: other ? _note.text.trim() : reason,
            clientAbsent: isClientAbsent(reason),
          ),
    );
  }

  /// A success needs no navigation: the controller invalidates the detail
  /// provider and the screen rebuilds on the new status. After a start the card
  /// is back on its buttons, now offering End session; after an end or a
  /// cancellation it goes, because the server offers nothing more.
  Future<void> _send(Future<ApiResult<void>> Function() call) async {
    setState(() {
      _busy = true;
      _status = '';
    });

    final result = await call();
    if (!mounted) return;

    switch (result) {
      case ApiSuccess():
        _busy = false;
        _to(_Step.choose);
      case ApiFailure(:final code, :final message, :final details):
        setState(() {
          _busy = false;
          _status = code == ApiErrorCode.rateLimited
              ? 'Too many tries. Please wait 15 minutes.'
              : envelopeMessage(code, message, details);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        HFSectionHead(
          title: switch (_step) {
            _Step.choose =>
              widget.detail.canComplete
                  ? 'End this session'
                  : widget.detail.canStart
                  ? 'Start this session'
                  : 'Close this booking',
            _Step.starting => 'Start this session',
            _Step.ending => 'End this session',
            _Step.cancelling => 'Why was this session not delivered?',
          },
        ),
        switch (_step) {
          _Step.choose => CloseChoices(
            canStart: widget.detail.canStart,
            canEnd: widget.detail.canComplete,
            canCancel: widget.detail.canCancel,
            onStart: () => _to(_Step.starting),
            onEnd: () => _to(_Step.ending),
            onCancel: () => _to(_Step.cancelling),
          ),
          _Step.starting || _Step.ending => OtpStep(
            label: '$_otpName from the client',
            confirmLabel: _starting ? 'Start session' : 'End session',
            busy: _busy,
            onCode: (value) => setState(() {
              _code = value;
              _status = '';
            }),
            onBack: () => _to(_Step.choose),
            onConfirm: _submitOtp,
          ),
          _Step.cancelling => CancelStep(
            busy: _busy,
            reason: _reason,
            note: _note,
            onReason: (value) => setState(() {
              _reason = value;
              _status = '';
            }),
            onBack: () => _to(_Step.choose),
            onConfirm: _cancel,
          ),
        },
        CloseStatusLine(text: _status),
      ],
    );
  }
}
