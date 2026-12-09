/// How the player aims the stream.
enum AimScheme {
  knob('knob'),
  slingshot('slingshot'),
  tapToAim('tapToAim'),
  joystick('joystick');

  const AimScheme(this.id);
  final String id;

  static AimScheme fromId(String? id) => AimScheme.values.firstWhere(
        (s) => s.id == id,
        orElse: () => AimScheme.slingshot,
      );
}

/// Resolves [AimScheme] for a save payload.
///
/// - Brand-new installs (`hasExistingSave == false`) → [AimScheme.slingshot].
/// - Existing saves with `aimScheme` → that value.
/// - Legacy saves without the key keep prior behavior via joystick/tap flags.
AimScheme migrateAimScheme({
  required bool hasExistingSave,
  String? storedAimSchemeId,
  required bool joystickAim,
  required bool touchAnywhereAim,
}) {
  if (!hasExistingSave) return AimScheme.slingshot;
  if (storedAimSchemeId != null && storedAimSchemeId.isNotEmpty) {
    return AimScheme.fromId(storedAimSchemeId);
  }
  if (joystickAim) return AimScheme.joystick;
  if (touchAnywhereAim) return AimScheme.tapToAim;
  return AimScheme.knob;
}

/// Keeps legacy boolean flags aligned with [AimScheme] for older readers.
({bool joystickAim, bool touchAnywhereAim}) legacyAimFlagsFor(AimScheme scheme) {
  return (
    joystickAim: scheme == AimScheme.joystick,
    touchAnywhereAim: scheme == AimScheme.tapToAim,
  );
}
