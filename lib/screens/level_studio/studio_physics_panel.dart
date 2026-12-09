import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/tokens/splash_tokens.dart';

/// Live physics sliders for Level Studio.
class StudioPhysicsPanel extends StatelessWidget {
  const StudioPhysicsPanel({
    super.key,
    required this.physics,
    required this.onChanged,
  });

  final PhysicsParams physics;
  final ValueChanged<PhysicsParams> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    Widget slider({
      required String label,
      required double value,
      required double min,
      required double max,
      required ValueChanged<double> onChange,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$label ${value.toStringAsFixed(2)}',
            style: t.caption.copyWith(color: t.inkSoft),
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChange,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.studioPhysics, style: t.label.copyWith(color: t.ink)),
        slider(
          label: 'Density',
          value: physics.density,
          min: 0.4,
          max: 2.0,
          onChange: (v) => onChanged(physics.copyWith(density: v)),
        ),
        slider(
          label: 'Thrust',
          value: physics.thrust,
          min: 0.5,
          max: 1.8,
          onChange: (v) => onChanged(physics.copyWith(thrust: v)),
        ),
        slider(
          label: 'Spread',
          value: physics.spread,
          min: 0.0,
          max: 0.9,
          onChange: (v) => onChanged(physics.copyWith(spread: v)),
        ),
        slider(
          label: 'Draft',
          value: physics.draft,
          min: -0.9,
          max: 0.9,
          onChange: (v) => onChanged(physics.copyWith(draft: v)),
        ),
        slider(
          label: 'Grogginess',
          value: physics.grogginess,
          min: 0.0,
          max: 1.0,
          onChange: (v) => onChanged(physics.copyWith(grogginess: v)),
        ),
      ],
    );
  }
}
