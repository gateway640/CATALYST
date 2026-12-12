import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/app_localizations.dart';
import '../core/ui/catalyst_ui.dart';
import '../core/ui/theme_controller.dart';
import 'flavors.dart';
import 'router/app_router.dart';

class CatalystApp extends ConsumerWidget {
  const CatalystApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppFlavorConfig.current.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: buildCatalystTheme(Brightness.light),
      darkTheme: buildCatalystTheme(Brightness.dark),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
