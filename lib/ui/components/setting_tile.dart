import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

/// Settings row supporting switch, slider, or choice chips.
class SettingTile extends StatelessWidget {
  const SettingTile.switcher({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  })  : _kind = _SettingKind.switcher,
        sliderValue = null,
        onSliderChanged = null,
        choices = null,
        choiceIndex = null,
        onChoiceChanged = null;

  const SettingTile.slider({
    super.key,
    required this.title,
    this.subtitle,
    required this.sliderValue,
    required this.onSliderChanged,
  })  : _kind = _SettingKind.slider,
        value = null,
        onChanged = null,
        choices = null,
        choiceIndex = null,
        onChoiceChanged = null;

  const SettingTile.choice({
    super.key,
    required this.title,
    this.subtitle,
    required this.choices,
    required this.choiceIndex,
    required this.onChoiceChanged,
  })  : _kind = _SettingKind.choice,
        value = null,
        onChanged = null,
        sliderValue = null,
        onSliderChanged = null;

  final _SettingKind _kind;
  final String title;
  final String? subtitle;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final double? sliderValue;
  final ValueChanged<double>? onSliderChanged;
  final List<String>? choices;
  final int? choiceIndex;
  final ValueChanged<int>? onChoiceChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.space2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.label),
                    if (subtitle != null)
                      Text(subtitle!, style: t.caption),
                  ],
                ),
              ),
              if (_kind == _SettingKind.switcher)
                Switch.adaptive(
                  value: value ?? false,
                  onChanged: onChanged,
                ),
            ],
          ),
          if (_kind == _SettingKind.slider) ...[
            SizedBox(height: t.space1),
            Slider(
              value: (sliderValue ?? 0).clamp(0.0, 1.0),
              onChanged: onSliderChanged,
            ),
          ],
          if (_kind == _SettingKind.choice && choices != null) ...[
            SizedBox(height: t.space2),
            Wrap(
              spacing: t.space2,
              runSpacing: t.space2,
              children: [
                for (var i = 0; i < choices!.length; i++)
                  ChoiceChip(
                    label: Text(choices![i]),
                    selected: choiceIndex == i,
                    onSelected: (_) => onChoiceChanged?.call(i),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

enum _SettingKind { switcher, slider, choice }
