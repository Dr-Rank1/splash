import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

/// Pill segmented control.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: EdgeInsets.all(t.space1),
      decoration: BoxDecoration(
        color: t.glass,
        borderRadius: BorderRadius.circular(t.radiusPill),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: t.durationNormal,
                  curve: t.easeOutCubic,
                  padding: EdgeInsets.symmetric(vertical: t.space2 + 2),
                  decoration: BoxDecoration(
                    gradient: i == index ? t.heroGradient : null,
                    borderRadius: BorderRadius.circular(t.radiusPill),
                    boxShadow: i == index ? t.shadowColored(t.azureDeep) : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(
                      color: i == index ? Colors.white : t.inkSoft,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
