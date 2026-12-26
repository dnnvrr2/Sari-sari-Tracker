import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/app_shell.dart';
import 'features/onboarding/language_welcome_screen.dart';
import 'l10n/app_localizations.dart';
import 'l10n/ceb_fallback_delegates.dart';
import 'state/app_providers.dart';

class SariSariApp extends ConsumerWidget {
  const SariSariApp({super.key});

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ceb'),
    Locale('en'),
  ];

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    CebMaterialLocalizations.delegate,
    CebCupertinoLocalizations.delegate,
    CebWidgetsLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(deviceSettingsProvider);
    final settings = settingsAsync.valueOrNull;

    final langCode = settings?.languageCode;
    final activeLocale = langCode == 'en'
        ? const Locale('en')
        : const Locale('ceb');
    final inAppTextScale = settings?.textScale ?? 1.0;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? 'Sari-Sari Tracker',
      theme: AppTheme.light(),
      locale: activeLocale,
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        // Combine the OS/device font size setting with the in-app text scale.
        final deviceScale = mediaQuery.textScaler.scale(16.0) / 16.0;
        final combinedScale = (deviceScale * inAppTextScale).clamp(0.75, 2.40);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(combinedScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: settingsAsync.when(
        loading: () => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
        error: (error, stackTrace) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Something went wrong. Please restart the app.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ),
        data: (data) {
          if (data.languageCode == null) {
            return const LanguageWelcomeScreen();
          }
          return const AppShell();
        },
      ),
    );
  }
}
