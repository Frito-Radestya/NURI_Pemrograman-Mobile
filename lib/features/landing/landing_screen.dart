import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_controller.dart';
import '../../domain/models.dart';
import '../auth/onboarding_screens.dart';
import 'landing_models.dart';
import 'landing_role_selection.dart';
import 'landing_slides.dart';

class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0; // 0, 1, 2 = Slides 1..3; 3 = Pilih Peran
  UserRole _selectedRole = UserRole.mother;

  static const List<LandingSlideModel> _slides = [
    LandingSlideModel(
      badge: '01 • Kenali NURI',
      title: 'Setiap Anak Berhak Tumbuh Sehat',
      desc:
          'Pendamping harian untuk ibu hamil, keluarga, dan kader dalam mencegah stunting sejak 1.000 hari pertama kehidupan.',
      slideType: 1,
    ),
    LandingSlideModel(
      badge: '02 • Pantau Pertumbuhan',
      title: 'Pantau Setiap Tahap Pertumbuhannya',
      desc:
          'Catat tinggi dan berat badan si kecil secara rutin, lalu lihat status pertumbuhannya berdasarkan kurva standar WHO.',
      slideType: 2,
    ),
    LandingSlideModel(
      badge: '03 • Penuhi Nutrisi',
      title: 'Nutrisi Tepat, Tumbuh Lebih Optimal',
      desc:
          'Foto makanan dengan kamera AI NURI, cek kecukupan kalori & zat besi harian, serta temukan ide menu bergizi.',
      slideType: 3,
    ),
  ];

  void _goToSlide(int idx) {
    HapticFeedback.selectionClick();
    _pageController.animateToPage(
      idx,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _nextSlide() {
    HapticFeedback.lightImpact();
    if (_currentIndex < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _confirmRole() {
    HapticFeedback.mediumImpact();
    ref.read(appControllerProvider.notifier).setLandingSeen();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LoginScreen(initialRole: _selectedRole),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isRolePage = _currentIndex == 3;
    final bool isLastIntroSlide = _currentIndex == 2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFF4F9F3),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F9F3),
        body: Stack(
          children: [
            // Soft organic ambient shapes
            Positioned(
              top: -70,
              right: -70,
              child: IgnorePointer(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondaryFixed.withValues(alpha: 0.16),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -70,
              child: IgnorePointer(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.06),
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  // 1. Modern Top Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.12),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(5),
                              child: Image.asset(
                                'assets/images/nuri_logo_mark.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.spa_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'NURI',
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16.5,
                                    letterSpacing: 1.0,
                                    height: 1.05,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                Text(
                                  'Ibu & Balita Sehat',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: !isRolePage
                              ? TextButton(
                                  key: const ValueKey('btn_skip'),
                                  onPressed: () => _goToSlide(3),
                                  style: TextButton.styleFrom(
                                    backgroundColor:
                                        AppColors.primary.withValues(alpha: 0.08),
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  child: const Text(
                                    'Lewati',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              : TextButton.icon(
                                  key: const ValueKey('btn_back'),
                                  onPressed: () => _goToSlide(2),
                                  style: TextButton.styleFrom(
                                    backgroundColor:
                                        AppColors.primary.withValues(alpha: 0.08),
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'Kembali',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),

                  // 2. Slide Stage (PageView)
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      onPageChanged: (index) =>
                          setState(() => _currentIndex = index),
                      children: [
                        for (final slide in _slides)
                          LandingAnimatedSlide(slide: slide),
                        LandingRoleSelectionPage(
                          selectedRole: _selectedRole,
                          onSelectRole: (role) =>
                              setState(() => _selectedRole = role),
                          onConfirmRole: _confirmRole,
                        ),
                      ],
                    ),
                  ),

                  // 3. Modern Footer for Slides 1..3
                  if (!isRolePage)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 6, 22, 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (i) {
                              final bool isActive = i == _currentIndex;
                              return GestureDetector(
                                onTap: () => _goToSlide(i),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutCubic,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  height: 8,
                                  width: isActive ? 30 : 8,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? AppColors.primary
                                        : AppColors.primary
                                            .withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary,
                                    AppColors.primaryContainer,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.28),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: _nextSlide,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      isLastIntroSlide
                                          ? 'Mulai Sekarang'
                                          : 'Lanjut',
                                      style: const TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 19,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
