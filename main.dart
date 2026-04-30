import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Orientation portrait uniquement sur mobile ──────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Initialisation Hive (cache local) ───────────────────────
  await Hive.initFlutter();

  // ── Initialisation Supabase ─────────────────────────────────
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
    debug: false, // Passer à true en développement
  );

  runApp(
    // Riverpod wrapper global
    const ProviderScope(
      child: FlowZoneApp(),
    ),
  );
}

class FlowZoneApp extends ConsumerWidget {
  const FlowZoneApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'FlowZone',
      debugShowCheckedModeBanner: false,

      // ── Thèmes ──────────────────────────────────────────────
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,

      // ── Routeur ─────────────────────────────────────────────
      routerConfig: router,

      // ── Localisation ────────────────────────────────────────
      locale: const Locale('fr', 'FR'),
    );
  }
}
