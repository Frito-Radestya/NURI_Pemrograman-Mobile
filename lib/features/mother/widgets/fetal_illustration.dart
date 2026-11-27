import 'dart:math';
import 'package:flutter/material.dart';

/// Soft 2D illustration of embryo/fetus that changes dynamically
/// based on gestational week. Uses CustomPainter for zero-dependency,
/// vector-based rendering with pastel sage/green/cream palette.
///
/// fetalStage: 0–7 mapping from PregnancyProgress
///   0 = weeks ~4 (blastocyst)
///   1 = weeks 5–7 (early embryo)
///   2 = weeks 8–11 (embryo with limb buds)
///   3 = weeks 12–16 (early fetus T1/T2)
///   4 = weeks 18–22 (mid fetus T2)
///   5 = weeks 24–28 (late T2)
///   6 = weeks 30–34 (T3 early)
///   7 = weeks 36–40 (T3 full term)
class FetalIllustration extends StatelessWidget {
  const FetalIllustration({
    super.key,
    required this.stage,
    required this.weeks,
    this.size = 120,
  });

  final int stage;
  final int weeks;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FetalPainter(stage: stage, weeks: weeks),
      ),
    );
  }
}

class _FetalPainter extends CustomPainter {
  _FetalPainter({required this.stage, required this.weeks});

  final int stage;
  final int weeks;

  // Soft pastel palette matching NURI's organic/sage aesthetic
  static const _bgCircle = Color(0xFFE8F5E9); // very soft mint
  static const _bgRing = Color(0xFFDCEDDF); // slightly deeper ring
  static const _bodyLight = Color(0xFFFFF3E8); // warm cream/peach for skin
  static const _bodyMid = Color(0xFFFFE0C2); // slightly deeper peach
  static const _bodyDark = Color(0xFFD4A98A); // shadow tone
  static const _accent = Color(0xFF8CB896); // sage green accent
  static const _heartColor = Color(0xFFE8878C); // soft pink for heart
  static const _eyeColor = Color(0xFF5D6B5E); // dark sage for eyes

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // Draw ambient background circle
    _drawBackground(canvas, cx, cy, r);

