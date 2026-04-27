import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config/app_theme.dart';
import 'core/config/app_routes.dart';
import 'l10n/app_localizations.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/screens/splash_screen.dart';

// Language provider
final languageProvider = StateNotifierProvider<LanguageNotifier, Locale>((ref) => LanguageNotifier());

class LanguageNotifier extends StateNotifier<Locale> {
  LanguageNotifier() : super(const Locale('en')) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('orbit_language') ?? 'en';
    state = Locale(lang);
  }

  Future<void> setLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('orbit_language', langCode);
    state = Locale(langCode);
  }

  bool get isArabic => state.languageCode == 'ar';
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: OrbitApp()));
}

class OrbitApp extends ConsumerStatefulWidget {
  const OrbitApp({super.key});

  @override
  ConsumerState<OrbitApp> createState() => _OrbitAppState();
}

class _OrbitAppState extends ConsumerState<OrbitApp> {
  bool _showSplash = true;
  bool _initialized = false;
  bool _splashDelayComplete = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(themeProvider.notifier).init();
      await ref.read(authProvider.notifier).init();
      if (!mounted) return;
      setState(() {
        _initialized = true;
        if (_splashDelayComplete) _showSplash = false;
      });
    });
  }

  void _onSplashComplete() {
    if (!mounted) return;
    setState(() {
      _splashDelayComplete = true;
      if (_initialized) _showSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider);
    final locale = ref.watch(languageProvider);

    final localizationsDelegates = [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];
    final supportedLocales = [const Locale('en'), const Locale('ar')];

    if (_showSplash || !_initialized) {
      return MaterialApp(
        title: 'ORBIT',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        supportedLocales: supportedLocales,
        home: SplashScreen(onComplete: _onSplashComplete),
      );
    }

    final router = ref.watch(routerProvider);

    return Directionality(
      textDirection: locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: MaterialApp.router(
        title: 'ORBIT',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        supportedLocales: supportedLocales,
        routerConfig: router,
      ),
    );
  }
}
