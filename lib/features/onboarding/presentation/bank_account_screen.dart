import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/forms/form_anchors.dart';
import '../../../core/forms/form_errors.dart';
import '../../../core/network/api_result.dart';
import '../../../core/widgets/hf_missing_fields_dialog.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../profile/data/profile_providers.dart';
import '../domain/bank_form_rules.dart';
import 'widgets/bank_account_on_file.dart';
import 'widgets/bank_fields.dart';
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
  final _holder = TextEditingController();
  final _bank = TextEditingController();
  final _account = TextEditingController();
  final _confirm = TextEditingController();
  final _ifsc = TextEditingController();
  final _upi = TextEditingController();
  String _method = 'BANK';
  String _type = 'SAVINGS';
  final _errors = FormErrors(bankFieldLabels);
  final _anchors = FormAnchors();
  String _status = '';
  String? _onFile;
  bool _busy = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    for (final c in [_holder, _bank, _account, _confirm, _ifsc, _upi]) {
      c.dispose();
    }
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
    final result = await ref.read(profileRepositoryProvider).loadBankAccount();
    if (!mounted) return;
    if (result case ApiSuccess(:final data) when data != null) {
      setState(() {
        _onFile = data.numberOnFile;
        if (_loaded) return;
        _loaded = true;
        _method = data.payoutMethod;
        _holder.text = data.holderName ?? '';
        _bank.text = data.bankName ?? '';
        _ifsc.text = data.ifsc ?? '';
        _upi.text = data.upiId ?? '';
        _type = data.accountType ?? 'SAVINGS';
      });
    }
  }

  /// The rules themselves live in `domain/bank_form_rules.dart`.
  bool _validate() {
    _errors
      ..clear()
      ..addAll(
        bankFormErrors(
          method: _method,
          holder: _holder.text,
          bank: _bank.text,
          account: _account.text,
          confirm: _confirm.text,
          ifsc: _ifsc.text,
          upi: _upi.text,
        ),
      );
    setState(() {});
    return _errors.isEmpty;
  }

  Future<void> _save() async {
    setState(() => _status = '');
    if (!_validate()) return showFormErrors(context, _errors, _anchors);

    setState(() => _busy = true);
    final result = await ref
        .read(profileRepositoryProvider)
        .saveBankAccount(
          payoutMethod: _method,
          holderName: _holder.text.trim(),
          bankName: _bank.text.trim(),
          accountNumber: _account.text.trim(),
          ifsc: _ifsc.text.trim().toUpperCase(),
          accountType: _type,
          upiId: _upi.text.trim(),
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
      children: [
        // Only meaningful alongside the bank side — a UPI payout has no
        // account number to have on file.
        if (_onFile != null && _method == 'BANK')
          BankAccountOnFile(number: _onFile!),
        const WizardSectionLabel('HOW YOU WANT TO BE PAID'),
        PayoutMethodRadio(
          value: _method,
          onChanged: (value) => setState(() {
            _method = value;
            _errors.clear();
          }),
        ),
        if (_method == 'UPI')
          WizardField(
            label: 'UPI ID',
            required: true,
            error: _errors['upi'],
            anchor: _anchors['upi'],
            child: WizardInput(controller: _upi, hint: 'name@bank'),
          )
        else
          BankFields(
            holder: _holder,
            bank: _bank,
            account: _account,
            confirm: _confirm,
            ifsc: _ifsc,
            accountType: _type,
            errors: _errors,
            anchors: _anchors,
            onAccountTypeChanged: (v) => setState(() => _type = v),
          ),
        const SizedBox(height: 8),
        HFPrimaryButton(
          label: 'SAVE & CONTINUE',
          busy: _busy,
          onPressed: _save,
        ),
        WizardStatus(_status, fontSize: 10),
      ],
    );
  }
}
