import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/app_theme.dart';
import 'config/routes.dart';
import 'l10n/app_localizations.dart';
import 'providers/locale_provider.dart';

class DexClientApp extends ConsumerWidget {
  const DexClientApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final isDark = ref.watch(themeModeProvider);

    // تحميل الإعدادات المحفوظة مرة واحدة عند بدء التطبيق
    ref.listen<AsyncValue<dynamic>>(sharedPreferencesProvider, (_, next) {
      next.whenData(
        (prefs) => ref.read(settingsProvider.notifier).load(prefs),
      );
    });

    return MaterialApp.router(
      title: 'DEX-Agency',
      debugShowCheckedModeBanner: false,
      theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
      routerConfig: router,
      locale: Locale(locale),
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
