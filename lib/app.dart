import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'domain/models.dart';
import 'data/app_controller.dart';
import 'data/app_repository.dart';
import 'data/auth_service.dart';
import 'data/demo_seed.dart';
import 'data/firestore_service.dart';
import 'data/local_repository.dart';
import 'data/sqlite_repository.dart';
import 'domain/growth/who_lms.dart';
import 'domain/nutrition/food_catalog.dart';
import 'features/auth/onboarding_screens.dart';
import 'features/landing/landing_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/splash/splash_screen.dart';

// ---------------------------------------------------------------------------
// Background isolate helper for heavy JSON parsing during splash.
// ---------------------------------------------------------------------------

(WhoReference, FoodCatalog) _parseStaticReferences(
  (String, String, String) raw,
) {
  final who = WhoReference(
    boys: WhoLmsTable.fromJsonString(raw.$1),
    girls: WhoLmsTable.fromJsonString(raw.$2),
  );
  final catalog = FoodCatalog.fromJsonString(raw.$3);
  return (who, catalog);
}

// ---------------------------------------------------------------------------
// Bootstrap: shows splash immediately, runs heavy init concurrently.
// ---------------------------------------------------------------------------

class NuriBootstrap extends StatefulWidget {
  const NuriBootstrap({super.key});

  @override
  State<NuriBootstrap> createState() => _NuriBootstrapState();
}

class _NuriBootstrapState extends State<NuriBootstrap> {
  bool _splashDone = false;
  bool _initDone = false;

  // Filled after init completes
  late AppRepository _repository;
  late AppState _initialState;

  @override
  void initState() {
    super.initState();
    // Defer heavy initialization until right after the first frame paints so
    // the splash screen appears immediately without main-thread contention.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runInit();
    });
  }

  Future<void> _runInit() async {
    // Run Firebase init in parallel with local asset, prefs & locale loading
    // so Firebase latency never blocks local data preparation.
    final firebaseFuture = !kIsWeb
        ? Firebase.initializeApp()
            .timeout(const Duration(seconds: 4))
            .then<void>((_) {}, onError: (Object error) {
              debugPrint('Firebase gagal diinisialisasi: $error');
            })
        : Future<void>.value();

    final results = await Future.wait([
      rootBundle.loadString('assets/data/who_hfa_boys.json'),
      rootBundle.loadString('assets/data/who_hfa_girls.json'),
      rootBundle.loadString('assets/data/tkpi_v1.json'),
      SharedPreferences.getInstance(),
      initializeDateFormatting('id_ID'),
      firebaseFuture,
    ]);

    final boysJson = results[0] as String;
    final girlsJson = results[1] as String;
    final tkpiJson = results[2] as String;
    final prefs = results[3] as SharedPreferences;

    // Parse heavy WHO & TKPI JSON off the UI thread so splash animation stays 60fps.
    final parsed = await compute(_parseStaticReferences, (
      boysJson,
      girlsJson,
      tkpiJson,
    ));
    final who = parsed.$1;
    WhoReference.setInstance(who);
    FoodCatalog.setInstance(parsed.$2);

    AppRepository repository;
    if (kIsWeb) {
      repository = LocalRepository(prefs);
    } else {
      try {
        repository = await SqliteRepository.open(legacyPrefs: prefs);
      } catch (error) {
        debugPrint(
          'Gagal membuka SqliteRepository, fallback ke LocalRepository: $error',
        );
        repository = LocalRepository(prefs);
      }
    }
    final restored = repository.load();
    final initial = restored ?? DemoSeed.build(who: who);
    if (restored == null) {
      try {
        await repository.save(initial);
      } catch (e) {
        debugPrint('Gagal menyimpan state awal ke repository: $e');
      }
    }

    _repository = repository;
    _initialState = initial;

    if (mounted) setState(() => _initDone = true);
  }

  void _onSplashFinished() {
    if (mounted) setState(() => _splashDone = true);
  }

  @override
  Widget build(BuildContext context) {
    final readyForApp = _splashDone && _initDone;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: readyForApp
            ? ProviderScope(
                key: const ValueKey('nuri_main_app'),
                overrides: [
                  localRepositoryProvider.overrideWithValue(_repository),
                  appControllerProvider.overrideWith(
                    () => AppController(
                      _initialState,
                      _repository,
                      authService: FirebaseAuthService(),
                      databaseService: FirestoreService(),
                    ),
                  ),
                ],
                child: const NuriApp(),
              )
            : MaterialApp(
                key: const ValueKey('nuri_splash_app'),
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  scaffoldBackgroundColor: const Color(0xFF0D631B),
                ),
                home: NuriSplashScreen(
                  isReady: _initDone,
                  onFinished: _onSplashFinished,
                ),
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Main app (created only after init completes)
// ---------------------------------------------------------------------------

class NuriApp extends ConsumerStatefulWidget {
  const NuriApp({super.key});

  @override
  ConsumerState<NuriApp> createState() => _NuriAppState();
}

class _NuriAppState extends ConsumerState<NuriApp> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final loggedIn = state.currentUser != null;

    Widget home;
    if (!loggedIn) {
      home = const LandingScreen();
    } else if (!state.onboardingSeen) {
      home = OnboardingGate(role: state.currentUser!.role);
    } else {
      home = const AppShell();
    }

    return MaterialApp(
      title: 'NURI',
      debugShowCheckedModeBanner: false,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: ColoredBox(
          color: AppColors.background,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(
          key: ValueKey(
            '${home.runtimeType}_${loggedIn}_${state.onboardingSeen}_${state.landingSeen}',
          ),
          child: home,
        ),
      ),
    );
  }
}
