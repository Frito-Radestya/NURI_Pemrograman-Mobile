import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../domain/nutrition/nutrition_calculator.dart';
import '../../shared/ui.dart';
import '../../shared/widgets.dart';

class RecommendationTrimesterGuideCard extends StatelessWidget {
  const RecommendationTrimesterGuideCard({super.key, required this.trimester});

  final int trimester;

  @override
  Widget build(BuildContext context) {
    final target = const AkgReference().forPregnancy(trimester);
    final (title, focus, tip, microFocus) = switch (trimester) {
      1 => (
        'Trimester 1 (Minggu 1–13): Asam Folat & Anti-Mual',
        'Pembentukan tabung saraf & organ vital janin. Target energi ${target.energyKcal.round()} kkal & protein ${target.proteinG.round()} g/hari.',
        'Makan porsi kecil tapi sering (5–6x sehari), pilih kuah hangat beraroma jahe, dan utamakan folat & vitamin B6.',
        'Folat 600 mcg • Vit B6 • Besi ${target.ironMg.round()} mg',
      ),
      2 => (
        'Trimester 2 (Minggu 14–27): Tulang Janin & Cegah Anemia',
        'Pertumbuhan kerangka & organ janin (+300 kkal). Target energi ${target.energyKcal.round()} kkal & protein ${target.proteinG.round()} g/hari.',
        'Wajib ada lauk protein hewani (ikan, telur, hati, daging) setiap makan utama ditambah TTD rutin & kalsium.',
        'Kalsium 1200 mg • Besi ${target.ironMg.round()} mg + TTD • Zink ${target.zincMg.round()} mg',
      ),
      _ => (
        'Trimester 3 (Minggu 28–40): Otak Janin, Persalinan & ASI',
        'Pematangan otak, paru, dan cadangan zat besi persalinan. Target energi ${target.energyKcal.round()} kkal & protein tinggi ${target.proteinG.round()} g/hari.',
        'Tingkatkan protein hewani (+30 g), asam lemak DHA/Omega-3 dari ikan laut, serta serat & air untuk cegah sembelit.',
        'Protein ${target.proteinG.round()} g • DHA Omega-3 • Besi ${target.ironMg.round()} mg',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.stars_rounded,
                  size: 17,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            focus,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tip,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Pill(
                label: '${target.energyKcal.round()} kkal/hari',
                background: AppColors.peachSoft,
                foreground: AppColors.coral,
                fontSize: 10.5,
                bold: true,
              ),
              Pill(
                label: 'Protein ${target.proteinG.round()} g',
                background: AppColors.mint,
                foreground: AppColors.primaryDark,
                fontSize: 10.5,
                bold: true,
              ),
              Pill(
                label: microFocus,
                background: AppColors.surfaceSubtle,
                foreground: AppColors.onSurfaceVariant,
                fontSize: 10.5,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MenuIdea {
  const MenuIdea({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.kcal,
    required this.protein,
    required this.minutes,
    required this.tags,
    required this.ingredients,
    required this.steps,
    this.mealType = MealType.lunch,
    this.grams = 250,
    this.fatG = 14,
    this.carbG = 60,
    this.ironMg = 3.5,
    this.zincMg = 2.2,
    this.benefitNote,
  });

  final String id;
  final String title;
  final String subtitle;
  final String image;
  final int kcal;
  final int protein;
  final int minutes;
  final List<String> tags;
  final List<String> ingredients;
  final List<String> steps;
  final MealType mealType;
  final double grams;
  final double fatG;
  final double carbG;
  final double ironMg;
  final double zincMg;
  final String? benefitNote;

  FoodLogItem toFoodLogItem() {
    final factor = 100.0 / (grams <= 0 ? 250.0 : grams);
    return FoodLogItem(
      foodId: id,
      name: title,
      grams: grams,
      kcalPer100: kcal * factor,
      proteinPer100: protein * factor,
      fatPer100: fatG * factor,
      carbPer100: carbG * factor,
      ironPer100: ironMg * factor,
      zincPer100: zincMg * factor,
      source: FoodSource.recipe,
    );
  }
}

class RecommendationHeroBanner extends StatelessWidget {
  const RecommendationHeroBanner({
    super.key,
    required this.pregnancyMode,
    this.trimester = 2,
  });

  final bool pregnancyMode;
  final int trimester;

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (trimester) {
      1 =>
        'Trimester 1 fokus pada asam folat tinggi, vitamin B6 pereda mual, serta porsi kecil padat nutrisi.',
      2 =>
        'Trimester 2 membutuhkan tambahan +300 kkal, protein hewani, zat besi, dan kalsium untuk tulang & organ janin.',
      _ =>
        'Trimester 3 membutuhkan protein tinggi (85 g/hari), DHA Omega-3 untuk otak janin, serta zat besi persiapan persalinan & ASI.',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.peachSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pregnancyMode
                ? 'Gizi Ibu Hamil • Trimester $trimester'
                : 'Gizi Balita',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.coral,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            pregnancyMode
                ? 'Menu terukur sesuai kebutuhan tiap trimester.'
                : 'Piring kecil, gizi lengkap.',
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 20,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pregnancyMode
                ? subtitle
                : 'Setiap makan usahakan ada makanan pokok, protein hewani, sayur, dan buah.',
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class RecommendationMenuCard extends StatelessWidget {
  const RecommendationMenuCard({
    super.key,
    required this.menu,
    required this.selected,
    required this.onToggle,
    required this.onRecipe,
    this.onLogMeal,
  });

  final MenuIdea menu;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onRecipe;
  final VoidCallback? onLogMeal;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      borderColor: selected ? AppColors.primary : AppColors.line,
      color: selected ? AppColors.mint : AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MenuDishIllustration(menu: menu, width: 84, height: 84, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Pill(
                          label: menu.mealType.label,
                          background: AppColors.primarySoft,
                          foreground: AppColors.primaryDark,
                          fontSize: 10,
                          bold: true,
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: onToggle,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.muted,
                                  width: 1.5,
                                ),
                              ),
                              child: selected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      menu.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 14.5,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      menu.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: menu.tags
                          .map(
                            (tag) => Pill(
                              label: tag,
                              background: AppColors.surfaceSubtle,
                              foreground: AppColors.text,
                              fontSize: 10.5,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.line),
          const SizedBox(height: 8),
          // Baris indikator gizi (wrap fleksibel agar tidak overflow)
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    size: 14,
                    color: AppColors.amber,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${menu.kcal} kkal',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.fitness_center_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${menu.protein}g prot',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bloodtype_rounded,
                    size: 14,
                    color: AppColors.coral,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '${menu.ironMg.toStringAsFixed(1)}mg Fe',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Baris aksi (Resep & Catat)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onRecipe,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Resep',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              if (onLogMeal != null) ...[
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: onLogMeal,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 15),
                  label: const Text(
                    'Catat',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class RecommendationRecipeMetric extends StatelessWidget {
  const RecommendationRecipeMetric({
    super.key,
    required this.icon,
    required this.value,
  });
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class MenuDishIllustration extends StatelessWidget {
  const MenuDishIllustration({
    super.key,
    required this.menu,
    this.width,
    this.height,
    this.radius = 14,
  });

  final MenuIdea menu;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final gradient = _dishBackgroundGradient(menu.id);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(gradient: gradient),
        child: CustomPaint(
          size: Size(width ?? double.infinity, height ?? double.infinity),
          painter: _DishVectorPainter(dishId: menu.id),
        ),
      ),
    );
  }

  static LinearGradient _dishBackgroundGradient(String dishId) {
    if (dishId.contains('oat_pisang')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFDF5), Color(0xFFFDE8C7)],
      );
    }
    if (dishId.contains('kacang_hijau')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF0FDF4), Color(0xFFDCFCE7)],
      );
    }
    if (dishId.contains('smoothie')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF7FEE7), Color(0xFFD9F99D)],
      );
    }
    if (dishId.contains('setup_buah')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)],
      );
    }
    if (dishId.contains('ikan_bakar')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
      );
    }
    if (dishId.contains('semur')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
      );
    }
    if (dishId.contains('opor')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFEFCE8), Color(0xFFFEF08A)],
      );
    }
    if (dishId.contains('sup')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFBEB), Color(0xFFFEE2E2)],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
    );
  }
}

