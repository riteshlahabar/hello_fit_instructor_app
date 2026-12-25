import 'package:flutter/material.dart';

import '../../../../core/forms/form_errors.dart';
import '../../../profile/domain/bank_account.dart';
import '../../domain/bank_form_rules.dart';
import 'bank_fields.dart';

/// Page 20's form: what it holds and what it refuses. The screen owns the
/// layout, the read and the save. The rules are `domain/bank_form_rules.dart`.
class BankForm {
  final holder = TextEditingController();
  final bank = TextEditingController();
  final account = TextEditingController();
  final confirm = TextEditingController();
  final ifsc = TextEditingController();
  final upi = TextEditingController();
  final errors = FormErrors(bankFieldLabels);

  /// `BANK` or `UPI`.
  String method = 'BANK';
  String accountType = 'SAVINGS';

  void dispose() {
    for (final c in [holder, bank, account, confirm, ifsc, upi]) {
      c.dispose();
    }
  }

  /// Everything but the number, which is typed again to change it.
  void prefill(BankAccount saved) {
    method = saved.payoutMethod;
    holder.text = saved.holderName ?? '';
    bank.text = saved.bankName ?? '';
    ifsc.text = saved.ifsc ?? '';
    upi.text = saved.upiId ?? '';
    accountType = saved.accountType ?? 'SAVINGS';
  }

  bool validate() {
    errors
      ..clear()
      ..addAll(
        bankFormErrors(
          method: method,
          holder: holder.text,
          bank: bank.text,
          account: account.text,
          confirm: confirm.text,
          ifsc: ifsc.text,
          upi: upi.text,
        ),
      );
    return errors.isEmpty;
  }
}
