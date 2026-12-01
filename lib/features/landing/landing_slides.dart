import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'landing_models.dart';

class LandingAnimatedSlide extends StatelessWidget {
  const LandingAnimatedSlide({super.key, required this.slide});

  final LandingSlideModel slide;

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.sizeOf(context).height;
    final cardHeight = (screenH * 0.37).clamp(220.0, 310.0);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Immersive Photo Showcase Card with Floating Smart Badges
          TweenAnimationBuilder<double>(
            key: ValueKey('card_${slide.slideType}'),
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return Opacity(
                opacity: val.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1 - val) * 18),
                  child: Transform.scale(
                    scale: 0.94 + 0.06 * val,
                    child: child,
                  ),
                ),
              );
            },
            child: _OnboardingHeroCard(
              slideType: slide.slideType,
              height: cardHeight,
            ),
          ),

          const SizedBox(height: 22),

          // 2. Editorial Typography & Feature Chips
          TweenAnimationBuilder<double>(
            key: ValueKey('text_${slide.slideType}'),
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 460),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return Opacity(
                opacity: val.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1 - val) * 14),
                  child: child,
                ),
              );
            },
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    slide.badge.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDeep,
                    height: 1.2,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    slide.desc,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      height: 1.55,
                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.9),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _SlideHighlights(slideType: slide.slideType),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingHeroCard extends StatelessWidget {
  const _OnboardingHeroCard({
    required this.slideType,
    required this.height,
  });

  final int slideType;
  final double height;

  String get _imagePath => switch (slideType) {
        1 => 'assets/images/hero_family.jpg',
        2 => 'assets/images/hero_baby.jpg',
        _ => 'assets/images/menu_nasi_tim_ikan.jpg',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              _imagePath,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.primarySoft,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.spa_rounded,
                  size: 64,
                  color: AppColors.primary,
                ),
              ),
            ),
            // Refined gradient scrim so floating cards stay crisp
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.12),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.62),
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),

            // Top floating badge
            Positioned(
              top: 14,
              left: 14,
              child: _GlassChip(
                icon: switch (slideType) {
                  1 => Icons.favorite_rounded,
                  2 => Icons.show_chart_rounded,
                  _ => Icons.auto_awesome_rounded,
                },
                label: switch (slideType) {
                  1 => '1.000 Hari Pertama',
                  2 => 'Kurva Standar WHO',
                  _ => 'AI Scan Gizi NURI',
                },
              ),
            ),

            // Bottom floating preview card tailored to each slide
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: switch (slideType) {
                1 => const _FloatingInfoOverlay(
                    icon: Icons.verified_user_rounded,
                    title: 'Terhubung dengan Posyandu',
                    subtitle: 'Pantau kehamilan, balita & gizi dalam satu aplikasi',
                  ),
                2 => const _FloatingGrowthOverlay(),
                _ => const _FloatingNutritionOverlay(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  const _GlassChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingInfoOverlay extends StatelessWidget {
  const _FloatingInfoOverlay({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDeep,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingGrowthOverlay extends StatelessWidget {
  const _FloatingGrowthOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pertumbuhan Normal',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDeep,
                  ),
                ),
                Text(
                  'TB/U & BB/U otomatis terhitung akurat',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Z +0.4',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingNutritionOverlay extends StatelessWidget {
  const _FloatingNutritionOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Deteksi Gizi Otomatis',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDeep,
                  ),
                ),
                Text(
                  'Kalori, protein & zat besi berbasis TKPI 2017',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'AI',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideHighlights extends StatelessWidget {
  const _SlideHighlights({required this.slideType});

  final int slideType;

  @override
  Widget build(BuildContext context) {
    final items = switch (slideType) {
      1 => const [
          (Icons.pregnant_woman_rounded, 'Ibu Hamil'),
          (Icons.child_care_rounded, 'Balita'),
          (Icons.local_hospital_rounded, 'Kader Posyandu'),
        ],
      2 => const [
          (Icons.insights_rounded, 'Grafik WHO'),
          (Icons.health_and_safety_rounded, 'Deteksi Dini'),
          (Icons.history_rounded, 'Riwayat Lengkap'),
        ],
      _ => const [
          (Icons.camera_enhance_rounded, 'Scan Kamera'),
          (Icons.restaurant_menu_rounded, 'Ide Menu'),
          (Icons.fact_check_rounded, 'Data TKPI'),
        ],
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final item in items)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.$1, size: 14, color: AppColors.primary),
                const SizedBox(width: 5),
                Text(
                  item.$2,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
