import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/ui.dart';

class MotherQuickActions extends StatelessWidget {
  const MotherQuickActions({
    super.key,
    required this.onDiary,
    required this.onCamera,
    required this.onAnc,
    required this.onConsultation,
  });

  final VoidCallback onDiary;
  final VoidCallback onCamera;
  final VoidCallback onAnc;
  final VoidCallback onConsultation;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aksi cepat',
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
              child: _QuickActionCard(
                icon: Icons.add_a_photo_outlined,
                label: 'Catat makan',
                caption: 'Foto piring',
                primary: true,
                onTap: onCamera,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.restaurant_menu_rounded,
                label: 'Buku makan',
                caption: 'Lihat catatan',
                primary: false,
                onTap: onDiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _QuickLink(
                icon: Icons.event_available_rounded,
                label: 'Jadwal ANC',
                onTap: onAnc,
              ),
            ),
            Expanded(
              child: _QuickLink(
                icon: Icons.support_agent_rounded,
                label: 'Tanya bidan',
                onTap: onConsultation,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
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

class _QuickLink extends StatelessWidget {
  const _QuickLink({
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
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
