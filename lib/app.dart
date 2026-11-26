import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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
    _runInit();
  }

  Future<void> _runInit() async {
    // Firebase – fire-and-forget style with timeout
    if (!kIsWeb) {
      try {
        await Firebase.initializeApp().timeout(const Duration(seconds: 4));
      } catch (error) {
        debugPrint('Firebase gagal diinisialisasi: $error');
      }
    }

    // Parallel asset + prefs loading + date formatting
    final results = await Future.wait([
      rootBundle.loadString('assets/data/who_hfa_boys.json'),
      rootBundle.loadString('assets/data/who_hfa_girls.json'),
      rootBundle.loadString('assets/data/tkpi_v1.json'),
      SharedPreferences.getInstance(),
      initializeDateFormatting('id_ID'),
    ]);

    final boysJson = results[0] as String;
    final girlsJson = results[1] as String;
    final tkpiJson = results[2] as String;
    final prefs = results[3] as SharedPreferences;

    final who = WhoReference(
      boys: WhoLmsTable.fromJsonString(boysJson),
      girls: WhoLmsTable.fromJsonString(girlsJson),
    );
    WhoReference.setInstance(who);
    FoodCatalog.setInstance(FoodCatalog.fromJsonString(tkpiJson));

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
    // Both splash done and init done → show real app
    if (_splashDone && _initDone) {
      return ProviderScope(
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
      );
    }

    // Show splash (also acts as loading screen if init is slower)
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: const Color(0xFFF4F8F2)),
      home: NuriSplashScreen(onFinished: _onSplashFinished),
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
