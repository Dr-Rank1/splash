import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

Future<T?> showSplashBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final t = context.tokens;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(t.radiusLg),
            ),
            border: Border.all(color: t.line),
            boxShadow: t.shadowColored(t.azureDeep),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: t.space2),
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: t.line,
                    borderRadius: BorderRadius.circular(t.radiusPill),
                  ),
                ),
                Flexible(child: builder(ctx)),
              ],
            ),
          ),
        ),
      );
    },
  );
}
