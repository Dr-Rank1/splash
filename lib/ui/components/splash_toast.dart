import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../tokens/splash_tokens.dart';

/// Styles toastification toasts to match Splash Glass.
class SplashToast {
  SplashToast._();

  static ToastificationItem show(
    BuildContext context, {
    required String title,
    String? description,
    ToastificationType type = ToastificationType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final t = context.tokens;
    return toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.flatColored,
      title: Text(title, style: t.label.copyWith(color: t.ink)),
      description: description == null
          ? null
          : Text(description, style: t.caption),
      autoCloseDuration: duration,
      borderRadius: BorderRadius.circular(t.radiusMd),
      backgroundColor: t.surface,
      foregroundColor: t.ink,
      borderSide: BorderSide(color: t.line),
      showProgressBar: false,
    );
  }
}
