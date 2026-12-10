/// Which screen finishes a completion step — the ring's tap target.
///
/// The keys are the API's (`profile-completion.ts`) and are never renamed
/// there, so this map is the whole contract between the two sides. A key this
/// build does not know returns null rather than guessing a route.
///
/// Photo, personal details, the address block and the professional summary are
/// all sections of **one** screen — page 66 Edit Profile — so four keys share
/// `/profile/edit`. Specialisations and documents kept their own screens.
///
/// `availability` is page 67, live since 04-12-2026 (point 28a). Every one of
/// the API's eight step keys now has a screen, so the snack bar below is the
/// fallback for a key a *future* API adds and this build does not know.
String? completionStepRoute(String? key) => switch (key) {
  'photo' || 'personal' || 'address' || 'professional' => '/profile/edit',
  'categories' => '/onboarding/specialisation',
  'documents' => '/profile/documents',
  'bank' => '/profile/bank',
  'availability' => '/profile/availability',
  _ => null,
};

/// What to say when a step has nowhere to go. Shown as a snack bar, because a
/// tap that does nothing at all reads as a broken card.
const completionStepUnavailable =
    'That step is not in this version of the app yet.';
