import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_controller.dart';
import '../../shared/ui.dart';
import '../../shared/widgets.dart';
import '../profile/profile_sheets.dart';

class MotherScanScreen extends ConsumerStatefulWidget {
  const MotherScanScreen({super.key});

  @override
  ConsumerState<MotherScanScreen> createState() => _MotherScanScreenState();
}

class _MotherScanScreenState extends ConsumerState<MotherScanScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _line;
  MobileScannerController? _scannerController;
  bool _scanning = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    _line = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _line.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _handleBarcode(String rawCode) async {
    if (_scanning) return;
    final code = rawCode.trim();
    if (code.isEmpty) return;

    HapticFeedback.mediumImpact();
    setState(() => _scanning = true);

    // 1. Cek apakah ini kode Posyandu kader (misal: POSYANDU-MELATI-II atau POSYANDU-...)
    final upper = code.toUpperCase();
    if (upper.startsWith('POSYANDU') || upper.startsWith('NR-') || upper.length >= 4) {
      final err = ref
          .read(appControllerProvider.notifier)
          .connectPosyanduCode(upper);
      if (err == null) {
        if (!mounted) return;
        setState(() => _scanning = false);
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogCtx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primary,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Tersambung ke Posyandu!',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'QR Posyandu "$upper" berhasil dipindai. Data anak dan jadwal konsultasi bidan kini aktif.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.onSurfaceVariant,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                NuriButton(
                  label: 'Selesai',
                  onPressed: () {
                    Navigator.of(dialogCtx).pop();
                    if (mounted) Navigator.of(context).pop(true);
                  },
                ),
              ],
            ),
          ),
        );
        return;
      }
    }

    // 2. Cek apakah kode klaim sasaran anak dari kader
    final (claimed, claimError) = await ref
        .read(appControllerProvider.notifier)
        .redeemChildClaimCode(code);
    if (!mounted) return;
    setState(() => _scanning = false);

    if (claimed != null) {
      showNuriSnack(
        context,
        'Profil ${claimed.nickname} berhasil terhubung dari Posyandu!',
      );
      Navigator.of(context).pop(true);
      return;
    }

    showNuriSnack(
      context,
      claimError ?? 'QR Code "$code" tidak dikenali sebagai QR Posyandu Kader.',
      error: true,
    );
  }

  Future<void> _manualCode() async {
    final code = await showNuriSheet<String>(
      context: context,
      builder: (_) => const ClaimChildSheet(),
    );
    if (!mounted || code == null || code.trim().isEmpty) return;
    await _handleBarcode(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Kamera scanner
          if (_scannerController != null)
            MobileScanner(
              controller: _scannerController!,
              onDetect: (capture) {
                final barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  final val = barcode.rawValue;
                  if (val != null && val.isNotEmpty) {
                    _handleBarcode(val);
                    break;
                  }
                }
              },
            ),

          // Dark overlay with cut out frame
          SafeArea(
            child: Column(
              children: [
                // Top Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Pindai QR Kader / Posyandu',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          _scannerController?.toggleTorch();
                          setState(() => _torchOn = !_torchOn);
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _torchOn
                                ? AppColors.primary
                                : Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _torchOn
                                ? Icons.flash_on_rounded
                                : Icons.flash_off_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Target box with animated scan line
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.primary,
                        width: 2.5,
                      ),
                    ),
                    child: Stack(
                      children: [
                        AnimatedBuilder(
                          animation: _line,
                          builder: (context, _) => Positioned(
                            top: _line.value * 230,
                            left: 10,
                            right: 10,
                            child: Container(
                              height: 2,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.8,
                                    ),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Arahkan kamera ke QR Posyandu milik Kader atau Admin untuk menyambungkan akun',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Colors.white,
                      height: 1.35,
                    ),
                  ),
                ),

                const Spacer(),

                // Bottom Manual Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _manualCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.onSurface,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(
                        Icons.keyboard_outlined,
                        size: 20,
                        color: AppColors.primaryDark,
                      ),
                      label: const Text(
                        'Ketik Kode Manual',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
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
