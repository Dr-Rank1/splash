import 'studio_level.dart';

/// Undo/redo stack for Level Studio drafts (stores immutable snapshots).
class StudioHistory {
  StudioHistory(StudioLevel initial)
      : _undo = [initial],
        _index = 0;

  final List<StudioLevel> _undo;
  int _index;
  static const int maxDepth = 40;

  StudioLevel get current => _undo[_index];
  bool get canUndo => _index > 0;
  bool get canRedo => _index < _undo.length - 1;

  /// Push a new draft after an edit (clears redo branch).
  void commit(StudioLevel next) {
    if (_index < _undo.length - 1) {
      _undo.removeRange(_index + 1, _undo.length);
    }
    _undo.add(next);
    if (_undo.length > maxDepth) {
      _undo.removeAt(0);
    } else {
      _index++;
    }
    // Keep index on last after trim-from-front.
    _index = _undo.length - 1;
  }

  /// Replace tip without growing history (e.g. live drag).
  void replaceTip(StudioLevel next) {
    _undo[_index] = next;
  }

  StudioLevel? undo() {
    if (!canUndo) return null;
    _index--;
    return current;
  }

  StudioLevel? redo() {
    if (!canRedo) return null;
    _index++;
    return current;
  }
}
