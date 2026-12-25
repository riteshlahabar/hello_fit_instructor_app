import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'app/session_scope.dart';
import 'core/push/push_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/bookings/presentation/end_reminder_host.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Android reads android/app/google-services.json at build time, so no
  // options are passed here. A failure must not stop the app: a handset with
  // no Play Services still has to open, just without push.
  try {
    await Firebase.initializeApp();
  } catch (error) {
    debugPrint('Firebase did not start — push is off this run: $error');
  }

  runApp(const SessionScope(child: TrainerApp()));
}

class TrainerApp extends ConsumerWidget {
  const TrainerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts push on sign-in, stops it on sign-out. No value of its own.
    ref.watch(pushBinderProvider);

    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'HelloFit Trainer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      builder: (context, child) =>
          EndReminderHost(router: router, child: child!),
    );
  }
}
