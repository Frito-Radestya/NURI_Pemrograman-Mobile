import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';

class MotherQuickActions extends StatelessWidget {
  const MotherQuickActions({
    super.key,
    required this.onDiary,
    required this.onCamera,
    required this.onAnc,
    required this.onConsultation,
    this.hasAssignedNakes = true,
  });

  final VoidCallback onDiary;
  final VoidCallback onCamera;
  final VoidCallback onAnc;
  final VoidCallback onConsultation;
  final bool hasAssignedNakes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Aksi Cepat Bunda',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _QuickActionItem(
              icon: Icons.restaurant_menu_rounded,
              label: 'Buku Makan',
              isPrimary: true,
              onTap: onDiary,
            ),
            _QuickActionItem(
              icon: Icons.document_scanner_rounded,
              label: 'Foto Piring',
              isPrimary: true,
              onTap: onCamera,
            ),
            _QuickActionItem(
              icon: Icons.event_available_rounded,
              label: 'Jadwal ANC',
              isPrimary: true,
              onTap: onAnc,
            ),
            _QuickActionItem(
              icon: Icons.support_agent_rounded,
              label: 'Tanya Bidan',
              isPrimary: hasAssignedNakes,
              badge: hasAssignedNakes ? null : 'Menunggu',
              onTap: onConsultation,
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: isPrimary ? AppGradients.button : null,
                  color: isPrimary ? null : AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: isPrimary ? AppShadows.glow : null,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: isPrimary ? Colors.white : AppColors.primary,
                ),
              ),
              if (badge != null)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.amber,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
              color: isPrimary ? AppColors.primary : AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
