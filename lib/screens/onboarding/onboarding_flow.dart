import 'package:flutter/material.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../onboarding/onboarding_config.dart';
import '../../services/ad_service.dart';
import '../../services/music_service.dart';
import '../../services/shader_service.dart';
import '../../services/sound_service.dart';
import '../../ui/ui.dart';
import '../game_screen.dart';
import 'onboarding_accessibility.dart';
import 'onboarding_cards.dart';
import 'onboarding_controls.dart';
import 'onboarding_logo.dart';

/// First-run onboarding orchestrator (logo → cards → tutorial → controls → a11y).
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required this.progress,
    required this.onProgressChanged,
    required this.soundService,
    this.musicService,
    required this.onFinished,
    this.adService,
    this.shaderService,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final SoundService soundService;
  final MusicService? musicService;
  final VoidCallback onFinished;
  final AdService? adService;
  final ShaderService? shaderService;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  late PlayerProgress _progress;
  late int _phase;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
    _phase = widget.progress.onboardingStep
        .clamp(0, OnboardingConfig.phaseComplete);
    if (_phase >= OnboardingConfig.phaseComplete) {
      _phase = OnboardingConfig.phaseLogo;
    }
  }

  @override
  void didUpdateWidget(covariant OnboardingFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _progress = widget.progress;
    }
  }

  void _commit(PlayerProgress next) {
    widget.onProgressChanged(next);
    setState(() => _progress = next);
  }

  void _setPhase(int phase) {
    final next = _progress.copyWith(onboardingStep: phase);
    _commit(next);
    setState(() => _phase = phase);
  }

  void _finish() {
    _commit(
      _progress.copyWith(
        onboardingVersion: OnboardingConfig.currentVersion,
        onboardingStep: 0,
      ),
    );
    widget.onFinished();
  }

  void _skipAll() {
    widget.soundService.playUiTap();
    _finish();
  }

  Future<void> _runTutorial() async {
    _setPhase(OnboardingConfig.phaseTutorial);
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (ctx) => GameScreen(
          mode: GameMode.campaignSingle,
          initialLevelIndex: 1,
          progress: _progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: (p) {
            _commit(p);
          },
          tutorialMode: true,
          onTutorialFinished: () {
            Navigator.of(ctx).pop('done');
          },
          onTutorialSkipped: () {
            Navigator.of(ctx).pop('skip');
          },
        ),
      ),
    );
    if (!mounted) return;
    if (result == 'skip') {
      _finish();
      return;
    }
    if (_progress.onboardingVersion >= OnboardingConfig.currentVersion) {
      widget.onFinished();
      return;
    }
    _setPhase(OnboardingConfig.phaseControls);
  }

  @override
  Widget build(BuildContext context) {
    // Phases use ColoredBox (no Scaffold). Material is required for
    // TextButton / Switch / ChoiceChip ancestors.
    final phase = switch (_phase) {
      OnboardingConfig.phaseLogo => OnboardingLogoPhase(
          reducedMotion: _progress.reducedMotion,
          onDone: () => _setPhase(OnboardingConfig.phaseCards),
        ),
      OnboardingConfig.phaseCards => OnboardingCardsPhase(
          onSkipAll: _skipAll,
          onContinue: () {
            widget.soundService.playUiTap();
            _runTutorial();
          },
        ),
      OnboardingConfig.phaseTutorial => ColoredBox(
          color: context.tokens.canvas,
          child: Center(
            child: SplashButton(
              onPressed: _runTutorial,
              child: Text(context.l10n.onboardingStart),
            ),
          ),
        ),
      OnboardingConfig.phaseControls => OnboardingControlsPhase(
          progress: _progress,
          onChanged: _commit,
          onSkip: () {
            widget.soundService.playUiTap();
            _setPhase(OnboardingConfig.phaseAccessibility);
          },
          onContinue: () {
            widget.soundService.playUiTap();
            _setPhase(OnboardingConfig.phaseAccessibility);
          },
        ),
      OnboardingConfig.phaseAccessibility => OnboardingAccessibilityPhase(
          progress: _progress,
          onChanged: _commit,
          onSkip: () {
            widget.soundService.playUiTap();
            _finish();
          },
          onContinue: () {
            widget.soundService.playUiTap();
            _finish();
          },
        ),
      _ => OnboardingLogoPhase(
          reducedMotion: _progress.reducedMotion,
          onDone: () => _setPhase(OnboardingConfig.phaseCards),
        ),
    };
    return Material(
      type: MaterialType.transparency,
      child: phase,
    );
  }
}