class _DishVectorPainter extends CustomPainter {
  const _DishVectorPainter({required this.dishId});

  final String dishId;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final baseScale = math.min(size.width, size.height);
    final r = baseScale * 0.40;

    if (dishId.contains('oat_pisang')) {
      _paintOatmealPisang(canvas, center, r);
    } else if (dishId.contains('kacang_hijau')) {
      _paintBuburKacangHijau(canvas, center, r);
    } else if (dishId.contains('smoothie')) {
      _paintSmoothieKurma(canvas, center, r);
    } else if (dishId.contains('setup_buah')) {
      _paintSetupBuah(canvas, center, r);
    } else if (dishId.contains('ikan_bakar')) {
      _paintIkanBakarKunyit(canvas, center, r);
    } else if (dishId.contains('semur')) {
      _paintSemurHatiAyam(canvas, center, r);
    } else if (dishId.contains('opor')) {
      _paintOporTelur(canvas, center, r);
    } else if (dishId.contains('sup_ayam')) {
      _paintSupAyam(canvas, center, r);
    } else if (dishId.contains('sup') || dishId.contains('bola_daging')) {
      _paintSupBola(canvas, center, r);
    } else if (dishId.contains('nasi_uduk')) {
      _paintNasiUduk(canvas, center, r);
    } else if (dishId.contains('tim') || dishId.contains('nasi')) {
      _paintNasiTim(canvas, center, r);
    } else {
      _paintBalancedPlate(canvas, center, r);
    }
  }

  void _paintOatmealPisang(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFEAD8C3), innerColor: const Color(0xFFFFFDF8));
    final oatPaint = Paint()..color = const Color(0xFFF3DEC0);
    canvas.drawCircle(center, r * 0.85, oatPaint);

    final swirlPaint = Paint()
      ..color = const Color(0xFFE8CB9E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.04;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r * 0.55),
      0.3,
      2.5,
      false,
      swirlPaint,
    );

    _drawBananaSlice(canvas, center + Offset(-r * 0.28, -r * 0.12), r * 0.26);
    _drawBananaSlice(canvas, center + Offset(r * 0.05, -r * 0.32), r * 0.26);
    _drawBananaSlice(canvas, center + Offset(r * 0.35, -r * 0.05), r * 0.26);

    final chiaPaint = Paint()..color = const Color(0xFF4A3728);
    final chiaOffsets = [
      Offset(-r * 0.15, r * 0.35),
      Offset(-r * 0.35, r * 0.25),
      Offset(-r * 0.02, r * 0.45),
      Offset(r * 0.2, r * 0.32),
      Offset(r * 0.12, r * 0.15),
      Offset(-r * 0.22, -r * 0.42),
    ];
    for (final off in chiaOffsets) {
      canvas.drawCircle(center + off, r * 0.028, chiaPaint);
    }

    _drawMintLeaves(canvas, center + Offset(-r * 0.55, -r * 0.45), r * 0.24);
  }

  void _paintBuburKacangHijau(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFD1D5DB), innerColor: const Color(0xFFF9FAFB));
    final porridgePaint = Paint()..color = const Color(0xFF5A6836);
    canvas.drawCircle(center, r * 0.85, porridgePaint);

    final santanPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.14
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(center.dx - r * 0.45, center.dy + r * 0.1)
      ..quadraticBezierTo(center.dx - r * 0.2, center.dy - r * 0.45, center.dx + r * 0.15, center.dy - r * 0.15)
      ..quadraticBezierTo(center.dx + r * 0.4, center.dy + r * 0.1, center.dx + r * 0.1, center.dy + r * 0.38);
    canvas.drawPath(path, santanPaint);

    final sugarPaint = Paint()..color = const Color(0xFF8B4513);
    canvas.drawCircle(center + Offset(-r * 0.1, -r * 0.05), r * 0.06, sugarPaint);
    canvas.drawCircle(center + Offset(r * 0.28, r * 0.2), r * 0.05, sugarPaint);

    _drawPandanLeaf(canvas, center + Offset(-r * 0.35, -r * 0.35), r * 0.32);
  }

  void _paintSetupBuah(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFA7F3D0), innerColor: const Color(0xFFF0FDFA));
    final syrupPaint = Paint()..color = const Color(0xFFFDE68A);
    canvas.drawCircle(center, r * 0.84, syrupPaint);

    final papayaPaint = Paint()..color = const Color(0xFFF97316);
    final papayaPaint2 = Paint()..color = const Color(0xFFFB923C);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(-r * 0.3, -r * 0.15), width: r * 0.32, height: r * 0.32), Radius.circular(r * 0.06)), papayaPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(-r * 0.05, r * 0.2), width: r * 0.34, height: r * 0.3), Radius.circular(r * 0.06)), papayaPaint2);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(r * 0.25, r * 0.15), width: r * 0.28, height: r * 0.28), Radius.circular(r * 0.06)), papayaPaint);

    _drawCitrusWheel(canvas, center + Offset(r * 0.2, -r * 0.25), r * 0.28);

    final seedPaint = Paint()..color = const Color(0xFF4D7C0F);
    canvas.drawOval(Rect.fromCenter(center: center + Offset(-r * 0.35, r * 0.38), width: r * 0.12, height: r * 0.06), seedPaint);
    canvas.drawOval(Rect.fromCenter(center: center + Offset(r * 0.05, -r * 0.4), width: r * 0.12, height: r * 0.06), seedPaint);
  }

  void _paintSmoothieKurma(Canvas canvas, Offset center, double r) {
    final glassRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center + Offset(0, r * 0.05), width: r * 1.05, height: r * 1.35),
      Radius.circular(r * 0.22),
    );
    final glassOutline = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06;
    final glassFill = Paint()..color = const Color(0xFFF8FAFC);
    canvas.drawRRect(glassRect, glassFill);

    final avoPaint = Paint()..color = const Color(0xFF84CC16);
    final innerRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center + Offset(0, r * 0.12), width: r * 0.95, height: r * 1.15),
      Radius.circular(r * 0.18),
    );
    canvas.drawRRect(innerRect, avoPaint);

    final swirlPaint = Paint()
      ..color = const Color(0xFF78350F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(center.dx - r * 0.35, center.dy - r * 0.15)
      ..quadraticBezierTo(center.dx + r * 0.3, center.dy, center.dx - r * 0.25, center.dy + r * 0.25)
      ..quadraticBezierTo(center.dx + r * 0.3, center.dy + r * 0.45, center.dx + r * 0.1, center.dy + r * 0.55);
    canvas.drawPath(path, swirlPaint);

    final datePaint = Paint()..color = const Color(0xFF92400E);
    canvas.drawOval(Rect.fromCenter(center: center + Offset(-r * 0.15, -r * 0.3), width: r * 0.22, height: r * 0.14), datePaint);
    canvas.drawOval(Rect.fromCenter(center: center + Offset(r * 0.18, -r * 0.32), width: r * 0.22, height: r * 0.14), datePaint);

    final strawPaint = Paint()
      ..color = const Color(0xFFFB7185)
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center + Offset(r * 0.2, -r * 0.25), center + Offset(r * 0.42, -r * 0.72), strawPaint);

    canvas.drawRRect(glassRect, glassOutline);
  }

  void _paintIkanBakarKunyit(Canvas canvas, Offset center, double r) {
    final leafPaint = Paint()..color = const Color(0xFF15803D);
    canvas.drawOval(Rect.fromCenter(center: center, width: r * 1.85, height: r * 1.4), leafPaint);
    final leafLine = Paint()
      ..color = const Color(0xFF166534)
      ..strokeWidth = r * 0.035;
    canvas.drawLine(center + Offset(-r * 0.85, 0), center + Offset(r * 0.85, 0), leafLine);

    final fishPaint = Paint()..color = const Color(0xFFD97706);
    final fishPath = Path()
      ..moveTo(center.dx - r * 0.68, center.dy)
      ..lineTo(center.dx - r * 0.85, center.dy - r * 0.25)
      ..lineTo(center.dx - r * 0.58, center.dy)
      ..lineTo(center.dx - r * 0.85, center.dy + r * 0.25)
      ..close();
    canvas.drawPath(fishPath, fishPaint);

    final fishBody = Path()
      ..moveTo(center.dx - r * 0.6, center.dy)
      ..quadraticBezierTo(center.dx - r * 0.1, center.dy - r * 0.38, center.dx + r * 0.55, center.dy)
      ..quadraticBezierTo(center.dx - r * 0.1, center.dy + r * 0.38, center.dx - r * 0.6, center.dy)
      ..close();
    canvas.drawPath(fishBody, fishPaint);

    final grillPaint = Paint()
      ..color = const Color(0xFF451A03)
      ..strokeWidth = r * 0.05
      ..strokeCap = StrokeCap.round;
    for (int i = -2; i <= 2; i++) {
      final x = center.dx + i * (r * 0.2);
      canvas.drawLine(Offset(x - r * 0.08, center.dy - r * 0.22), Offset(x + r * 0.08, center.dy + r * 0.22), grillPaint);
    }

    canvas.drawCircle(center + Offset(r * 0.38, -r * 0.05), r * 0.04, Paint()..color = const Color(0xFF1E293B));

    _drawCitrusWheel(canvas, center + Offset(r * 0.35, -r * 0.42), r * 0.22);
    _drawCucumberSlice(canvas, center + Offset(-r * 0.35, r * 0.45), r * 0.18);
  }

  void _paintOporTelur(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFE5E7EB), innerColor: const Color(0xFFFFFBEB));
    final brothPaint = Paint()..color = const Color(0xFFFACC15);
    canvas.drawCircle(center, r * 0.85, brothPaint);

    _drawEggHalf(canvas, center + Offset(-r * 0.2, -r * 0.05), r * 0.35);

    _drawTempehCube(canvas, center + Offset(r * 0.25, -r * 0.2), r * 0.25);
    _drawTempehCube(canvas, center + Offset(r * 0.3, r * 0.18), r * 0.25);

    final shallotPaint = Paint()..color = const Color(0xFF78350F);
    for (final off in [Offset(-r * 0.1, r * 0.38), Offset(0, r * 0.42), Offset(r * 0.08, r * 0.35)]) {
      canvas.drawCircle(center + off, r * 0.035, shallotPaint);
    }
  }

  void _paintSupAyam(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFCBD5E1), innerColor: const Color(0xFFF8FAFC));
    final brothPaint = Paint()..color = const Color(0xFFFEF08A);
    canvas.drawCircle(center, r * 0.85, brothPaint);

    final chickenPaint = Paint()..color = const Color(0xFFFEE2E2);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(-r * 0.28, -r * 0.18), width: r * 0.35, height: r * 0.22), Radius.circular(r * 0.08)), chickenPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(0, r * 0.25), width: r * 0.32, height: r * 0.2), Radius.circular(r * 0.08)), chickenPaint);

    _drawBroccoli(canvas, center + Offset(r * 0.28, -r * 0.15), r * 0.24);
    _drawCarrotCoin(canvas, center + Offset(-r * 0.15, r * 0.22), r * 0.16);
    _drawCarrotCoin(canvas, center + Offset(r * 0.22, r * 0.28), r * 0.15);

    canvas.drawOval(Rect.fromCenter(center: center + Offset(-r * 0.05, -r * 0.38), width: r * 0.2, height: r * 0.1), Paint()..color = const Color(0xFFFDE68A));
  }

  void _paintSupBola(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFCBD5E1), innerColor: const Color(0xFFFFF7ED));
    final brothPaint = Paint()..color = const Color(0xFFFED7AA);
    canvas.drawCircle(center, r * 0.85, brothPaint);

    _drawMeatball(canvas, center + Offset(-r * 0.25, -r * 0.18), r * 0.2);
    _drawMeatball(canvas, center + Offset(r * 0.22, -r * 0.15), r * 0.2);
    _drawMeatball(canvas, center + Offset(-r * 0.05, r * 0.22), r * 0.22);

    _drawBroccoli(canvas, center + Offset(r * 0.3, r * 0.2), r * 0.22);
    _drawCarrotCoin(canvas, center + Offset(-r * 0.35, r * 0.15), r * 0.16);
  }

  void _paintSemurHatiAyam(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFD1D5DB), innerColor: const Color(0xFFFEF3C7));
    final glazePaint = Paint()..color = const Color(0xFF451A03);
    canvas.drawCircle(center, r * 0.85, glazePaint);

    final liverPaint = Paint()..color = const Color(0xFF3B0764);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(-r * 0.25, -r * 0.12), width: r * 0.38, height: r * 0.28), Radius.circular(r * 0.08)), liverPaint);

    final potPaint = Paint()..color = const Color(0xFFFCD34D);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(r * 0.22, -r * 0.15), width: r * 0.26, height: r * 0.26), Radius.circular(r * 0.06)), potPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(r * 0.15, r * 0.25), width: r * 0.25, height: r * 0.25), Radius.circular(r * 0.06)), potPaint);

    final beanPaint = Paint()..color = const Color(0xFF22C55E)..strokeWidth = r * 0.09..strokeCap = StrokeCap.round;
    canvas.drawLine(center + Offset(-r * 0.32, r * 0.22), center + Offset(-r * 0.05, r * 0.32), beanPaint);
  }

  void _paintNasiUduk(Canvas canvas, Offset center, double r) {
    final leafPaint = Paint()..color = const Color(0xFF15803D);
    canvas.drawOval(Rect.fromCenter(center: center, width: r * 1.8, height: r * 1.45), leafPaint);

    canvas.drawCircle(center + Offset(-r * 0.15, 0), r * 0.45, Paint()..color = const Color(0xFFFFFFFF));

    final eggPaint = Paint()..color = const Color(0xFFFACC15)..strokeWidth = r * 0.08..strokeCap = StrokeCap.round;
    canvas.drawLine(center + Offset(r * 0.2, -r * 0.25), center + Offset(r * 0.48, -r * 0.15), eggPaint);
    canvas.drawLine(center + Offset(r * 0.18, -r * 0.1), center + Offset(r * 0.5, 0), eggPaint);

    _drawTempehCube(canvas, center + Offset(r * 0.28, r * 0.25), r * 0.24);

    _drawCucumberSlice(canvas, center + Offset(-r * 0.5, -r * 0.25), r * 0.16);
  }

  void _paintNasiTim(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFE2E8F0), innerColor: const Color(0xFFF8FAFC));
    canvas.drawCircle(center, r * 0.78, Paint()..color = const Color(0xFFF8FAFC));

    final topPaint = Paint()..color = const Color(0xFF9A3412);
    canvas.drawCircle(center + Offset(0, -r * 0.05), r * 0.38, topPaint);

    final tofuPaint = Paint()..color = const Color(0xFFFEF08A);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(-r * 0.12, -r * 0.08), width: r * 0.14, height: r * 0.12), Radius.circular(r * 0.03)), tofuPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center + Offset(r * 0.1, -r * 0.15), width: r * 0.14, height: r * 0.12), Radius.circular(r * 0.03)), tofuPaint);

    final scallionPaint = Paint()..color = const Color(0xFF16A34A);
    for (final off in [Offset(-r * 0.15, r * 0.2), Offset(0, r * 0.28), Offset(r * 0.18, r * 0.22), Offset(-r * 0.02, 0)]) {
      canvas.drawCircle(center + off, r * 0.035, scallionPaint);
    }
  }

  void _paintBalancedPlate(Canvas canvas, Offset center, double r) {
    _drawBowl(canvas, center, r, rimColor: const Color(0xFFCBD5E1), innerColor: const Color(0xFFFFFFFF));
    canvas.drawCircle(center + Offset(-r * 0.2, 0), r * 0.42, Paint()..color = const Color(0xFFF8FAFC));
    _drawBroccoli(canvas, center + Offset(r * 0.25, -r * 0.2), r * 0.22);
    _drawCarrotCoin(canvas, center + Offset(r * 0.3, r * 0.15), r * 0.18);
  }

  void _drawBowl(Canvas canvas, Offset center, double r, {required Color rimColor, required Color innerColor}) {
    canvas.drawCircle(center + Offset(0, r * 0.08), r * 0.95, Paint()..color = Colors.black.withValues(alpha: 0.06));
    canvas.drawCircle(center, r * 0.95, Paint()..color = rimColor);
    canvas.drawCircle(center, r * 0.88, Paint()..color = innerColor);
  }

  void _drawBananaSlice(Canvas canvas, Offset center, double radius) {
    final rimPaint = Paint()..color = const Color(0xFFEAB308);
    final pulpPaint = Paint()..color = const Color(0xFFFEF9C3);
    final dotPaint = Paint()..color = const Color(0xFF713F12);

    canvas.drawCircle(center, radius, rimPaint);
    canvas.drawCircle(center, radius * 0.88, pulpPaint);
    for (int i = 0; i < 3; i++) {
      final angle = i * 2.0944;
      final dotPos = center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.3);
      canvas.drawCircle(dotPos, radius * 0.12, dotPaint);
    }
  }

  void _drawMintLeaves(Canvas canvas, Offset center, double size) {
    final leafPaint = Paint()..color = const Color(0xFF16A34A);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.4);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: size * 0.8, height: size * 0.45), leafPaint);
    canvas.rotate(0.8);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: size * 0.65, height: size * 0.38), leafPaint);
    canvas.restore();
  }

  void _drawPandanLeaf(Canvas canvas, Offset center, double size) {
    final leafPaint = Paint()..color = const Color(0xFF166534);
    final path = Path()
      ..moveTo(center.dx - size * 0.4, center.dy + size * 0.4)
      ..lineTo(center.dx + size * 0.5, center.dy - size * 0.5)
      ..lineTo(center.dx + size * 0.2, center.dy - size * 0.1)
      ..lineTo(center.dx + size * 0.6, center.dy + size * 0.2)
      ..close();
    canvas.drawPath(path, leafPaint);
  }

  void _drawEggHalf(Canvas canvas, Offset center, double size) {
    canvas.drawOval(Rect.fromCenter(center: center, width: size * 0.9, height: size * 1.15), Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawCircle(center + Offset(0, size * 0.05), size * 0.38, Paint()..color = const Color(0xFFEAB308));
  }

  void _drawTempehCube(Canvas canvas, Offset center, double size) {
    final tempehPaint = Paint()..color = const Color(0xFFB45309);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: size, height: size), Radius.circular(size * 0.18)), tempehPaint);
    final speckPaint = Paint()..color = const Color(0xFF78350F);
    canvas.drawCircle(center + Offset(-size * 0.2, -size * 0.15), size * 0.08, speckPaint);
    canvas.drawCircle(center + Offset(size * 0.15, size * 0.2), size * 0.08, speckPaint);
  }

  void _drawMeatball(Canvas canvas, Offset center, double radius) {
    final ballPaint = Paint()..color = const Color(0xFF78350F);
    canvas.drawCircle(center, radius, ballPaint);
    final lightPaint = Paint()..color = const Color(0xFF9A3412);
    canvas.drawCircle(center + Offset(-radius * 0.25, -radius * 0.25), radius * 0.45, lightPaint);
  }

  void _drawBroccoli(Canvas canvas, Offset center, double size) {
    final darkGreen = Paint()..color = const Color(0xFF15803D);
    final midGreen = Paint()..color = const Color(0xFF16A34A);
    canvas.drawCircle(center + Offset(-size * 0.2, 0), size * 0.35, darkGreen);
    canvas.drawCircle(center + Offset(size * 0.2, 0), size * 0.35, darkGreen);
    canvas.drawCircle(center + Offset(0, -size * 0.2), size * 0.38, midGreen);
  }

  void _drawCarrotCoin(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFEA580C));
    canvas.drawCircle(center, radius * 0.55, Paint()..color = const Color(0xFFF97316));
  }

  void _drawCitrusWheel(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawCircle(center, radius * 0.88, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawCircle(center, radius * 0.78, Paint()..color = const Color(0xFFF59E0B));
    final spokePaint = Paint()..color = const Color(0xFFFFFBEB)..strokeWidth = radius * 0.08;
    for (int i = 0; i < 4; i++) {
      final angle = i * (math.pi / 4);
      canvas.drawLine(
        center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.78),
        center - Offset(math.cos(angle), math.sin(angle)) * (radius * 0.78),
        spokePaint,
      );
    }
  }

  void _drawCucumberSlice(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF4ADE80));
    canvas.drawCircle(center, radius * 0.82, Paint()..color = const Color(0xFFBBF7D0));
    canvas.drawCircle(center, radius * 0.25, Paint()..color = const Color(0xFF86EFAC));
  }

  @override
  bool shouldRepaint(_DishVectorPainter oldDelegate) => oldDelegate.dishId != dishId;
}
