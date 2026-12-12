import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'flavors.dart';

Future<void> bootstrapCatalyst(CatalystFlavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppFlavorConfig.fromEnvironment(flavor);
  AppFlavorConfig.current = config;

  if (config.supabaseUrl.isEmpty || config.supabaseAnonKey.isEmpty) {
    throw StateError(
      'Missing SUPABASE_URL or SUPABASE_ANON_KEY for flavor ${flavor.name}.',
    );
  }

  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabaseAnonKey,
  );

  if (config.sentryDsn.isNotEmpty) {
    await SentryFlutter.init(
      (options) {
        options.dsn = config.sentryDsn;
        options.environment = flavor.name;
        options.sendDefaultPii = false;
      },
      appRunner: () => runApp(const ProviderScope(child: CatalystApp())),
    );
  } else {
    runApp(const ProviderScope(child: CatalystApp()));
  }
}
