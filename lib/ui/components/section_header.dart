import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

/// Section title with optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.title),
              if (subtitle != null) ...[
                SizedBox(height: t.space1),
                Text(subtitle!, style: t.caption),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
