enum CatalystFlavor { dev, staging, prod }

class AppFlavorConfig {
  const AppFlavorConfig({
    required this.flavor,
    required this.appName,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.sentryDsn,
  });

  final CatalystFlavor flavor;
  final String appName;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String sentryDsn;

  static late AppFlavorConfig current;

  static AppFlavorConfig fromEnvironment(CatalystFlavor flavor) {
    final envUrl = const String.fromEnvironment('SUPABASE_URL');
    final envAnon = const String.fromEnvironment('SUPABASE_ANON_KEY');
    final envSentry = const String.fromEnvironment('SENTRY_DSN');

    // Dev defaults to the connected Catalyst dev Supabase project; staging/prod
    // require explicit --dart-define values at build time.
    final url = envUrl.isNotEmpty
        ? envUrl
        : (flavor == CatalystFlavor.dev
            ? 'https://lccntisrpkyeeheduepi.supabase.co'
            : '');
    final anonKey = envAnon.isNotEmpty
        ? envAnon
        : (flavor == CatalystFlavor.dev
            ? 'sb_publishable_n_aUe54I4bG6_TbmOwHKOw_4D_KXx1m'
            : '');

    final name = switch (flavor) {
      CatalystFlavor.dev => 'Catalyst Dev',
      CatalystFlavor.staging => 'Catalyst Staging',
      CatalystFlavor.prod => 'Catalyst',
    };

    return AppFlavorConfig(
      flavor: flavor,
      appName: name,
      supabaseUrl: url,
      supabaseAnonKey: anonKey,
      sentryDsn: envSentry,
    );
  }
}
