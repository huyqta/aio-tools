import 'package:material_ui/material_ui.dart';

import '../design/theme.dart';
import '../l10n/app_localizations.dart';
import 'app_lock.dart';
import 'home_page.dart';

class AioApp extends StatefulWidget {
  const AioApp({super.key, this.locale});

  /// Chỉ dùng trong test. Bình thường ngôn ngữ theo cài đặt của hệ điều hành.
  final Locale? locale;

  @override
  State<AioApp> createState() => _AioAppState();
}

class _AioAppState extends State<AioApp> {
  final _lock = AppLock();

  @override
  void dispose() {
    _lock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _app(widget.locale, const HomePage(), lock: _lock);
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

Widget _app(Locale? locale, Widget home, {AppLock? lock}) => MaterialApp(
  builder: lock == null
      ? null
      : (context, child) => LockGate(lock: lock, child: child!),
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
