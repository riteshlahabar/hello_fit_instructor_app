/// How a `DocumentType` is spelled on page 16.
///
/// Lifted out of `documents_screen.dart` on 02-12-2026 because the experience
/// radio names the same types in its caption ("Needs: Personal Trainer
/// certification") and the two must not drift apart.
///
/// A table rather than a `replace('_', ' ')`: "PAN" must stay upper case and
/// "Identity proof" is not what title-casing produces. The backend keeps its
/// own copy in `instructor/document-labels.ts` for the gate reasons it writes;
/// this one is only for the rows this app draws.
const _documentLabels = <String, String>{
  'ID_PROOF': 'Identity proof',
  'ADDRESS_PROOF': 'Address proof',
  'PAN': 'PAN card',
  'BANK_DETAILS': 'Bank details',
  'YOGA_CERTIFICATION': 'Certification',
  'PERSONAL_TRAINER_CERT': 'Personal Trainer certification',
  'SPECIAL_POPULATION_CERT': 'Special Population certification',
  'POLICE_VERIFICATION': 'Police verification',
  'OTHER': 'Other document',
};

/// The words for one type. An unlisted value falls back to the type itself —
/// the policy is a server setting, so a type added there reaches this screen
/// before this table does, and showing it is better than dropping the row.
String documentLabel(String docType) => _documentLabels[docType] ?? docType;

/// The same for a caption: "Personal Trainer certification, Special
/// Population certification".
String documentLabelList(List<String> docTypes) =>
    docTypes.map(documentLabel).join(', ');

/// The small hint under a row, where a type needs one (client, 10-12-2026).
const _documentHints = <String, String>{
  'BANK_DETAILS': 'Upload a photo of your bank passbook or a cancelled cheque.',
};

/// Null when the row needs no hint.
String? documentHint(String docType) => _documentHints[docType];
