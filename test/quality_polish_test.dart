import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/models/game_models.dart';
import 'package:splash_arcade/painters/liquid_surface.dart';
import 'package:splash_arcade/painters/scene_atmosphere.dart';
import 'package:splash_arcade/services/quality_service.dart';

void main() {
  group('QualityService polish gates', () {
    test('Low skips atmosphere and polish FX', () {
      final q = QualityService(preference: GraphicsQuality.low);
      expect(q.allows(Fx.sceneAtmosphere), isFalse);
      expect(q.allows(Fx.contactShadows), isFalse);
      expect(q.allows(Fx.characterPolish), isFalse);
      expect(q.allows(Fx.targetPolish), isFalse);
      expect(q.allows(Fx.impactPolish), isFalse);
      expect(q.allows(Fx.streamShader), isFalse);
      expect(q.allows(Fx.weather), isFalse);
    });

    test('Medium and High enable atmosphere polish', () {
      for (final pref in [GraphicsQuality.medium, GraphicsQuality.high]) {
        final q = QualityService(preference: pref);
        expect(q.allows(Fx.sceneAtmosphere), isTrue);
        expect(q.allows(Fx.targetPolish), isTrue);
        expect(q.allows(Fx.impactPolish), isTrue);
      }
    });
  });

  group('LiquidSurface', () {
    test('tint brightens with fill', () {
      final low = LiquidSurface.tintForFill(0.1);
      final high = LiquidSurface.tintForFill(0.95);
      expect(high.computeLuminance(), greaterThan(low.computeLuminance()));
    });
  });

  group('SceneAtmosphere ultra-wide pad', () {
    test('pads min/max outward', () {
      expect(SceneAtmosphere.paddedMinX(0), -SceneAtmosphere.ultraWidePad);
      expect(SceneAtmosphere.paddedMaxX(1000), 1000 + SceneAtmosphere.ultraWidePad);
    });
  });
}
