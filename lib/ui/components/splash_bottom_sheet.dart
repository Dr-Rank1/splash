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
        child: Material(
          color: t.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(t.radiusLg),
            ),
            side: BorderSide(color: t.line),
          ),
          shadowColor: t.azureDeep,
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
