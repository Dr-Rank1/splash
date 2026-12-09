import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';
import 'splash_button.dart';

/// Friendly empty / locked state with optional CTA.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.body,
    this.icon = Icons.water_drop_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? body;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.all(t.space5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: t.heroGradient,
              boxShadow: t.shadowColored(t.azureDeep),
            ),
            child: Icon(icon, color: Colors.white, size: 36),
          ),
          SizedBox(height: t.space4),
          Text(title, style: t.title, textAlign: TextAlign.center),
          if (body != null) ...[
            SizedBox(height: t.space2),
            Text(body!, style: t.body, textAlign: TextAlign.center),
          ],
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: t.space4),
            SplashButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
