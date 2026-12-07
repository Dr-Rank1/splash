import 'dart:ui' as ui;

/// Manages compiled GLSL fragment shaders (`liquid_stream.frag` and
/// `water_ripple.frag`) with graceful synchronous fallbacks for headless tests.
class ShaderService {
  ShaderService({this.testMode = false});

  final bool testMode;
  ui.FragmentProgram? _streamProgram;
  ui.FragmentProgram? _rippleProgram;
  ui.FragmentShader? _streamShader;
  ui.FragmentShader? _rippleShader;
  bool _loading = false;

  ui.FragmentShader? get streamShader => _streamShader;
  ui.FragmentShader? get rippleShader => _rippleShader;

  Future<void> init() async {
    if (testMode || _loading) return;
    _loading = true;
    try {
      _streamProgram = await ui.FragmentProgram.fromAsset(
        'shaders/liquid_stream.frag',
      );
      _streamShader = _streamProgram!.fragmentShader();
    } catch (_) {
      // Safe fallback in environments without shader compilation support
    }
    try {
      _rippleProgram = await ui.FragmentProgram.fromAsset(
        'shaders/water_ripple.frag',
      );
      _rippleShader = _rippleProgram!.fragmentShader();
    } catch (_) {
      // Safe fallback in environments without shader compilation support
    }
  }
}
