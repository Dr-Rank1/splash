import 'package:flutter/material.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/music_service.dart';
import '../../services/shader_service.dart';
import '../../services/share_service.dart';
import '../../services/sound_service.dart';
import '../../studio/my_levels.dart';
import '../../studio/studio_codec.dart';
import '../../studio/studio_history.dart';
import '../../studio/studio_level.dart';
import '../../ui/components/glass_card.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/components/splash_icon_button.dart';
import '../../ui/tokens/splash_tokens.dart';
import '../../widgets/route_transitions.dart';
import '../game_screen.dart';
import 'studio_canvas.dart';
import 'studio_palette.dart';
import 'studio_physics_panel.dart';

/// Level Studio editor: palette, canvas, physics, test/verify/share.
class LevelStudioEditor extends StatefulWidget {
  const LevelStudioEditor({
    super.key,
    required this.initial,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    this.musicService,
    this.adService,
    this.shaderService,
  });

  final StudioLevel initial;
  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final MusicService? musicService;
  final AdService? adService;
  final ShaderService? shaderService;

  @override
  State<LevelStudioEditor> createState() => _LevelStudioEditorState();
}

class _LevelStudioEditorState extends State<LevelStudioEditor> {
  late StudioHistory _history;
  String? _selectedId;
  late PlayerProgress _progress;

  StudioLevel get _level => _history.current;

  @override
  void initState() {
    super.initState();
    _history = StudioHistory(widget.initial);
    _progress = widget.progress;
  }

  void _commit(StudioLevel next) {
    _history.commit(
      next.copyWith(updatedAtMs: DateTime.now().millisecondsSinceEpoch),
    );
    setState(() {});
  }

  void _live(StudioLevel next) {
    _history.replaceTip(next);
    setState(() {});
  }

  void _saveLocal() {
    final levels = MyLevels.decodeList(_progress.studioLevelsJson);
    final next = MyLevels.upsert(levels, _level);
    final updated = _progress.copyWith(
      studioLevelsJson: MyLevels.encodeList(next),
    );
    _progress = updated;
    widget.onProgressChanged(updated);
    widget.soundService.playUiTap();
  }

  void _add(StudioObjectKind kind) {
    if (_level.atObjectCap) return;
    final id = 'o${DateTime.now().microsecondsSinceEpoch}';
    final obj = switch (kind) {
      StudioObjectKind.mirror => StudioObject(
          id: id,
          kind: kind,
          x: 420,
          y: 260,
          x2: 500,
          y2: 260,
        ),
      StudioObjectKind.windTunnel || StudioObjectKind.gravityFlip => StudioObject(
          id: id,
          kind: kind,
          x: 480,
          y: 300,
          w: 100,
          h: 56,
        ),
      _ => StudioObject(id: id, kind: kind, x: 460, y: 280),
    };
    _commit(_level.copyWith(objects: [..._level.objects, obj], verified: false));
    _selectedId = id;
  }

  void _updateObject(StudioObject updated, {required bool commit}) {
    final objs = [
      for (final o in _level.objects)
        if (o.id == updated.id) updated else o,
    ];
    final next = _level.copyWith(objects: objs, verified: false);
    if (commit) {
      _commit(next);
    } else {
      _live(next);
    }
  }

  void _deleteSelected() {
    final id = _selectedId;
    if (id == null) return;
    _commit(
      _level.copyWith(
        objects: [for (final o in _level.objects) if (o.id != id) o],
        verified: false,
      ),
    );
    _selectedId = null;
  }

  void _duplicateSelected() {
    final id = _selectedId;
    if (id == null || _level.atObjectCap) return;
    final src = _level.objects.where((o) => o.id == id).firstOrNull;
    if (src == null) return;
    final copy = src.copyWith(x: src.x + 20, y: src.y + 20);
    final neo = StudioObject(
      id: 'o${DateTime.now().microsecondsSinceEpoch}',
      kind: copy.kind,
      x: copy.x,
      y: copy.y,
      x2: copy.x2 == null ? null : copy.x2! + 20,
      y2: copy.y2 == null ? null : copy.y2! + 20,
      radius: copy.radius,
      rotationDeg: copy.rotationDeg,
      scale: copy.scale,
      w: copy.w,
      h: copy.h,
    );
    _commit(_level.copyWith(objects: [..._level.objects, neo], verified: false));
    _selectedId = neo.id;
  }

