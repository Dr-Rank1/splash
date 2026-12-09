import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/hud/hud_logic.dart';
import 'package:splash_arcade/models/game_models.dart';

void main() {
  group('comboTierFor', () {
    test('maps streak thresholds to x5/x10/x15/x25', () {
      expect(comboTierFor(0), ComboTier.none);
      expect(comboTierFor(4), ComboTier.none);
      expect(comboTierFor(5), ComboTier.x5);
      expect(comboTierFor(9), ComboTier.x5);
      expect(comboTierFor(10), ComboTier.x10);
      expect(comboTierFor(14), ComboTier.x10);
      expect(comboTierFor(15), ComboTier.x15);
      expect(comboTierFor(24), ComboTier.x15);
      expect(comboTierFor(25), ComboTier.x25);
      expect(comboTierFor(40), ComboTier.x25);
    });

    test('tier scales grow with rank', () {
      expect(ComboTier.x5.scale, lessThan(ComboTier.x10.scale));
      expect(ComboTier.x10.scale, lessThan(ComboTier.x15.scale));
      expect(ComboTier.x15.scale, lessThan(ComboTier.x25.scale));
    });
  });

  group('warning thresholds', () {
    test('low resource below 20%', () {
      expect(isHudLowResource(0.19), isTrue);
      expect(isHudLowResource(0.20), isFalse);
      expect(isHudLowResource(1.0), isFalse);
    });

    test('high mess above 80%', () {
      expect(isHudHighMess(0.80), isFalse);
      expect(isHudHighMess(0.81), isTrue);
      expect(isHudHighMess(0.0), isFalse);
    });

    test('blitz urgency in last 10 seconds', () {
      expect(isBlitzUrgent(10), isTrue);
      expect(isBlitzUrgent(9.5), isTrue);
      expect(isBlitzUrgent(10.01), isFalse);
    });
  });

  group('gadget tips', () {
    test('detects portal and mirror tips', () {
      const level = LevelConfig(
        index: 31,
        title: 'Portal',
        subtitle: 'Warp',
        physics: PhysicsParams(density: 1, thrust: 1, spread: 0.1),
        portals: [
          PortalPair(
            entry: Offset(100, 100),
            exit: Offset(400, 200),
            radius: 28,
          ),
        ],
        deflectors: [
          BounceSurface(
            start: Offset(200, 100),
            end: Offset(260, 160),
            label: 'Mirror',
          ),
        ],
      );
      final tips = unseenGadgetTipsFor(level, {});
      expect(tips, containsAll([GadgetTipIds.portal, GadgetTipIds.mirror]));
      expect(
        unseenGadgetTipsFor(level, {GadgetTipIds.portal}),
        isNot(contains(GadgetTipIds.portal)),
      );
    });
  });
}
