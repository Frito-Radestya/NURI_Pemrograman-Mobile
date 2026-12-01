import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';

class NuriSplashScreen extends StatefulWidget {
  const NuriSplashScreen({
    super.key,
    required this.onFinished,
    this.isReady = true,
    this.duration = const Duration(milliseconds: 2200),
  });

  final VoidCallback onFinished;
  final bool isReady;
  final Duration duration;

  @override
  State<NuriSplashScreen> createState() => _NuriSplashScreenState();
}

class _NuriSplashScreenState extends State<NuriSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final AnimationController _ambientCtrl;

  // Stage 1: Medallion & Emblem
  late final Animation<double> _medallionScale;
  late final Animation<double> _medallionOpacity;
  late final Animation<double> _rippleAnim;
  late final Animation<double> _sheenAnim;

  // Stage 2: Crisp Staggered Typography
  late final List<Animation<double>> _letterAnims;
  late final Animation<double> _subtitleAnim;
  late final Animation<double> _badgeAnim;

  // Stage 3: Loading Indicator
  late final Animation<double> _loaderFade;
  late final Animation<double> _loaderProgress;

  late final ImageProvider _logoProvider;

  bool _precached = false;
  bool _animFinished = false;
  bool _completed = false;

  static const _letters = ['N', 'U', 'R', 'I'];

  @override
  void initState() {
    super.initState();

    // Single lightweight downscaled emblem (< 0.25 MB GPU texture)
    _logoProvider = const ResizeImage(
      AssetImage('assets/images/nuri_logo_mark.png'),
      width: 280,
      height: 280,
    );

    _ctrl = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // Stage 1 (0.00 -> 0.36): Medallion pops in + organic aura ripples
    _medallionScale = Tween<double>(begin: 0.62, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.00, 0.30, curve: Curves.easeOutBack),
      ),
    );
    _medallionOpacity = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.00, 0.16, curve: Curves.easeOut),
    );
    _rippleAnim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.06, 0.46, curve: Curves.easeOutCubic),
    );
    _sheenAnim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.20, 0.44, curve: Curves.easeInOut),
    );

    // Stage 2 (0.30 -> 0.66): Staggered N-U-R-I + subtitle + pill badge
    _letterAnims = List.generate(4, (i) {
      final start = 0.28 + i * 0.045;
      return CurvedAnimation(
        parent: _ctrl,
        curve: Interval(
          start,
          (start + 0.16).clamp(0.0, 1.0),
          curve: Curves.easeOutBack,
        ),
      );
    });
    _subtitleAnim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.48, 0.62, curve: Curves.easeOutCubic),
    );
    _badgeAnim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.54, 0.68, curve: Curves.easeOutCubic),
    );

    // Stage 3 (0.64 -> 1.00): Sleek loading bar & dots
    _loaderFade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.64, 0.74, curve: Curves.easeOut),
    );
    _loaderProgress = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.66, 0.96, curve: Curves.easeInOutCubic),
    );

    // Start immediately on frame 1 so there is zero pause!
    _ctrl.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _animFinished = true);
      if (widget.isReady) {
        _finish();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      precacheImage(_logoProvider, context);
    }
  }

  @override
  void didUpdateWidget(covariant NuriSplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isReady && _animFinished && !_completed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _finish();
      });
    }
  }

  void _finish() {
    if (_completed || !mounted) return;
    _completed = true;
    widget.onFinished();
  }

  void _handleTapSkip() {
    if (_completed) return;
    if (widget.isReady) {
      _ctrl.stop();
      _finish();
    } else if (!_animFinished) {
      _ctrl.value = 1.0;
      setState(() => _animFinished = true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waitingForInit = _animFinished && !widget.isReady;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF083F11),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF0D631B),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleTapSkip,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0D631B),
                  Color(0xFF0B5617),
                  Color(0xFF083F11),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Soft ambient organic glow circles
                Positioned(
                  top: -90,
                  right: -70,
                  child: IgnorePointer(
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.secondaryFixed.withValues(alpha: 0.22),
                            AppColors.secondaryFixed.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -110,
                  left: -80,
                  child: IgnorePointer(
                    child: Container(
                      width: 320,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primaryFixed.withValues(alpha: 0.16),
                            AppColors.primaryFixed.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Main centered animated brand composition
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // STAGE 1: Luminous Logo Medallion + Ripple Aura
                        RepaintBoundary(
                          child: SizedBox(
                            width: 184,
                            height: 184,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Expanding ripple ring 1
                                AnimatedBuilder(
                                  animation: _rippleAnim,
                                  builder: (context, _) {
                                    final v = _rippleAnim.value;
                                    final opacity = ((1.0 - v) * 0.42)
                                        .clamp(0.0, 1.0);
                                    return Transform.scale(
                                      scale: 0.72 + v * 0.85,
                                      child: Container(
                                        width: 136,
                                        height: 136,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.secondaryFixed
                                                .withValues(alpha: opacity),
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                // Soft permanent breathing halo
                                AnimatedBuilder(
                                  animation: _ambientCtrl,
                                  builder: (context, _) {
                                    final pulse = 0.5 -
                                        0.5 *
                                            math.cos(
                                              _ambientCtrl.value * 2 * math.pi,
                                            );
                                    return Transform.scale(
                                      scale: 1.0 + pulse * 0.08,
                                      child: Container(
                                        width: 144,
                                        height: 144,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white.withValues(
                                            alpha: 0.07 + pulse * 0.05,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                // Medallion card + emblem + subtle diagonal sheen
                                FadeTransition(
                                  opacity: _medallionOpacity,
                                  child: ScaleTransition(
                                    scale: _medallionScale,
                                    child: Container(
                                      width: 124,
                                      height: 124,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFF6FBF4),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.26),
                                            blurRadius: 28,
                                            offset: const Offset(0, 12),
                                          ),
                                          BoxShadow(
                                            color: AppColors.secondaryFixed
                                                .withValues(alpha: 0.25),
                                            blurRadius: 22,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: ClipOval(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(14),
                                              child: Image(
                                                image: _logoProvider,
                                                fit: BoxFit.contain,
                                                gaplessPlayback: true,
                                                filterQuality:
                                                    FilterQuality.medium,
                                              ),
                                            ),
                                            // Subtle light sheen sweep
                                            AnimatedBuilder(
                                              animation: _sheenAnim,
                                              builder: (context, _) {
                                                final s = _sheenAnim.value;
                                                if (s <= 0.01 || s >= 0.99) {
                                                  return const SizedBox
                                                      .shrink();
                                                }
                                                return Transform.translate(
                                                  offset: Offset(
                                                    (s * 2.2 - 1.1) * 124,
                                                    0,
                                                  ),
                                                  child: Transform.rotate(
                                                    angle: 0.45,
                                                    child: Container(
                                                      width: 34,
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            LinearGradient(
                                                          colors: [
                                                            Colors.white
                                                                .withValues(
                                                              alpha: 0.0,
                                                            ),
                                                            Colors.white
                                                                .withValues(
                                                              alpha: 0.55,
                                                            ),
                                                            Colors.white
                                                                .withValues(
                                                              alpha: 0.0,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // STAGE 2: Crisp Native Staggered Wordmark "NURI"
                        RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _ctrl,
                            builder: (context, _) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  for (int i = 0; i < _letters.length; i++)
                                    Transform.translate(
                                      offset: Offset(
                                        0,
                                        (1 - _letterAnims[i].value) * 18,
                                      ),
                                      child: Opacity(
                                        opacity: _letterAnims[i]
                                            .value
                                            .clamp(0.0, 1.0),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 2.5,
                                          ),
                                          child: Text(
                                            _letters[i],
                                            style: const TextStyle(
                                              fontFamily: 'Nunito',
                                              fontSize: 42,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 3.5,
                                              height: 1.05,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  // Vibrant leaf-lime accent dot
                                  Transform.scale(
                                    scale: _letterAnims[3]
                                        .value
                                        .clamp(0.0, 1.15),
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.only(left: 2),
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.secondaryFixed,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Subtitle
                        AnimatedBuilder(
                          animation: _subtitleAnim,
                          builder: (context, child) {
                            final v = _subtitleAnim.value.clamp(0.0, 1.0);
                            return Transform.translate(
                              offset: Offset(0, (1 - v) * 10),
                              child: Opacity(opacity: v, child: child),
                            );
                          },
                          child: Text(
                            'Nutrisi & Risiko Stunting Indonesia',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Motto Pill Badge
                        AnimatedBuilder(
                          animation: _badgeAnim,
                          builder: (context, child) {
                            final v = _badgeAnim.value.clamp(0.0, 1.0);
                            return Transform.translate(
                              offset: Offset(0, (1 - v) * 8),
                              child: Opacity(opacity: v, child: child),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.secondaryFixed
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: const Text(
                              'Pendamping Tumbuh Kembang Ibu & Balita',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 36),

                        // STAGE 3: Sleek Loading Bar & Pulsing Dots
                        RepaintBoundary(
                          child: FadeTransition(
                            opacity: _loaderFade,
                            child: _EmeraldLoadingIndicator(
                              progressAnim: _loaderProgress,
                              pulseAnim: _ambientCtrl,
                              indeterminate: waitingForInit,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom hint inside SafeArea
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 22),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            waitingForInit
                                ? 'Menyiapkan data NURI...'
                                : 'Sentuh layar untuk lewati',
                            key: ValueKey(waitingForInit),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11.5,
                              fontWeight: waitingForInit
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: Colors.white.withValues(
                                alpha: waitingForInit ? 0.82 : 0.55,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmeraldLoadingIndicator extends StatelessWidget {
  const _EmeraldLoadingIndicator({
    required this.progressAnim,
    required this.pulseAnim,
    required this.indeterminate,
  });

  final Animation<double> progressAnim;
  final Animation<double> pulseAnim;
  final bool indeterminate;

  @override
  Widget build(BuildContext context) {
    const trackWidth = 164.0;
    const trackHeight = 5.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            width: trackWidth,
            height: trackHeight,
            child: AnimatedBuilder(
              animation: Listenable.merge([progressAnim, pulseAnim]),
              builder: (context, _) {
                final t = pulseAnim.value;
                return Stack(
                  children: [
                    Container(color: Colors.white.withValues(alpha: 0.16)),
                    if (indeterminate)
                      Positioned(
                        left: (t * 1.45 - 0.35) * trackWidth,
                        top: 0,
                        bottom: 0,
                        width: trackWidth * 0.42,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.secondaryFixedDim,
                                AppColors.secondaryFixed,
                                Colors.white,
                              ],
                            ),
                          ),
                        ),
                      )
                    else ...[
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progressAnim.value.clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primaryFixed,
                                AppColors.secondaryFixed,
                                Colors.white,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: (t * 1.6 - 0.3) * trackWidth,
                        top: 0,
                        bottom: 0,
                        width: 36,
                        child: IgnorePointer(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.0),
                                  Colors.white.withValues(alpha: 0.55),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        AnimatedBuilder(
          animation: pulseAnim,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                final phase = (pulseAnim.value - index * 0.18) % 1.0;
                final wave = 0.5 - 0.5 * math.cos(phase * 2 * math.pi);
                final scale = 0.72 + 0.45 * wave;
                final opacity = 0.35 + 0.65 * wave;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.secondaryFixed
                            .withValues(alpha: opacity),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}
