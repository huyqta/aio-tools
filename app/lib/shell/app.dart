import 'package:material_ui/material_ui.dart';

import '../design/theme.dart';
import '../l10n/app_localizations.dart';
import 'home_page.dart';

class AioApp extends StatelessWidget {
  const AioApp({super.key, this.locale});

  /// Chỉ dùng trong test. Bình thường ngôn ngữ theo cài đặt của hệ điều hành.
  final Locale? locale;

  @override
  Widget build(BuildContext context) => _app(locale, const HomePage());
}

/// Hiển thị khi thư viện Rust không nạp được.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) => _app(
    null,
    Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              AppLocalizations.of(context).startupError,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _app(Locale? locale, Widget home) => MaterialApp(
  onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
  debugShowCheckedModeBanner: false,
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  // Máy dùng ngôn ngữ thứ ba thì hiển thị tiếng Anh, không phải tiếng Việt.
  localeListResolutionCallback: (preferred, supported) {
    for (final want in preferred ?? const <Locale>[]) {
      for (final have in supported) {
        if (have.languageCode == want.languageCode) return have;
      }
    }
    return const Locale('en');
  },
  theme: aioTheme(Brightness.light),
  darkTheme: aioTheme(Brightness.dark),
  home: home,
);
