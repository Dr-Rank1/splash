/// First-run onboarding versioning and phase indices.
class OnboardingConfig {
  OnboardingConfig._();

  /// Bump when the onboarding script changes enough to re-show for everyone.
  static const int currentVersion = 1;

  /// Phase indices persisted in [PlayerProgress.onboardingStep] for resume.
  static const int phaseLogo = 0;
  static const int phaseCards = 1;
  static const int phaseTutorial = 2;
  static const int phaseControls = 3;
  static const int phaseAccessibility = 4;
  static const int phaseComplete = 5;

  static const int phaseCount = 6;
}
