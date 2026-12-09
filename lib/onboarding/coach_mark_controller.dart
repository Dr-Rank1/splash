import 'package:flutter/material.dart';

/// Events the coach-mark engine listens for (game + HUD tips).
enum CoachMarkEvent {
  aimChanged,
  flowStarted,
  bullseyeHit,
  levelWon,
  dismissed,
}

/// Optional animated hand cue over the playfield / HUD.
enum CoachMarkHandGesture {
  aimPull,
  tap,
  none,
}

/// One spotlight + copy + optional advance condition.
class CoachMarkStep {
  const CoachMarkStep({
    required this.id,
    required this.title,
    required this.body,
    this.targetKey,
    this.advanceOn,
    this.handGesture = CoachMarkHandGesture.none,
    this.skippable = true,
  });

  final String id;
  final String title;
  final String body;
  final GlobalKey? targetKey;
  final CoachMarkEvent? advanceOn;
  final CoachMarkHandGesture handGesture;
  final bool skippable;
}

/// Reusable coach-mark state machine for onboarding and HUD gadget tips.
class CoachMarkController extends ChangeNotifier {
  final List<CoachMarkStep> _steps = [];
  int _index = 0;
  bool _active = false;

  bool get isActive => _active && _steps.isNotEmpty;
  int get index => _index;
  int get length => _steps.length;
  CoachMarkStep? get current =>
      isActive && _index < _steps.length ? _steps[_index] : null;

  /// Starts (or restarts) a sequence. Replaces any in-flight tour.
  void start(List<CoachMarkStep> steps, {int at = 0}) {
    _steps
      ..clear()
      ..addAll(steps);
    _index = at.clamp(0, steps.isEmpty ? 0 : steps.length - 1);
    _active = steps.isNotEmpty;
    notifyListeners();
  }

  /// Advances when [event] matches the current step's [CoachMarkStep.advanceOn].
  void onEvent(CoachMarkEvent event) {
    final step = current;
    if (step == null) return;
    if (step.advanceOn == null || step.advanceOn == event) {
      next();
    }
  }

  void next() {
    if (!isActive) return;
    if (_index >= _steps.length - 1) {
      _active = false;
      _steps.clear();
      _index = 0;
      notifyListeners();
      return;
    }
    _index++;
    notifyListeners();
  }

  void skip() {
    if (current?.skippable == false) return;
    next();
  }

  void skipAll() {
    if (!isActive) return;
    _active = false;
    _steps.clear();
    _index = 0;
    notifyListeners();
  }

  void stop() => skipAll();
}
