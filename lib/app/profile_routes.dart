import 'package:go_router/go_router.dart';

import '../features/onboarding/presentation/bank_account_screen.dart';
import '../features/onboarding/presentation/documents_screen.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/shell/presentation/widgets/trainer_page.dart';
import '../features/training/presentation/availability_gate.dart';
import '../features/training/presentation/training_screen.dart';

/// Page 65 and the screens its rows open. Split out of `router.dart`
/// (10-12-2026) to keep that file under 200 lines.
final profileRoutes = <GoRoute>[
  // Page 65 left the tab bar for the drawer (client, 10-12-2026), so it is a
  // pushed screen now: the same body, in the pushed-screen frame.
  GoRoute(
    path: '/profile',
    name: 'profile',
    builder: (context, state) =>
        const TrainerPage(heading: 'Profile', body: ProfileScreen()),
  ),
  GoRoute(
    path: '/profile/edit',
    name: 'profile-edit',
    builder: (context, state) => const EditProfileScreen(),
  ),
  // Page 65's rows reuse the wizard screens, told they are not in the
  // wizard so Save comes back to Profile (client, 20-11-2026).
  GoRoute(
    path: '/profile/bank',
    name: 'profile-bank',
    builder: (context, state) => const BankAccountScreen(inWizard: false),
  ),
  GoRoute(
    path: '/profile/documents',
    name: 'profile-documents',
    builder: (context, state) => const DocumentsScreen(inWizard: false),
  ),
  // Page 67 is also the shell's fifth tab (10-12-2026). This route still
  // pushes the same screen for page 65's row and the Home ring's step.
  GoRoute(
    path: '/profile/availability',
    name: 'profile-availability',
    builder: (context, state) => const AvailabilityGate(),
  ),
  // The questions that open availability (client, 24-12-2026).
  GoRoute(
    path: '/profile/training',
    name: 'profile-training',
    builder: (context, state) => const TrainingScreen(),
  ),
];
