import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Smooth fade-and-glide page route transition.
Route<T> splashPageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.03, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Circular droplet reveal from [origin] (global offset). Falls back to fade when
/// [reducedMotion] is true.
Route<T> waterWipePageRoute<T>(
  Widget page, {
  Offset? origin,
  bool reducedMotion = false,
}) {
  if (reducedMotion) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, anim, _, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          child: child,
        );
      },
    );
  }

  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 480),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, anim, _, child) {
      final size = MediaQuery.sizeOf(context);
      final center = origin ?? Offset(size.width * 0.72, size.height * 0.48);
      final maxRadius = math.sqrt(
            math.pow(math.max(center.dx, size.width - center.dx), 2) +
                math.pow(math.max(center.dy, size.height - center.dy), 2),
          ) +
          48;
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return AnimatedBuilder(
        animation: curved,
        builder: (context, _) {
          return ClipPath(
            clipper: _DropletRevealClipper(
              progress: curved.value,
              origin: center,
              maxRadius: maxRadius,
            ),
            child: child,
          );
        },
      );
    },
  );
}

class _DropletRevealClipper extends CustomClipper<Path> {
  _DropletRevealClipper({
    required this.progress,
    required this.origin,
    required this.maxRadius,
  });

  final double progress;
  final Offset origin;
  final double maxRadius;

  @override
  Path getClip(Size size) {
    final radius = maxRadius * Curves.easeOutBack.transform(progress.clamp(0.0, 1.0));
    return Path()..addOval(Rect.fromCircle(center: origin, radius: radius));
  }

  @override
  bool shouldReclip(covariant _DropletRevealClipper oldClipper) {
    return oldClipper.progress != progress ||
        oldClipper.origin != origin ||
        oldClipper.maxRadius != maxRadius;
  }
}
