import 'package:flutter/material.dart';

import '../../ui/ui.dart';
import '../tactile_ui.dart';

/// Compact party handoff card shown between Player 1 and Player 2 turns.
class CeremonyPartyCard extends StatelessWidget {
  const CeremonyPartyCard({
    super.key,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: EdgeInsets.all(t.space3),
      padding: EdgeInsets.all(t.space4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.radiusLg),
        border: Border.all(color: t.glassBorder),
        boxShadow: t.shadowColored(t.violet),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.group_rounded, size: 40, color: t.violet),
          SizedBox(height: t.space2),
          Text(title, style: t.h2.copyWith(color: t.ink)),
          SizedBox(height: t.space2),
          Text(
            message,
            textAlign: TextAlign.center,
            style: t.body.copyWith(color: t.inkSoft),
          ),
          SizedBox(height: t.space4),
          SizedBox(
            width: double.infinity,
            child: TactileButton(
              onPressed: onAction,
              backgroundColor: t.violet,
              lipColor: t.violet,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(child: Text(actionLabel)),
            ),
          ),
        ],
      ),
    );
  }
}
