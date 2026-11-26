import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nuri/core/theme/app_theme.dart';
import 'package:nuri/data/app_controller.dart';
import 'package:nuri/data/app_repository.dart';
import 'package:nuri/data/demo_seed.dart';
import 'package:nuri/data/local_repository.dart';
import 'package:nuri/domain/growth/who_lms.dart';
import 'package:nuri/domain/nutrition/food_catalog.dart';
import 'package:nuri/features/kader/kader_home.dart';
import 'package:nuri/features/mother/mother_home.dart';
import 'package:nuri/features/shell/app_shell.dart';

void main() {
  late AppRepository repository;
  late WhoReference who;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID');
    who = WhoReference(
      boys: WhoLmsTable.fromJsonString(
        await rootBundle.loadString('assets/data/who_hfa_boys.json'),
      ),
      girls: WhoLmsTable.fromJsonString(
        await rootBundle.loadString('assets/data/who_hfa_girls.json'),
      ),
    );
    WhoReference.setInstance(who);
    FoodCatalog.setInstance(
      FoodCatalog.fromJsonString(
        await rootBundle.loadString('assets/data/tkpi_v1.json'),
      ),
    );
  });

  Future<void> pumpShell(
    WidgetTester tester, {
    required String userId,
    bool pregnancyContext = true,
  }) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repository = LocalRepository(prefs);
    final initial = DemoSeed.build(who: who).copyWith(
      currentUserId: userId,
      onboardingSeen: true,
      landingSeen: true,
      pregnancyContext: pregnancyContext,
      selectedChildId: 'c_rafi',
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localRepositoryProvider.overrideWithValue(repository),
          appControllerProvider.overrideWith(
            () => AppController(initial, repository),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const AppShell(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
  }

  testWidgets('beranda ibu tampil tanpa overflow pada layar 390x844', (
    tester,
  ) async {
    await pumpShell(tester, userId: 'u_ibu');
    expect(find.byType(MotherHomeScreen), findsOneWidget);
    expect(find.text('Aksi cepat'), findsOneWidget);
  });

  testWidgets('beranda kader tampil tanpa overflow pada layar 390x844', (
    tester,
  ) async {
    await pumpShell(tester, userId: 'u_kader');
    expect(find.byType(KaderHomeScreen), findsOneWidget);
    expect(find.text('Menu cepat'), findsOneWidget);
  });
}
