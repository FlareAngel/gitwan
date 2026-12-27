import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_router.dart';
import 'core/config/app_config.dart';
import 'core/providers/app_providers.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const GitWanApp(),
    ),
  );
}

class GitWanApp extends ConsumerWidget {
  const GitWanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeKind = ref.watch(settingsProvider.select((s) => s.appTheme));
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '${AppConfig.appName}（${AppConfig.appChineseName}）',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(themeKind),
      // Third-party Markdown/selection widgets still use the legacy
      // flutter/material.dart types. Bridge above the Router/Navigator so
      // selection toolbars in overlay entries inherit their localizations.
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
      routerConfig: router,
    );
  }
}
