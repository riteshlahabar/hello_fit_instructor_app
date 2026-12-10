import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/onboarding/domain/document_labels.dart';
import 'package:trainer_app/features/onboarding/domain/experience_option.dart';

/// Page 16's experience radio (client, 02-12-2026). The four options are a
/// server setting, so what is tested here is only that the app reads the shape
/// faithfully and never needs a percent of its own.
void main() {
  group('ExperienceOption reads the API shape', () {
    test('a one-certificate option', () {
      final option = ExperienceOption.fromJson(const {
        'key': 'PT_UPTO_2Y',
        'label': '0 to 2 years with mandatory Personal Trainer certification',
        'certificates': ['PERSONAL_TRAINER_CERT'],
        'trainerSharePct': 55,
      });

      expect(option.key, 'PT_UPTO_2Y');
      // Verbatim: the sentence is the option, so nothing trims or re-words it.
      expect(option.label, contains('mandatory Personal Trainer'));
      expect(option.certificates, ['PERSONAL_TRAINER_CERT']);
      expect(option.trainerSharePct, 55);
    });

    test('a two-certificate option turns both upload slots on', () {
      final option = ExperienceOption.fromJson(const {
        'key': 'PT_SP_3Y_PLUS',
        'label':
            '3+ years with mandatory Personal Trainer and Special Population '
            'certifications',
        'certificates': ['PERSONAL_TRAINER_CERT', 'SPECIAL_POPULATION_CERT'],
        'trainerSharePct': 70,
      });

      expect(option.certificates.length, 2);
      expect(option.trainerSharePct, 70);
    });

    test('a payload short of its lists does not throw', () {
      // The list is a setting an admin can edit; a row missing a field must
      // leave a drawable card rather than crash the whole radio.
      final option = ExperienceOption.fromJson(const {'key': 'X'});

      expect(option.certificates, isEmpty);
      expect(option.trainerSharePct, 0);
    });
  });

  group('document labels', () {
    test('the two certificate types read as the client wrote them', () {
      expect(
        documentLabel('PERSONAL_TRAINER_CERT'),
        'Personal Trainer certification',
      );
      expect(
        documentLabel('SPECIAL_POPULATION_CERT'),
        'Special Population certification',
      );
      expect(
        documentLabelList(const [
          'PERSONAL_TRAINER_CERT',
          'SPECIAL_POPULATION_CERT',
        ]),
        'Personal Trainer certification, Special Population certification',
      );
    });

    test('a type this table has not met yet still names itself', () {
      expect(documentLabel('GST_CERTIFICATE'), 'GST_CERTIFICATE');
    });
  });
}
