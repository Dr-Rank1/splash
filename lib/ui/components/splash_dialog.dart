import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';
import 'splash_button.dart';

/// Animated scale+fade dialog. Uses a dim scrim — never BackdropFilter blur
/// over a live playfield.
Future<T?> showSplashDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final t = context.tokens;
  final reduced = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: reduced ? Duration.zero : t.durationSlow,
    pageBuilder: (ctx, anim, secondary) => builder(ctx),
    transitionBuilder: (ctx, anim, secondary, child) {
      final curved = CurvedAnimation(parent: anim, curve: t.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(scale: curved, child: child),
      );
    },
  );
}

/// Standard framed dialog shell.
class SplashDialog extends StatelessWidget {
  const SplashDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.onClose,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Material(
          color: t.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(t.radiusLg),
            side: BorderSide(color: t.line, width: 1.5),
          ),
          child: Padding(
            padding: EdgeInsets.all(t.space5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title, style: t.h2)),
                    if (onClose != null || Navigator.of(context).canPop())
                      IconButton(
                        onPressed: onClose ?? () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: t.ink),
                      ),
                  ],
                ),
                SizedBox(height: t.space3),
                Flexible(child: SingleChildScrollView(child: child)),
                if (actions != null && actions!.isNotEmpty) ...[
                  SizedBox(height: t.space4),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: t.space2,
                    runSpacing: t.space2,
                    children: actions!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Convenience confirm dialog.
Future<bool> showSplashConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool danger = false,
}) async {
  final result = await showSplashDialog<bool>(
    context: context,
    builder: (ctx) => SplashDialog(
      title: title,
      actions: [
        SplashButton(
          variant: SplashButtonVariant.ghost,
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(cancelLabel),
        ),
        SplashButton(
          variant: danger
              ? SplashButtonVariant.danger
              : SplashButtonVariant.primary,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
      child: Text(body, style: ctx.tokens.body),
    ),
  );
  return result == true;
}
