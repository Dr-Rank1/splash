import 'package:flutter/material.dart';

import '../tokens/splash_tokens.dart';

/// Settings row supporting switch, slider, choice chips, or an action row.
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
        sliderMin = 0,
        sliderMax = 1,
        sliderDivisions = null,
        choices = null,
        choiceIndex = null,
        onChoiceChanged = null,
        onTap = null,
        trailing = null;

  const SettingTile.slider({
    super.key,
    required this.title,
    this.subtitle,
    required this.sliderValue,
    required this.onSliderChanged,
    this.sliderMin = 0,
    this.sliderMax = 1,
    this.sliderDivisions,
  })  : _kind = _SettingKind.slider,
        value = null,
        onChanged = null,
        choices = null,
        choiceIndex = null,
        onChoiceChanged = null,
        onTap = null,
        trailing = null;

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
        onSliderChanged = null,
        sliderMin = 0,
        sliderMax = 1,
        sliderDivisions = null,
        onTap = null,
        trailing = null;

  const SettingTile.action({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.trailing,
  })  : _kind = _SettingKind.action,
        value = null,
        onChanged = null,
        sliderValue = null,
        onSliderChanged = null,
        sliderMin = 0,
        sliderMax = 1,
        sliderDivisions = null,
        choices = null,
        choiceIndex = null,
        onChoiceChanged = null;

  final _SettingKind _kind;
  final String title;
  final String? subtitle;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final double? sliderValue;
  final ValueChanged<double>? onSliderChanged;
  final double sliderMin;
  final double sliderMax;
  final int? sliderDivisions;
  final List<String>? choices;
  final int? choiceIndex;
  final ValueChanged<int>? onChoiceChanged;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final body = Column(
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
            if (_kind == _SettingKind.action)
              trailing ??
                  Icon(Icons.chevron_right_rounded, color: t.inkSoft),
          ],
        ),
        if (_kind == _SettingKind.slider) ...[
          SizedBox(height: t.space1),
          Slider(
            min: sliderMin,
            max: sliderMax,
            divisions: sliderDivisions,
            value: (sliderValue ?? sliderMin).clamp(sliderMin, sliderMax),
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
    );

    // Always provide Material — chips / switches / sliders need it when the
    // tile sits in GlassCard / ColoredBox without a Scaffold.
    final materialBody = Material(
      type: MaterialType.transparency,
      child: _kind == _SettingKind.action
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(t.radiusSm),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: t.space1),
                child: body,
              ),
            )
          : body,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.space2),
      child: materialBody,
    );
  }
}

enum _SettingKind { switcher, slider, choice, action }