    // Draw stage-specific illustration
    switch (stage.clamp(0, 7)) {
      case 0:
        _drawBlastocyst(canvas, cx, cy, r);
      case 1:
        _drawEarlyEmbryo(canvas, cx, cy, r);
      case 2:
        _drawEmbryo(canvas, cx, cy, r);
      case 3:
        _drawEarlyFetus(canvas, cx, cy, r);
      case 4:
        _drawMidFetus(canvas, cx, cy, r);
      case 5:
        _drawLateFetusT2(canvas, cx, cy, r);
      case 6:
        _drawFetusT3Early(canvas, cx, cy, r);
      case 7:
        _drawFullTermFetus(canvas, cx, cy, r);
    }
  }

  void _drawBackground(Canvas canvas, double cx, double cy, double r) {
    // Outer soft ring
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()..color = _bgRing.withValues(alpha: 0.5),
    );
    // Inner background
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.88,
      Paint()..color = _bgCircle.withValues(alpha: 0.6),
    );
    // Subtle radial glow
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.6,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  // ── Stage 0: Blastocyst (week ~4) ──
  void _drawBlastocyst(Canvas canvas, double cx, double cy, double r) {
    final s = r * 0.35; // small cluster
    final paint = Paint()..style = PaintingStyle.fill;

    // Draw cluster of cells
    final cells = [
      Offset(cx, cy - s * 0.3),
      Offset(cx - s * 0.5, cy + s * 0.2),
      Offset(cx + s * 0.5, cy + s * 0.2),
      Offset(cx - s * 0.25, cy - s * 0.55),
      Offset(cx + s * 0.25, cy - s * 0.55),
      Offset(cx, cy + s * 0.5),
      Offset(cx - s * 0.5, cy - s * 0.2),
      Offset(cx + s * 0.5, cy - s * 0.2),
    ];

    // Outer membrane
    canvas.drawCircle(
      Offset(cx, cy),
      s * 1.1,
      paint..color = _accent.withValues(alpha: 0.15),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      s * 1.1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _accent.withValues(alpha: 0.35),
    );

    for (int i = 0; i < cells.length; i++) {
      final cellR = s * (0.22 + (i % 3) * 0.04);
      canvas.drawCircle(
        cells[i],
        cellR,
        paint..color = i < 4 ? _bodyLight : _bodyMid,
      );
      canvas.drawCircle(
        cells[i],
        cellR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = _bodyDark.withValues(alpha: 0.3),
      );
    }
  }

  // ── Stage 1: Early embryo (weeks 5-7) ──
  void _drawEarlyEmbryo(Canvas canvas, double cx, double cy, double r) {
    final s = r * 0.55;
    final paint = Paint()..style = PaintingStyle.fill;

    // Yolk sac
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + s * 0.4, cy + s * 0.3), width: s * 0.5, height: s * 0.4),
      paint..color = _accent.withValues(alpha: 0.2),
    );

    // C-shaped embryo body
    final bodyPath = Path();
    bodyPath.moveTo(cx, cy - s * 0.6);
    bodyPath.cubicTo(
      cx + s * 0.5, cy - s * 0.5,
      cx + s * 0.5, cy + s * 0.3,
      cx + s * 0.1, cy + s * 0.5,
    );
    bodyPath.cubicTo(
      cx - s * 0.1, cy + s * 0.55,
      cx - s * 0.3, cy + s * 0.3,
      cx - s * 0.2, cy + s * 0.1,
    );
    bodyPath.cubicTo(
      cx - s * 0.15, cy - s * 0.1,
      cx - s * 0.2, cy - s * 0.4,
      cx, cy - s * 0.6,
    );
    bodyPath.close();

    // Shadow
    canvas.drawPath(
      bodyPath.shift(const Offset(2, 2)),
      paint..color = _bodyDark.withValues(alpha: 0.1),
    );
    // Body fill
    canvas.drawPath(bodyPath, paint..color = _bodyLight);
    // Body outline
    canvas.drawPath(
      bodyPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _bodyDark.withValues(alpha: 0.35),
    );

    // Head bump (larger proportional head)
    canvas.drawCircle(
      Offset(cx + s * 0.05, cy - s * 0.4),
      s * 0.22,
      paint..color = _bodyLight,
    );

    // Tiny heartbeat dot
    canvas.drawCircle(
      Offset(cx + s * 0.15, cy - s * 0.05),
      s * 0.07,
      paint..color = _heartColor.withValues(alpha: 0.7),
    );
  }

  // ── Stage 2: Embryo with limbs (weeks 8-11) ──
  void _drawEmbryo(Canvas canvas, double cx, double cy, double r) {
    final s = r * 0.6;
    final paint = Paint()..style = PaintingStyle.fill;

    // Body - still C-shaped but more defined
    final bodyPath = Path();
    bodyPath.moveTo(cx - s * 0.05, cy - s * 0.55);
    bodyPath.cubicTo(
      cx + s * 0.4, cy - s * 0.55,
      cx + s * 0.45, cy + s * 0.1,
      cx + s * 0.15, cy + s * 0.5,
    );
    bodyPath.cubicTo(
      cx, cy + s * 0.6,
      cx - s * 0.25, cy + s * 0.5,
      cx - s * 0.3, cy + s * 0.25,
    );
    bodyPath.cubicTo(
      cx - s * 0.35, cy,
      cx - s * 0.3, cy - s * 0.35,
      cx - s * 0.05, cy - s * 0.55,
    );
    bodyPath.close();

    canvas.drawPath(
      bodyPath.shift(const Offset(2, 2)),
      paint..color = _bodyDark.withValues(alpha: 0.08),
    );
    canvas.drawPath(bodyPath, paint..color = _bodyLight);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _bodyDark.withValues(alpha: 0.3),
    );

    // Head (proportionally large)
    final headCenter = Offset(cx + s * 0.05, cy - s * 0.38);
    canvas.drawOval(
      Rect.fromCenter(center: headCenter, width: s * 0.5, height: s * 0.45),
      paint..color = _bodyLight,
    );
    canvas.drawOval(
      Rect.fromCenter(center: headCenter, width: s * 0.5, height: s * 0.45),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = _bodyDark.withValues(alpha: 0.25),
    );

    // Eye dot
    canvas.drawCircle(
      Offset(cx + s * 0.15, cy - s * 0.42),
      s * 0.04,
      paint..color = _eyeColor.withValues(alpha: 0.5),
    );

    // Arm buds
    final armPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = _bodyMid;
    canvas.drawLine(
      Offset(cx + s * 0.3, cy - s * 0.1),
      Offset(cx + s * 0.45, cy + s * 0.05),
      armPaint,
    );
    canvas.drawLine(
      Offset(cx - s * 0.2, cy + s * 0.05),
      Offset(cx - s * 0.38, cy + s * 0.15),
      armPaint,
    );

    // Leg buds
    canvas.drawLine(
      Offset(cx + s * 0.05, cy + s * 0.45),
      Offset(cx + s * 0.15, cy + s * 0.6),
      armPaint,
    );
    canvas.drawLine(
      Offset(cx - s * 0.1, cy + s * 0.4),
      Offset(cx - s * 0.15, cy + s * 0.58),
      armPaint,
    );

    // Heart
    canvas.drawCircle(
      Offset(cx + s * 0.12, cy - s * 0.05),
      s * 0.06,
      paint..color = _heartColor.withValues(alpha: 0.6),
    );
  }

  // ── Stage 3: Early fetus (weeks 12-16) ──
  void _drawEarlyFetus(Canvas canvas, double cx, double cy, double r) {
    final s = r * 0.65;
    final paint = Paint()..style = PaintingStyle.fill;

    // Body - more upright, recognizably human
    final bodyPath = Path();
    bodyPath.moveTo(cx, cy - s * 0.2);
    bodyPath.cubicTo(
      cx + s * 0.25, cy - s * 0.2,
      cx + s * 0.3, cy + s * 0.15,
      cx + s * 0.2, cy + s * 0.4,
    );
    bodyPath.lineTo(cx - s * 0.15, cy + s * 0.4);
    bodyPath.cubicTo(
      cx - s * 0.3, cy + s * 0.15,
      cx - s * 0.25, cy - s * 0.2,
      cx, cy - s * 0.2,
    );
    bodyPath.close();

    canvas.drawPath(
      bodyPath.shift(const Offset(1.5, 1.5)),
      paint..color = _bodyDark.withValues(alpha: 0.07),
    );
    canvas.drawPath(bodyPath, paint..color = _bodyLight);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = _bodyDark.withValues(alpha: 0.2),
    );

    // Head
    final headCenter = Offset(cx, cy - s * 0.42);
    canvas.drawCircle(headCenter, s * 0.25, paint..color = _bodyLight);
    canvas.drawCircle(
      headCenter, s * 0.25,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = _bodyDark.withValues(alpha: 0.2),
    );

    // Face features
    // Eyes
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - s * 0.08, cy - s * 0.45), width: s * 0.06, height: s * 0.04),
      paint..color = _eyeColor.withValues(alpha: 0.4),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + s * 0.08, cy - s * 0.45), width: s * 0.06, height: s * 0.04),
      paint..color = _eyeColor.withValues(alpha: 0.4),
    );
    // Nose
    canvas.drawCircle(Offset(cx, cy - s * 0.39), s * 0.02, paint..color = _bodyDark.withValues(alpha: 0.15));
    // Mouth
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy - s * 0.35), width: s * 0.1, height: s * 0.05),
      0.2, 2.7, false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = _bodyDark.withValues(alpha: 0.2),
    );

    // Arms
    final limbPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = _bodyMid;
    // Right arm
    canvas.drawLine(
      Offset(cx + s * 0.25, cy - s * 0.08),
      Offset(cx + s * 0.4, cy + s * 0.1),
      limbPaint,
    );
    // Tiny hand
    canvas.drawCircle(Offset(cx + s * 0.4, cy + s * 0.1), s * 0.04, paint..color = _bodyMid);
    // Left arm
    canvas.drawLine(
      Offset(cx - s * 0.25, cy - s * 0.08),
      Offset(cx - s * 0.4, cy + s * 0.1),
      limbPaint,
    );
    canvas.drawCircle(Offset(cx - s * 0.4, cy + s * 0.1), s * 0.04, paint..color = _bodyMid);

    // Legs (curled)
    canvas.drawLine(
      Offset(cx + s * 0.1, cy + s * 0.38),
      Offset(cx + s * 0.2, cy + s * 0.55),
      limbPaint,
    );
    canvas.drawLine(
      Offset(cx - s * 0.1, cy + s * 0.38),
      Offset(cx - s * 0.15, cy + s * 0.55),
      limbPaint,
    );
    // Feet
    canvas.drawCircle(Offset(cx + s * 0.2, cy + s * 0.55), s * 0.035, paint..color = _bodyMid);
    canvas.drawCircle(Offset(cx - s * 0.15, cy + s * 0.55), s * 0.035, paint..color = _bodyMid);
  }

  // ── Stage 4: Mid fetus T2 (weeks 18-22) ──
  void _drawMidFetus(Canvas canvas, double cx, double cy, double r) {
    _drawCurledFetus(canvas, cx, cy, r, limbDetail: false, hairLine: false);
  }

  // ── Stage 5: Late T2 fetus (weeks 24-28) ──
  void _drawLateFetusT2(Canvas canvas, double cx, double cy, double r) {
    _drawCurledFetus(canvas, cx, cy, r, limbDetail: true, hairLine: false);
  }

  // ── Stage 6: T3 early (weeks 30-34) ──
  void _drawFetusT3Early(Canvas canvas, double cx, double cy, double r) {
    _drawCurledFetus(canvas, cx, cy, r, limbDetail: true, hairLine: true);
  }

  // ── Stage 7: Full term (weeks 36-40) ──
  void _drawFullTermFetus(Canvas canvas, double cx, double cy, double r) {
    _drawCurledFetus(canvas, cx, cy, r, limbDetail: true, hairLine: true, fullTerm: true);
  }

  /// Shared curled fetal position for stages 4-7 with progressive detail.
  void _drawCurledFetus(
    Canvas canvas,
    double cx,
    double cy,
    double r, {
    required bool limbDetail,
    required bool hairLine,
    bool fullTerm = false,
  }) {
    final s = r * (fullTerm ? 0.78 : 0.7);
    final paint = Paint()..style = PaintingStyle.fill;

    // Fetal position: head down-left, body curled, knees up
    // Body (torso)
    final bodyPath = Path();
    bodyPath.moveTo(cx - s * 0.1, cy - s * 0.15);
    bodyPath.cubicTo(
      cx + s * 0.25, cy - s * 0.2,
      cx + s * 0.35, cy + s * 0.1,
      cx + s * 0.2, cy + s * 0.35,
    );
    bodyPath.cubicTo(
      cx + s * 0.1, cy + s * 0.45,
      cx - s * 0.1, cy + s * 0.45,
      cx - s * 0.2, cy + s * 0.3,
    );
    bodyPath.cubicTo(
      cx - s * 0.35, cy + s * 0.1,
      cx - s * 0.3, cy - s * 0.1,
      cx - s * 0.1, cy - s * 0.15,
    );
    bodyPath.close();

    // Shadow
    canvas.drawPath(
      bodyPath.shift(const Offset(2, 3)),
      paint..color = _bodyDark.withValues(alpha: 0.06),
    );
    canvas.drawPath(bodyPath, paint..color = _bodyLight);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = _bodyDark.withValues(alpha: 0.18),
    );

    // Head (larger for earlier stages, proportionally smaller for full term)
    final headScale = fullTerm ? 0.24 : 0.28;
    final headCenter = Offset(cx - s * 0.15, cy - s * 0.38);
    canvas.drawCircle(
      headCenter, s * headScale,
      paint..color = _bodyLight,
    );
    canvas.drawCircle(
      headCenter, s * headScale,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = _bodyDark.withValues(alpha: 0.18),
    );

    // Hair (stages 6-7)
    if (hairLine) {
      final hairPath = Path();
      final hx = headCenter.dx;
      final hy = headCenter.dy;
      final hr = s * headScale;
      hairPath.moveTo(hx - hr * 0.7, hy - hr * 0.4);
      hairPath.cubicTo(
        hx - hr * 0.3, hy - hr * 1.1,
        hx + hr * 0.3, hy - hr * 1.1,
        hx + hr * 0.7, hy - hr * 0.4,
      );
      canvas.drawPath(
        hairPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = fullTerm ? 2.5 : 1.8
          ..strokeCap = StrokeCap.round
          ..color = _bodyDark.withValues(alpha: fullTerm ? 0.3 : 0.2),
      );
    }

    // Face
    final faceX = headCenter.dx;
    final faceY = headCenter.dy;
    // Closed eyes (peaceful)
    final eyeStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = _eyeColor.withValues(alpha: 0.4);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(faceX - s * 0.07, faceY - s * 0.02), width: s * 0.07, height: s * 0.04),
      0, pi, false, eyeStroke,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(faceX + s * 0.05, faceY - s * 0.02), width: s * 0.07, height: s * 0.04),
      0, pi, false, eyeStroke,
    );
    // Nose
    canvas.drawCircle(Offset(faceX - s * 0.01, faceY + s * 0.04), s * 0.015, paint..color = _bodyDark.withValues(alpha: 0.12));
    // Mouth (slight smile)
    canvas.drawArc(
      Rect.fromCenter(center: Offset(faceX, faceY + s * 0.08), width: s * 0.08, height: s * 0.04),
      0.1, 2.9, false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = _bodyDark.withValues(alpha: 0.18),
    );

    // Arms
    final limbWidth = limbDetail ? 3.0 : 2.5;
    final limbPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = limbWidth
      ..strokeCap = StrokeCap.round
      ..color = _bodyMid;

    // Right arm (curled in front)
    final armPath = Path();
    armPath.moveTo(cx + s * 0.2, cy - s * 0.05);
    armPath.cubicTo(
      cx + s * 0.35, cy + s * 0.05,
      cx + s * 0.3, cy + s * 0.2,
      cx + s * 0.1, cy + s * 0.15,
    );
    canvas.drawPath(armPath, limbPaint);

    // Left arm
    final armPath2 = Path();
    armPath2.moveTo(cx - s * 0.25, cy - s * 0.05);
    armPath2.cubicTo(
      cx - s * 0.35, cy + s * 0.05,
      cx - s * 0.3, cy + s * 0.15,
      cx - s * 0.15, cy + s * 0.1,
    );
    canvas.drawPath(armPath2, limbPaint);

    // Hands
    if (limbDetail) {
      canvas.drawCircle(Offset(cx + s * 0.1, cy + s * 0.15), s * 0.035, paint..color = _bodyMid);
      canvas.drawCircle(Offset(cx - s * 0.15, cy + s * 0.1), s * 0.035, paint..color = _bodyMid);
    }

    // Legs (curled up)
    final legPath = Path();
    legPath.moveTo(cx + s * 0.15, cy + s * 0.3);
    legPath.cubicTo(
      cx + s * 0.3, cy + s * 0.35,
      cx + s * 0.25, cy + s * 0.5,
      cx + s * 0.05, cy + s * 0.45,
    );
    canvas.drawPath(legPath, limbPaint);

    final legPath2 = Path();
    legPath2.moveTo(cx - s * 0.1, cy + s * 0.3);
    legPath2.cubicTo(
      cx - s * 0.2, cy + s * 0.38,
      cx - s * 0.15, cy + s * 0.5,
      cx, cy + s * 0.5,
    );
    canvas.drawPath(legPath2, limbPaint);

    // Feet
    if (limbDetail) {
      canvas.drawCircle(Offset(cx + s * 0.05, cy + s * 0.45), s * 0.03, paint..color = _bodyMid);
      canvas.drawCircle(Offset(cx, cy + s * 0.5), s * 0.03, paint..color = _bodyMid);
    }

    // Umbilical cord hint
    final cordPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = _accent.withValues(alpha: 0.35);
    final cordPath = Path();
    cordPath.moveTo(cx + s * 0.05, cy + s * 0.2);
    cordPath.cubicTo(
      cx + s * 0.15, cy + s * 0.5,
      cx - s * 0.1, cy + s * 0.65,
      cx + s * 0.2, cy + s * 0.7,
    );
    canvas.drawPath(cordPath, cordPaint);

    // Cheek blush for full term
    if (fullTerm) {
      canvas.drawCircle(
        Offset(faceX - s * 0.1, faceY + s * 0.05),
        s * 0.04,
        paint..color = _heartColor.withValues(alpha: 0.15),
      );
      canvas.drawCircle(
        Offset(faceX + s * 0.08, faceY + s * 0.05),
        s * 0.04,
        paint..color = _heartColor.withValues(alpha: 0.15),
      );
    }
  }

  @override
  bool shouldRepaint(_FetalPainter old) =>
      old.stage != stage || old.weeks != weeks;
}