  Future<void> _play({required bool verify}) async {
    widget.soundService.playUiTap();
    _saveLocal();
    await Navigator.of(context).push(
      waterWipePageRoute<void>(
        GameScreen(
          mode: GameMode.sandbox,
          initialLevelIndex: 1,
          progress: _progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: (p) {
            _progress = p;
            widget.onProgressChanged(p);
          },
          studioLevel: _level,
          studioVerify: verify,
          onStudioVerified: (verified) {
            _commit(verified);
            _saveLocal();
          },
        ),
        reducedMotion: _progress.reducedMotion,
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _share() async {
    if (!_level.verified) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.studioVerifyBeforeShare)),
      );
      return;
    }
    final code = StudioCodec.encode(_level);
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final t = ctx.tokens;
        return AlertDialog(
          backgroundColor: t.surface,
          title: Text(
            ctx.l10n.studioShareTitle(_level.emoji, _level.name),
            style: t.title,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: PrettyQrView.data(
                  data: code,
                  decoration: PrettyQrDecoration(
                    shape: PrettyQrSmoothSymbol(color: t.ink),
                  ),
                ),
              ),
              SizedBox(height: t.space2),
              SelectableText(code, style: t.caption),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(ctx.l10n.done),
            ),
            ElevatedButton(
              onPressed: () async {
                await ShareService.shareText(
                  'Play my Splash! Level Studio course '
                  '${_level.emoji} ${_level.name}\n$code',
                );
              },
              child: Text(ctx.l10n.share),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final level = _level;

    return Scaffold(
      backgroundColor: t.canvas,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(t.space2),
          child: Column(
            children: [
              Row(
                children: [
                  SplashIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.cancel,
                    onPressed: () {
                      _saveLocal();
                      Navigator.pop(context);
                    },
                  ),
                  Expanded(
                    child: Text(
                      '${level.emoji} ${level.name}',
                      style: t.title.copyWith(color: t.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (level.verified)
                    Padding(
                      padding: EdgeInsets.only(right: t.space1),
                      child: Icon(Icons.verified_rounded, color: t.mint, size: 20),
                    ),
                  SplashIconButton(
                    icon: Icons.undo_rounded,
                    tooltip: 'Undo',
                    onPressed: _history.canUndo
                        ? () => setState(() => _history.undo())
                        : null,
                  ),
                  SplashIconButton(
                    icon: Icons.redo_rounded,
                    tooltip: 'Redo',
                    onPressed: _history.canRedo
                        ? () => setState(() => _history.redo())
                        : null,
                  ),
                  SplashIconButton(
                    icon: Icons.copy_rounded,
                    tooltip: 'Duplicate',
                    onPressed: _selectedId == null ? null : _duplicateSelected,
                  ),
                  SplashIconButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Delete',
                    onPressed: _selectedId == null ? null : _deleteSelected,
                  ),
                ],
              ),
              SizedBox(height: t.space1),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 7,
                      child: GlassCard(
                        opaque: true,
                        padding: EdgeInsets.all(t.space1),
                        child: StudioCanvas(
                          level: level,
                          selectedId: _selectedId,
                          onSelect: (id) => setState(() => _selectedId = id),
                          onLiveMove: (o) => _updateObject(o, commit: false),
                          onMoveCommit: (o) => _updateObject(o, commit: true),
                        ),
                      ),
                    ),
                    SizedBox(width: t.space2),
                    Expanded(
                      flex: 5,
                      child: GlassCard(
                        opaque: true,
                        padding: EdgeInsets.all(t.space2),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              StudioPalette(
                                level: level,
                                atCap: level.atObjectCap,
                                onAdd: _add,
                                onScene: (s) => _commit(
                                  level.copyWith(scene: s, verified: false),
                                ),
                                onTarget: (k) => _commit(
                                  level.copyWith(
                                    targetKind: k,
                                    verified: false,
                                  ),
                                ),
                              ),
                              SizedBox(height: t.space2),
                              StudioPhysicsPanel(
                                physics: level.physics,
                                onChanged: (p) => _commit(
                                  level.copyWith(physics: p, verified: false),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: t.space2),
              Row(
                children: [
                  Expanded(
                    child: SplashButton(
                      variant: SplashButtonVariant.secondary,
                      onPressed: () => _play(verify: false),
                      child: Text(l10n.studioTestPlay),
                    ),
                  ),
                  SizedBox(width: t.space2),
                  Expanded(
                    child: SplashButton(
                      variant: SplashButtonVariant.secondary,
                      onPressed: () => _play(verify: true),
                      child: Text(l10n.studioVerify),
                    ),
                  ),
                  SizedBox(width: t.space2),
                  Expanded(
                    child: SplashButton(
                      onPressed: _share,
                      child: Text(l10n.studioShare),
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
