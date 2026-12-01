import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../data/food_ai_service.dart';
import '../../domain/models.dart';
import '../../shared/ui.dart';
import '../../shared/widgets.dart';
import 'food_camera_widgets.dart';
import 'food_detection_screen.dart';
import 'food_manual_search_screen.dart';
import 'food_models.dart';
import 'food_portion_screen.dart';
import 'food_widgets.dart';

class FoodCameraScreen extends StatefulWidget {
  const FoodCameraScreen({
    super.key,
    required this.subjectId,
    required this.subjectLabel,
    required this.initialMeal,
  });

  final String subjectId;
  final String subjectLabel;
  final MealType initialMeal;

  @override
  State<FoodCameraScreen> createState() => _FoodCameraScreenState();
}

class _FoodCameraScreenState extends State<FoodCameraScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late MealType _meal;
  late final AnimationController _scanController;
  final ImagePicker _picker = ImagePicker();

  CameraController? _cameraController;
  List<CameraDescription> _cameras = const [];
  int _selectedCameraIndex = 0;
  bool _cameraInitializing = true;
  String? _cameraError;

  bool _flashOn = false;
  bool _capturing = false;
  bool _analyzing = false;
  String _status = 'Arahkan kamera ke piring makanan';
  String? _previewPath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _meal = widget.initialMeal;
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scanController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      controller.dispose();
      _cameraController = null;
    } else if (state == AppLifecycleState.resumed) {
      _startCameraAt(_selectedCameraIndex);
    }
  }

  Future<void> _initCamera() async {
    if (kIsWeb) {
      if (!mounted) return;
      setState(() {
        _cameraInitializing = false;
        _cameraError =
            'Pratinjau kamera langsung belum didukung di web. Gunakan tombol kamera atau unggah dari galeri.';
      });
      return;
    }

    if (mounted) {
      setState(() {
        _cameraInitializing = true;
        _cameraError = null;
      });
    }

    try {
      final cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() {
          _cameraInitializing = false;
          _cameraError =
              'Kamera tidak ditemukan pada perangkat ini. Kamu tetap bisa unggah foto dari galeri.';
        });
        return;
      }
      _cameras = cameras;
      final backIdx = cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      _selectedCameraIndex = backIdx >= 0 ? backIdx : 0;
      await _startCameraAt(_selectedCameraIndex);
    } catch (e) {
      debugPrint('Init camera error: $e');
      if (!mounted) return;
      setState(() {
        _cameraInitializing = false;
        _cameraError =
            'Izin kamera diperlukan untuk memindai makanan. Kamu juga bisa unggah foto dari galeri.';
      });
    }
  }

  Future<void> _startCameraAt(int index) async {
    if (_cameras.isEmpty) return;
    final previous = _cameraController;
    _cameraController = null;
    await previous?.dispose();

    final controller = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraInitializing = false;
        _cameraError = null;
        _flashOn = false;
      });
    } catch (e) {
      debugPrint('Start camera error: $e');
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _cameraInitializing = false;
        _cameraError =
            'Gagal membuka kamera. Periksa izin kamera atau unggah foto makanan dari galeri.';
      });
    }
  }

  Future<void> _toggleFlash() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    final next = !_flashOn;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _flashOn = next);
    } catch (_) {
      if (mounted) {
        showNuriSnack(context, 'Lampu kilat tidak didukung kamera ini.');
      }
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2 || _capturing) {
      showNuriSnack(context, 'Hanya satu kamera yang tersedia.');
      return;
    }
    setState(() => _cameraInitializing = true);
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _startCameraAt(_selectedCameraIndex);
  }

  Future<void> _captureFromCamera() async {
    if (_capturing) return;
    final controller = _cameraController;

    // Fallback to native camera picker if live controller is unavailable
    if (controller == null || !controller.value.isInitialized) {
      await _pickFromPicker(ImageSource.camera);
      return;
    }

    setState(() {
      _capturing = true;
      _analyzing = false;
      _status = 'Mengambil foto…';
    });

    XFile photo;
    try {
      photo = await controller.takePicture();
    } catch (e) {
      debugPrint('takePicture error: $e');
      if (!mounted) return;
      setState(() {
        _capturing = false;
        _status = 'Arahkan kamera ke piring makanan';
      });
      showNuriSnack(
        context,
        'Gagal mengambil foto. Coba lagi atau pilih dari galeri.',
        error: true,
      );
      return;
    }

    await _analyzePhotoPath(photo.path);
  }

  Future<void> _pickFromPicker(ImageSource source) async {
    if (_capturing) return;
    setState(() {
      _capturing = true;
      _analyzing = false;
      _status = source == ImageSource.gallery
          ? 'Membuka galeri…'
          : 'Membuka kamera…';
    });

    XFile? photo;
    try {
      photo = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
    } catch (e) {
      debugPrint('ImagePicker error: $e');
      if (!mounted) return;
      setState(() {
        _capturing = false;
        _status = 'Arahkan kamera ke piring makanan';
      });
      showNuriSnack(
        context,
        source == ImageSource.gallery
            ? 'Galeri tidak dapat dibuka. Periksa izin penyimpanan.'
            : 'Kamera tidak dapat dibuka. Periksa izin aplikasi.',
        error: true,
      );
      return;
    }

    if (!mounted) return;
    if (photo == null) {
      setState(() {
        _capturing = false;
        _status = 'Arahkan kamera ke piring makanan';
      });
      return;
    }

    await _analyzePhotoPath(photo.path);
  }

  Future<void> _analyzePhotoPath(String capturedPath) async {
    if (!mounted) return;
    setState(() {
      _analyzing = true;
      _previewPath = capturedPath;
      _status = 'AI sedang menganalisis gizi…';
    });

    List<DetectedFood> items;
    try {
      items = await FoodAiService.analyzeImage(File(capturedPath));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _capturing = false;
        _analyzing = false;
        _previewPath = null;
        _status = 'Analisis gagal, coba lagi';
      });
      showNuriSnack(
        context,
        e is FoodAiException
            ? e.message
            : 'Gagal menganalisis foto. Coba ambil foto lagi.',
        error: true,
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _capturing = false;
      _analyzing = false;
      _status = 'Arahkan kamera ke piring makanan';
    });

    if (items.isEmpty) {
      setState(() => _previewPath = null);
      showNuriSnack(
        context,
        'Tidak ada makanan terdeteksi. Coba foto lebih dekat dan jelas.',
        error: true,
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetectionResultScreen(
          subjectId: widget.subjectId,
          subjectLabel: widget.subjectLabel,
          meal: _meal,
          initialItems: items,
          capturedImagePath: capturedPath,
        ),
      ),
    );

    if (mounted) {
      setState(() => _previewPath = null);
    }
  }

  void _openManual() {
    Navigator.of(context)
        .push<List<FoodLogItem>>(
          MaterialPageRoute(builder: (_) => const ManualFoodSearchScreen()),
        )
        .then((items) {
          if (!mounted || items == null || items.isEmpty) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PortionScreen(
                subjectId: widget.subjectId,
                subjectLabel: widget.subjectLabel,
                meal: _meal,
                initialItems: items,
              ),
            ),
          );
        });
  }

  Widget _buildCameraBackground() {
    // 1. If a photo was just captured / picked from gallery, show it while analyzing
    if (_previewPath != null) {
      return Image.file(
        File(_previewPath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(color: const Color(0xFF0B140E)),
      );
    }

    // 2. Live camera preview
    final controller = _cameraController;
    if (controller != null && controller.value.isInitialized) {
      final previewSize = controller.value.previewSize;
      if (previewSize != null) {
        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: previewSize.height,
                height: previewSize.width,
                child: CameraPreview(controller),
              ),
            ),
          ),
        );
      }
      return CameraPreview(controller);
    }

    // 3. Clean dark surface while initializing or if permission denied (no prototype photo!)
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0E1D13), Color(0xFF070F0A)],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: _cameraInitializing
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.secondaryFixed,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Menyiapkan kamera…',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.videocam_off_rounded,
                        color: Colors.white70,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _cameraError ?? 'Kamera belum tersedia.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _initCamera,
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.14),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 17),
                          label: const Text('Coba Kamera'),
                        ),
                        FilledButton.icon(
                          onPressed: () => _pickFromPicker(ImageSource.gallery),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(
                            Icons.photo_library_rounded,
                            size: 17,
                          ),
                          label: const Text('Upload Galeri'),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasLiveCamera =
        _cameraController != null && _cameraController!.value.isInitialized;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _buildCameraBackground(),
            // Subtle top & bottom scrim so controls stay readable over live camera
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.56),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0, 0.24, 0.65, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: Row(
                      children: [
                        CameraIconButton(
                          icon: Icons.close_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Scan makanan',
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        CameraIconButton(
                          icon: _flashOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          onTap: _toggleFlash,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Pill(
                          label: 'Untuk ${widget.subjectLabel}',
                          icon: Icons.person_outline_rounded,
                          background: Colors.white.withValues(alpha: 0.16),
                          foreground: Colors.white,
                          fontSize: 11.5,
                        ),
                        const SizedBox(width: 8),
                        const Pill(
                          label: 'Kamera AI NURI',
                          icon: Icons.auto_awesome_rounded,
                          background: AppColors.secondaryContainer,
                          foreground: AppColors.onSecondaryContainer,
                          fontSize: 11.5,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 0.95,
                          child: LayoutBuilder(
                            builder: (context, constraints) => Stack(
                              children: [
                                if (hasLiveCamera || _previewPath != null) ...[
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(28),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.28,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: ViewfinderPainter(
                                        color: Colors.white.withValues(
                                          alpha: 0.92,
                                        ),
                                      ),
                                    ),
                                  ),
                                  AnimatedBuilder(
                                    animation: _scanController,
                                    builder: (context, child) => Positioned(
                                      left: 18,
                                      right: 18,
                                      top:
                                          22 +
                                          (constraints.maxHeight - 44) *
                                              _scanController.value,
                                      child: Container(
                                        height: 2,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              AppColors.secondaryFixed
                                                  .withValues(alpha: 0.9),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 14,
                                    left: 16,
                                    right: 16,
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(
                                            alpha: 0.55,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.pill,
                                          ),
                                        ),
                                        child: Text(
                                          _status,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                if (_capturing)
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.52,
                                        ),
                                        borderRadius: BorderRadius.circular(28),
                                      ),
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const SizedBox(
                                              width: 30,
                                              height: 30,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.6,
                                                color: AppColors.secondaryFixed,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 20,
                                                  ),
                                              child: Text(
                                                _analyzing
                                                    ? 'AI menganalisis gizi makanan…'
                                                    : 'Memproses foto…',
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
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
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.56),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FoodMealSelector(
                          value: _meal,
                          onChanged: (value) => setState(() => _meal = value),
                          dark: true,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            // Tombol Upload dari Galeri (jelas dengan ikon & label)
                            _CameraActionTile(
                              icon: Icons.photo_library_rounded,
                              label: 'Galeri',
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _pickFromPicker(ImageSource.gallery);
                              },
                            ),
                            const Spacer(),
                            // Tombol Shutter Kamera
                            NuriTapScale(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                _captureFromCamera();
                              },
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                ),
                                padding: const EdgeInsets.all(5),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _capturing
                                        ? AppColors.muted
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: _capturing
                                      ? const Padding(
                                          padding: EdgeInsets.all(18),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Tombol Balik Kamera
                            _CameraActionTile(
                              icon: Icons.flip_camera_ios_rounded,
                              label: 'Putar',
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _flipCamera();
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _openManual,
                          icon: const Icon(
                            Icons.search_rounded,
                            size: 17,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Cari makanan manual',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        const Text(
                          'Arahkan kamera atau unggah foto dari galeri untuk dianalisis AI gizi NURI.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 11.5,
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

class _CameraActionTile extends StatelessWidget {
  const _CameraActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
