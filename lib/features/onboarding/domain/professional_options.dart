/// The fixed dropdowns behind the professional fields. Lists, not free text,
/// because the admin trainer table filters and groups on them.
///
/// Experience is **not** here: registration asks it as the four-option radio
/// (client, 03-12-2026) and the options are a server setting.
/// [qualifications] is now page 66's only — the registration dropdown was
/// deleted the same day, because the radio's label already names the
/// certification each option requires.
class ProfessionalOptions {
  const ProfessionalOptions._();

  /// Stored verbatim: `clientsTrainedBand` is a string for exactly this.
  static const clients = {
    '1-10': '1–10',
    '11-25': '11–25',
    '26-50': '26–50',
    '51-100': '51–100',
    '100+': '100+',
  };

  static const qualifications = {
    'Certified Personal Trainer': 'Certified Personal Trainer',
    'Diploma in Fitness Training': 'Diploma in Fitness Training',
    'Degree in Sports Science': 'Degree in Sports Science',
    'Physical Education': 'Physical Education',
    'Other recognised qualification': 'Other recognised qualification',
  };
}
