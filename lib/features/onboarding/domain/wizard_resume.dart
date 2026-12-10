import '../../profile/domain/instructor_profile.dart';

/// Where a half-finished applicant belongs in the wizard.
///
/// Client, 20-11-2026: "if applicant is mid-registration then skip the
/// registration which information fill up and show next registration screen."
/// So an applicant who comes back does not retype page 12 — they land on the
/// first page they have not filled yet.
///
/// The order is the wizard's own `context.push` chain, not the route table's,
/// which is alphabetical by accident.
const wizardOrder = <String>[
  '/onboarding/profile',
  '/onboarding/personal',
  '/onboarding/professional',
  '/onboarding/specialisation',
  '/onboarding/documents',
  '/onboarding/service-area',
  '/onboarding/bank',
];

bool _blank(String? value) => value == null || value.trim().isEmpty;

/// Page 12 — name, gender, date of birth.
bool _profileDone(InstructorProfile p) =>
    !_blank(p.name) && !_blank(p.gender) && p.dob != null;

/// Page 13 — the permanent address and the emergency contact. `landmark` is
/// optional on the screen, so it is not a gate; `pincode` is, because the
/// screen validates it.
///
/// The emergency contact joined the gate on 01-12-2026 (client), which is how
/// an applicant who registered before that date is asked for it: it is a
/// starred field and submission is deliberately **not** blocked on it, so
/// resume is the one place that brings them back to fill it in.
///
/// The current address is not a gate — ticking "same as permanent" is a
/// complete answer, and the API refuses to store the one incomplete state.
bool _personalDone(InstructorProfile p) =>
    !_blank(p.contact.addressLine) &&
    !_blank(p.contact.city) &&
    !_blank(p.contact.state) &&
    !_blank(p.contact.pincode) &&
    !_blank(p.contact.emergencyContactName) &&
    !_blank(p.contact.emergencyContactRelation) &&
    !_blank(p.contact.emergencyContactMobile);

/// Page 14 — professional background: the experience pick and the bio, which
/// are the screen's own two starred fields (client, 03-12-2026).
///
/// Exactly the fields page 14 refuses to continue without, so resume can never
/// land an applicant on a screen they are able to leave. `clientsTrainedBand`
/// and `institute` are optional on the screen and so are not gates; the
/// experience pick is also what widens `missingDocuments`, so it is judged
/// before page 16. A trainer who registered before 02-12-2026 has a NULL
/// `experienceOption` — nothing was backfilled and `POST submit` now refuses
/// without it — and this is what brings them back to pick one.
bool _professionalDone(InstructorProfile p) =>
    p.experienceOption != null && (p.bio ?? '').trim().length >= 20;

/// Page 15 — at least one speciality.
bool _specialisationDone(InstructorProfile p) => p.specialisations.isNotEmpty;

/// Page 16 — every document the API says is required is uploaded.
///
/// The experience pick is no longer judged here: it moved to page 14
/// (client, 03-12-2026), and page 14 is checked first, so an applicant
/// without a pick is sent there and never reaches this gate with a short
/// `missingDocuments` list.
bool _documentsDone(InstructorProfile p) =>
    p.onboarding.missingDocuments.isEmpty;

/// Page 18 — at least one service area, and a travel radius.
///
/// Counts areas rather than reading `contact.serviceLocality` (client,
/// 03-12-2026): the page saves Google-picked areas into their own table now
/// and never writes that column, so the old test would send every trainer
/// back to page 18 for good.
bool _serviceAreaDone(InstructorProfile p) =>
    p.serviceAreaCount > 0 && (p.travelRadiusKm ?? 0) > 0;

/// The first wizard page this applicant has not finished.
///
/// Page 20 (bank) is the last resume target: whether an account is on file
/// takes a second request, and the bank screen already renders the saved
/// account when there is one, so landing there costs an approved trainer
/// nothing and never strands an unfinished one.
String wizardResumeRoute(InstructorProfile? profile) {
  if (profile == null) return wizardOrder.first;

  final done = <bool>[
    _profileDone(profile),
    _personalDone(profile),
    _professionalDone(profile),
    _specialisationDone(profile),
    _documentsDone(profile),
    _serviceAreaDone(profile),
  ];

  for (var i = 0; i < done.length; i++) {
    if (!done[i]) return wizardOrder[i];
  }
  return '/onboarding/bank';
}

/// Where a signed-in trainer belongs, from their profile alone.
///
/// No profile at all (or a profile that could not be read) means the wizard
/// from the top. After that the question is one flag: **is registration
/// finished** — the whole wizard through the document upload, which is what
/// the API stamps on `POST submit` (client, 02-12-2026). Verifying an OTP is
/// not registration, so an unfinished applicant resumes the wizard however
/// many times they sign in.
///
/// Registered is not approved: a trainer waiting on review, and a rejected
/// one, both land home — `submit` leaves the stage at DOCUMENTS_SUBMITTED and
/// only an admin sets APPROVED, so gating the shell on approval stranded every
/// waiting trainer in the wizard (client, 20-11-2026). The dashboard banner
/// carries the news in both cases.
///
/// This is deliberately a pure function of the profile, not of the sign-in
/// response: `hasInstructorProfile` has been true for brand-new numbers since
/// the API started creating an instructor stub on first login (27-11-2026).
String landingRouteFor(InstructorProfile? profile) {
  if (profile == null) return wizardOrder.first;
  if (profile.onboarding.registered) return '/';
  return wizardResumeRoute(profile);
}
