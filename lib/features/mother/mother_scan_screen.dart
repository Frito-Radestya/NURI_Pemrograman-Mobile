import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_controller.dart';
import '../../shared/ui.dart';
import '../../shared/widgets.dart';
import '../kader/scan_widgets.dart';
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
        final currentPosyandu = ref.read(appControllerProvider).posyanduName;
        await showNuriSheet<void>(
          context: context,
          builder: (_) => _MotherScanSuccessSheet(
            posyanduCode: upper,
            posyanduName: currentPosyandu,
          ),
        );
        if (mounted) Navigator.of(context).pop(true);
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
    final state = ref.watch(appControllerProvider);
    final connected = state.isPosyanduConnected;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            CurvedHeader(
              borderRadius: 32,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 8,
                20,
                20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(
                            AppRadius.pill,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 6,
                              color: AppColors.secondaryFixed,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Pindai QR',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () async {
                          await _scannerController?.toggleTorch();
                          setState(() => _torchOn = !_torchOn);
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: _torchOn
                                ? AppColors.secondaryFixed
                                : Colors.black.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _torchOn
                                ? Icons.flashlight_on_rounded
                                : Icons.flashlight_off_rounded,
                            size: 16,
                            color: _torchOn
                                ? AppColors.primary
                                : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                            AppRadius.pill,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              connected
                                  ? Icons.link_rounded
                                  : Icons.link_off_rounded,
                              size: 13,
                              color: connected
                                  ? AppColors.secondaryFixed
                                  : Colors.white70,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              connected ? 'Tersambung' : 'Belum Sambung',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pindai QR Posyandu',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Arahkan kamera ke QR Posyandu milik Kader untuk menyambungkan akun',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AspectRatio(
                  aspectRatio: 1.1,
                  child: AppCard(
                    padding: const EdgeInsets.all(8),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: MobileScanner(
                            controller: _scannerController,
                            onDetect: (capture) {
                              for (final barcode in capture.barcodes) {
                                final val = barcode.rawValue;
                                if (val != null && val.isNotEmpty) {
                                  _handleBarcode(val);
                                  break;
                                }
                              }
                            },
                            errorBuilder: (context, error) {
                              return Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF1E293B),
                                      Color(0xFF0F172A),
                                    ],
                                  ),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.qr_code_2_rounded,
                                    size: 110,
                                    color: Colors.white.withValues(alpha: 0.1),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const ScannerCorners(),
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: AnimatedBuilder(
                              animation: _line,
                              builder: (context, child) => Align(
                                alignment: Alignment(
                                  0,
                                  _line.value * 1.7 - 0.85,
                                ),
                                child: Container(
                                  height: 3,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 30,
                                  ),
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        AppColors.secondaryFixed,
                                        Colors.transparent,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.secondaryFixed,
                                        blurRadius: 14,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 14,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.secondaryFixed,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _scanning
                                        ? 'Membaca kode…'
                                        : 'Mendeteksi QR…',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_scanning)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.65,
                                ),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.secondaryFixed,
                                  strokeWidth: 2.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.center_focus_strong_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Arahkan kamera ke QR Code Posyandu di ponsel Kader atau lembar cetak.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    NuriButton(
                      label: 'Masukkan Kode Manual',
                      icon: Icons.keyboard_alt_outlined,
                      onPressed: _scanning ? null : _manualCode,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MotherScanSuccessSheet extends StatelessWidget {
  const _MotherScanSuccessSheet({
    required this.posyanduCode,
    required this.posyanduName,
  });

  final String posyanduCode;
  final String posyanduName;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.mint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Posyandu Terhubung!',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Akun Ibu berhasil disambungkan ke Posyandu.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: const Icon(
                    Icons.local_hospital_rounded,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        posyanduName.isEmpty ? 'Posyandu Terdaftar' : posyanduName,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kode: $posyanduCode',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const InfoBanner(
            title: 'Sinkronisasi Aktif',
            body: 'Data perkembangan anak dan jadwal penimbangan akan disinkronkan otomatis dengan kader Posyandu.',
            icon: Icons.sync_rounded,
          ),
          const SizedBox(height: 16),
          NuriButton(
            label: 'Selesai',
            icon: Icons.check_circle_outline_rounded,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
