import 'package:flutter/material.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/music_service.dart';
import '../../services/shader_service.dart';
import '../../services/sound_service.dart';
import '../../studio/studio_codec.dart';
import '../../studio/studio_level.dart';
import '../../ui/components/glass_card.dart';
import '../../ui/components/splash_badge.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/components/splash_icon_button.dart';
import '../../ui/tokens/splash_tokens.dart';
import '../../widgets/route_transitions.dart';
import '../game_screen.dart';
import '../level_select/cached_scene_backdrop.dart';

/// Preview + play a shared Level Studio course.
class PlaySharedLevelScreen extends StatelessWidget {
  const PlaySharedLevelScreen({
    super.key,
    required this.level,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    this.warnings = const [],
    this.musicService,
    this.adService,
    this.shaderService,
    this.onSaveCopy,
  });

  final StudioLevel level;
  final List<String> warnings;
  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final MusicService? musicService;
  final AdService? adService;
  final ShaderService? shaderService;
  final ValueChanged<StudioLevel>? onSaveCopy;

  void _play(BuildContext context) {
    soundService.playUiTap();
    Navigator.of(context).push(
      waterWipePageRoute<void>(
        GameScreen(
          mode: GameMode.sandbox,
          initialLevelIndex: 1,
          progress: progress,
          soundService: soundService,
          musicService: musicService,
          adService: adService,
          shaderService: shaderService,
          onProgressChanged: onProgressChanged,
          studioLevel: level,
          studioVerify: false,
        ),
        reducedMotion: progress.reducedMotion,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final code = StudioCodec.encode(level);

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(t.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SplashIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.cancel,
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Play shared level',
                      style: t.h2.copyWith(color: t.ink),
                    ),
                  ),
                ],
              ),
              SizedBox(height: t.space3),
              Expanded(
                child: GlassCard(
                  opaque: true,
                  padding: EdgeInsets.all(t.space3),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 120,
                          width: double.infinity,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(t.radiusMd),
                            child: CachedSceneBackdrop(
                              scene: level.scene,
                              gradient: LinearGradient(
                                colors: [
                                  t.azure.withValues(alpha: 0.25),
                                  t.mint.withValues(alpha: 0.08),
                                ],
                              ),
                              reducedMotion: progress.reducedMotion,
                            ),
                          ),
                        ),
                        SizedBox(height: t.space3),
                        Text(
                          '${level.emoji} ${level.name}',
                          style: t.h2.copyWith(color: t.ink),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: t.space1),
                        Text(
                          'by ${level.authorName}',
                          style: t.body.copyWith(color: t.inkSoft),
                        ),
                        SizedBox(height: t.space2),
                        if (level.verified)
                          const SplashBadge(
                            label: 'Verified',
                            kind: SplashBadgeKind.rare,
                            icon: Icons.verified_rounded,
                          )
                        else
                          SplashBadge(
                            label: 'Unverified',
                            kind: SplashBadgeKind.locked,
                          ),
                        for (final w in warnings) ...[
                          SizedBox(height: t.space2),
                          Text(w, style: t.caption.copyWith(color: t.goldDeep)),
                        ],
                        SizedBox(height: t.space3),
                        SizedBox(
                          width: 96,
                          height: 96,
                          child: PrettyQrView.data(
                            data: code,
                            decoration: PrettyQrDecoration(
                              shape: PrettyQrSmoothSymbol(color: t.ink),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: t.space2),
              Row(
                children: [
                  if (onSaveCopy != null)
                    Expanded(
                      child: SplashButton(
                        variant: SplashButtonVariant.secondary,
                        onPressed: () {
                          soundService.playUiTap();
                          final copy = StudioLevel(
                            id: 'lvl_${DateTime.now().millisecondsSinceEpoch}',
                            name: level.name,
                            emoji: level.emoji,
                            updatedAtMs:
                                DateTime.now().millisecondsSinceEpoch,
                            physics: level.physics,
                            scene: level.scene,
                            targetKind: level.targetKind,
                            objects: level.objects,
                            toiletX: level.toiletX,
                            bowlRimY: level.bowlRimY,
                            bowlHalfWidth: level.bowlHalfWidth,
                            verified: level.verified,
                            verifyTape: level.verifyTape,
                            authorName: progress.displayName,
                          );
                          onSaveCopy!(copy);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.studioSavedToMyLevels),
                            ),
                          );
                        },
                        child: Text(l10n.studioSaveCopy),
                      ),
                    ),
                  if (onSaveCopy != null) SizedBox(width: t.space2),
                  Expanded(
                    flex: 2,
                    child: SplashButton(
                      key: const ValueKey('play_shared_level'),
                      onPressed: () => _play(context),
                      child: Text(l10n.studioPlay),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
