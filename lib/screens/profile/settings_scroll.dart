import 'package:flutter/material.dart';

import '../../ui/ui.dart';

/// Shared scrollable glass list wrapper for settings categories.
class SettingsScrollList extends StatelessWidget {
  const SettingsScrollList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ListView(
      padding: EdgeInsets.only(bottom: t.space4),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}
