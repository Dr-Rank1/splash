import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../ui/ui.dart';

/// Left-rail destinations for Profile & Settings.
enum ProfileRailTab {
  profile,
  gameplay,
  controls,
  audio,
  display,
  accessibility,
  language,
  dataPrivacy,
  about,
}

/// Compact rail matching the Shop left-rail pattern.
class ProfileRail extends StatelessWidget {
  const ProfileRail({
    super.key,
    required this.tab,
    required this.onSelect,
    this.horizontal = false,
  });

  final ProfileRailTab tab;
  final ValueChanged<ProfileRailTab> onSelect;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final items = <(ProfileRailTab, String, IconData)>[
      (ProfileRailTab.profile, l10n.profileRail, Icons.person_rounded),
      (ProfileRailTab.gameplay, l10n.settingsGameplay, Icons.sports_esports),
      (ProfileRailTab.controls, l10n.settingsControls, Icons.gamepad_rounded),
      (ProfileRailTab.audio, l10n.settingsAudio, Icons.volume_up_rounded),
      (ProfileRailTab.display, l10n.settingsDisplay, Icons.display_settings),
      (
        ProfileRailTab.accessibility,
        l10n.settingsAccessibility,
        Icons.accessibility_new_rounded,
      ),
      (ProfileRailTab.language, l10n.settingsLanguageCat, Icons.translate),
      (
        ProfileRailTab.dataPrivacy,
        l10n.settingsDataPrivacy,
        Icons.privacy_tip_outlined,
      ),
      (ProfileRailTab.about, l10n.settingsAbout, Icons.info_outline_rounded),
    ];

    final children = [
      for (final item in items)
        _RailChip(
          label: item.$2,
          icon: item.$3,
          active: tab == item.$1,
          shrinkWrap: horizontal,
          onTap: () => onSelect(item.$1),
        ),
    ];

    if (horizontal) {
      return ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final c in children)
            Padding(
              padding: EdgeInsets.only(right: t.space2),
              child: c,
            ),
        ],
      );
    }
    return ListView(children: children);
  }
}

class _RailChip extends StatelessWidget {
  const _RailChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.shrinkWrap = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool shrinkWrap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: t.label.copyWith(
        color: active ? Colors.white : t.ink,
        fontSize: 12,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: t.space2, right: t.space1),
      child: Material(
        color: active ? t.azure : t.glass,
        borderRadius: BorderRadius.circular(t.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(t.radiusMd),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: t.space2,
              vertical: t.space2 + 2,
            ),
            child: Row(
              mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Icon(icon, size: 18, color: active ? Colors.white : t.ink),
                SizedBox(width: t.space2),
                if (shrinkWrap) labelText else Flexible(child: labelText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
