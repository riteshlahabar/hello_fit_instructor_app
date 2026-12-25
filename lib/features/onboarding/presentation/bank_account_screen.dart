import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/forms/form_anchors.dart';
import '../../../core/network/api_result.dart';
import '../../../core/widgets/hf_missing_fields_dialog.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../../core/widgets/hf_refresh.dart';
import '../../profile/data/profile_providers.dart';
import 'widgets/bank_account_on_file.dart';
import 'widgets/bank_fields.dart';
import 'widgets/bank_form.dart';
import 'widgets/load_retry.dart';
import 'widgets/payout_method_radio.dart';
import 'widgets/wizard_field.dart';
import 'widgets/wizard_scaffold.dart';
import 'widgets/wizard_status.dart';

/// Page 20 — Payout Details. `PUT /app/instructor/bank-account`.
///
/// **UPI or bank, never both** (client, 19-11-2026). The chosen side is
/// compulsory and the other is hidden; the server clears it, so switching
/// cannot leave a stale account number behind.
///
/// The number on file shows in full at the top (client, 24-12-2026). The field
/// starts empty, so changing any bank detail means typing the number again.
class BankAccountScreen extends ConsumerStatefulWidget {
  const BankAccountScreen({super.key, this.inWizard = true});

  /// False when the profile tab opened it (client, 20-11-2026): a trainer
  /// editing their payout details must come back to Profile, not be pushed on
  /// to the submit screen they already passed.
  final bool inWizard;

  @override
  ConsumerState<BankAccountScreen> createState() => _State();
}

class _State extends ConsumerState<BankAccountScreen> {
  final _form = BankForm();
  final _anchors = FormAnchors();
  String _status = '';
  String? _onFile;
  bool _busy = false;
  bool _loaded = false;

  /// The server has answered, with an account or with none. Until then there
  /// is no form: an empty one would read as "no account saved" and could be
  /// saved over the account that is there.
  bool _read = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _form.dispose();
    _anchors.dispose();
    super.dispose();
  }

  /// Reads `GET /app/instructor/bank-account`, and is also what pull-to-
  /// refresh calls.
  ///
  /// The fields are seeded **once**, on the first successful read: a pull must
  /// never throw away what the trainer has half typed. After that a refresh
  /// updates only the number on file, which is the one thing on this
  /// screen the server owns.
  Future<void> _load() async {
    setState(() => _loadError = null);
    final result = await ref.read(profileRepositoryProvider).loadBankAccount();
    if (!mounted) return;
    setState(() {
      switch (result) {
        case ApiSuccess(:final data):
          _read = true;
          _status = '';
          if (data == null) return;
          _onFile = data.numberOnFile;
          if (_loaded) return;
          _loaded = true;
          _form.prefill(data);
        // A failed pull keeps the form and what is typed in it.
        case ApiFailure(:final message) when _read:
          _status = message;
        case ApiFailure(:final message):
          _loadError = message;
      }
    });
  }

  Future<void> _save() async {
    setState(() => _status = '');
    if (!_form.validate()) {
      setState(() {});
      return showFormErrors(context, _form.errors, _anchors);
    }

    setState(() => _busy = true);
    final result = await ref
        .read(profileRepositoryProvider)
        .saveBankAccount(
          payoutMethod: _form.method,
          holderName: _form.holder.text.trim(),
          bankName: _form.bank.text.trim(),
          accountNumber: _form.account.text.trim(),
          ifsc: _form.ifsc.text.trim().toUpperCase(),
          accountType: _form.accountType,
          upiId: _form.upi.text.trim(),
        );
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess():
        if (widget.inWizard) {
          context.push('/onboarding/submit');
        } else if (context.canPop()) {
          context.pop();
        } else {
          setState(() => _status = 'Bank details saved');
        }
      case ApiFailure(:final message):
        setState(() => _status = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WizardScaffold(
      stepLabel: 'PAYOUT SETUP',
      progress: widget.inWizard ? 6 / 6 : null,
      shellChrome: !widget.inWizard,
      title: 'Payout\nDetails',
      sub: 'Where your earnings are transferred once a session is completed.',
      onBack: context.canPop() ? context.pop : null,
      onRefresh: _load,
      children: !_read ? [_unread] : _fields,
    );
  }

  Widget get _unread => switch (_loadError) {
    final error? => LoadRetry(error: error, onRetry: _load),
    null => const HFLoadingRow(),
  };

  List<Widget> get _fields => [
    // Only meaningful alongside the bank side — a UPI payout has no
    // account number to have on file.
    if (_onFile != null && _form.method == 'BANK')
      BankAccountOnFile(number: _onFile!),
    const WizardSectionLabel('HOW YOU WANT TO BE PAID'),
    PayoutMethodRadio(
      value: _form.method,
      onChanged: (value) => setState(() {
        _form.method = value;
        _form.errors.clear();
      }),
    ),
    if (_form.method == 'UPI')
      WizardField(
        label: 'UPI ID',
        required: true,
        error: _form.errors['upi'],
        anchor: _anchors['upi'],
        child: WizardInput(controller: _form.upi, hint: 'name@bank'),
      )
    else
      BankFields(
        holder: _form.holder,
        bank: _form.bank,
        account: _form.account,
        confirm: _form.confirm,
        ifsc: _form.ifsc,
        accountType: _form.accountType,
        errors: _form.errors,
        anchors: _anchors,
        onAccountTypeChanged: (v) => setState(() => _form.accountType = v),
      ),
    const SizedBox(height: 8),
    HFPrimaryButton(label: 'SAVE & CONTINUE', busy: _busy, onPressed: _save),
    WizardStatus(_status, fontSize: 10),
  ];
}
