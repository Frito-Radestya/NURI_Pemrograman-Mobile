import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../shared/ui.dart';
import '../../shared/widgets.dart';

class KaderQuickMenu extends StatelessWidget {
  const KaderQuickMenu({
    super.key,
    required this.onRoster,
    required this.onAddTarget,
    required this.onScan,
    required this.onFollowUp,
    required this.onNakes,
  });

  final VoidCallback onRoster;
  final VoidCallback onAddTarget;
  final VoidCallback onScan;
  final VoidCallback onFollowUp;
  final VoidCallback onNakes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Menu cepat',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _KaderActionCard(
                icon: Icons.groups_rounded,
                label: 'Daftar sasaran',
                caption: 'Lihat roster',
                primary: true,
                onTap: onRoster,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KaderActionCard(
                icon: Icons.qr_code_scanner_rounded,
                label: 'Scan QR KMS',
                caption: 'Sambung ibu',
                primary: false,
                onTap: onScan,
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 2,
          children: [
            _KaderQuickLink(
              icon: Icons.person_add_rounded,
              label: 'Tambah',
              onTap: onAddTarget,
            ),
            _KaderQuickLink(
              icon: Icons.assignment_rounded,
              label: 'Tindak lanjut',
              onTap: onFollowUp,
            ),
            _KaderQuickLink(
              icon: Icons.badge_rounded,
              label: 'Jadwal tim',
              onTap: onNakes,
            ),
          ],
        ),
      ],
    );
  }
}

class _KaderActionCard extends StatelessWidget {
  const _KaderActionCard({
    required this.icon,
    required this.label,
    required this.caption,
    required this.primary,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NuriTapScale(
      haptic: true,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: primary ? AppColors.primarySoft : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          boxShadow: primary ? AppShadows.soft : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 21,
              color: primary ? AppColors.primaryDark : AppColors.primary,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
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

class _KaderQuickLink extends StatelessWidget {
  const _KaderQuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: AppColors.primaryDark,
      ),
      icon: Icon(icon, size: 17),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class KaderSyncButton extends StatelessWidget {
  const KaderSyncButton({
    super.key,
    required this.pending,
    required this.onTap,
  });

  final int pending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              pending == 0
                  ? Icons.cloud_done_rounded
                  : Icons.cloud_upload_outlined,
              size: 15,
              color: Colors.white,
            ),
            const SizedBox(width: 5),
            Text(
              pending == 0 ? 'Tersinkron' : '$pending Tertunda',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KaderSessionCard extends StatelessWidget {
  const KaderSessionCard({
    super.key,
    required this.session,
    required this.posyanduName,
    required this.present,
    required this.target,
    required this.followUpCount,
    this.onMeasure,
    required this.onComplete,
  });

  final PosyanduSession? session;
  final String posyanduName;
  final int present;
  final int target;
  final int followUpCount;
  final VoidCallback? onMeasure;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final progress = target == 0 ? 0.0 : (present / target).clamp(0.0, 1.0);
    final done = session?.isDone ?? false;
    final hasSession = session != null;
    final percentInt = (progress * 100).round();
    final notPresent = (target - present).clamp(0, target);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SESI PENIMBANGAN RUTIN',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      session?.posyanduName ??
                          (posyanduName.isEmpty
                              ? 'Posyandu Anda'
                              : posyanduName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: !hasSession
                      ? AppColors.surfaceContainerLow
                      : (done
                            ? AppColors.amberSoft
                            : AppColors.secondaryContainer),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: !hasSession
                            ? AppColors.muted
                            : (done ? AppColors.amber : AppColors.primary),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      !hasSession
                          ? 'Belum ada sesi'
                          : (done ? 'SESI SELESAI' : 'SESI BERLANGSUNG'),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: !hasSession
                            ? AppColors.muted
                            : (done
                                  ? AppColors.amber
                                  : AppColors.onSecondaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cakupan Kehadiran (D/S)',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              text: '$present',
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                              children: [
                                TextSpan(
                                  text: ' / $target balita',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    fontWeight: FontWeight.normal,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$percentInt%',
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.secondary,
                          ),
                        ),
                        const Text(
                          'Target 85%',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 8,
                    color: AppColors.surfaceContainerHigh,
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.secondaryFixedDim,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            followUpCount > 0
                                ? Icons.warning_rounded
                                : Icons.check_circle_rounded,
                            size: 15,
                            color: followUpCount > 0
                                ? AppColors.red
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              followUpCount > 0
                                  ? '$followUpCount butuh tindak lanjut'
                                  : 'Semua terpantau',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: followUpCount > 0
                                    ? AppColors.red
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '$notPresent belum hadir',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onComplete != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: TextButton.icon(
                onPressed: onComplete,
                icon: const Icon(Icons.lock_reset_rounded, size: 17),
                label: const Text(
                  'Kunci & Selesaikan Rekap Sesi',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
