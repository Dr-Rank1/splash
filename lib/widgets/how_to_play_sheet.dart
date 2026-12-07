import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'tactile_ui.dart';

/// Clean bright visual guide explaining aiming, bullseye combos, themes & controls.
class HowToPlayDialog extends StatelessWidget {
  const HowToPlayDialog({super.key, this.onStartTour});

  final VoidCallback? onStartTour;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 470),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'How to Play Splash!',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const _TipTile(
                color: AppColors.azure,
                icon: Icons.touch_app_rounded,
                title: 'Aim & Adjust Force',
                body:
                    'Drag the glowing arrow tip (or drag anywhere on screen) to set angle and stream power. Turn on One-Thumb Auto-Flow in Settings to stream automatically while dragging!',
              ),
              const _TipTile(
                color: AppColors.gold,
                icon: Icons.gps_fixed_rounded,
                title: 'Hit the Gold Bullseye (1.5x Fill!)',
                body:
                    'Landing dead-center inside the gold target ring fills the bowl 1.5x faster and builds Streak Combos.',
              ),
              const _TipTile(
                color: AppColors.mint,
                icon: Icons.tune_rounded,
                title: 'Stage Physics',
                body:
                    'Watch for Gravity, Pressure, Spray, Air Drafts, Portals, and Physics Props.',
              ),
              const _TipTile(
                color: AppColors.coral,
                icon: Icons.pan_tool_alt_rounded,
                title: 'Tap Closed Lids & Bank Mirrors',
                body:
                    'Tap a closed toilet lid to flip it up first. On trick levels, bounce off angled Bank Mirrors for bonus points!',
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onStartTour != null) ...[
                    OutlinedButton.icon(
                      onPressed: onStartTour,
                      icon: const Icon(Icons.explore_rounded, size: 17),
                      label: const Text('Live Tour'),
                    ),
                    const SizedBox(width: 10),
                  ],
                  TactileButton(
                    onPressed: () => Navigator.of(context).pop(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: const Text('Got It'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  const _TipTile({
    required this.color,
    required this.icon,
    required this.title,
    required this.body,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.inkSecondary,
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
