import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../services/ad_service.dart';
import '../../services/music_service.dart';
import '../../services/shader_service.dart';
import '../../services/sound_service.dart';
import '../../studio/my_levels.dart';
import '../../studio/studio_codec.dart';
import '../../studio/studio_level.dart';
import '../../ui/components/glass_card.dart';
import '../../ui/components/splash_badge.dart';
import '../../ui/components/splash_button.dart';
import '../../ui/components/splash_icon_button.dart';
import '../../ui/tokens/splash_tokens.dart';
import '../../widgets/route_transitions.dart';
import '../level_select/cached_scene_backdrop.dart';
import 'level_studio_editor.dart';
import 'play_shared_level_screen.dart';

/// My Levels hub + import entry for Level Studio.
class LevelStudioHub extends StatefulWidget {
  const LevelStudioHub({
    super.key,
    required this.progress,
    required this.soundService,
    required this.onProgressChanged,
    this.musicService,
    this.adService,
    this.shaderService,
  });

  final PlayerProgress progress;
  final SoundService soundService;
  final ValueChanged<PlayerProgress> onProgressChanged;
  final MusicService? musicService;
  final AdService? adService;
  final ShaderService? shaderService;

  @override
  State<LevelStudioHub> createState() => _LevelStudioHubState();
}

class _LevelStudioHubState extends State<LevelStudioHub> {
  late PlayerProgress _progress;
  final _importCtrl = TextEditingController();
  String? _importError;

  List<StudioLevel> get _levels =>
      MyLevels.decodeList(_progress.studioLevelsJson);

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
  }

  @override
  void dispose() {
    _importCtrl.dispose();
    super.dispose();
  }

  void _persist(List<StudioLevel> levels) {
    final updated = _progress.copyWith(
      studioLevelsJson: MyLevels.encodeList(levels),
    );
    setState(() => _progress = updated);
    widget.onProgressChanged(updated);
  }

  Future<void> _openEditor(StudioLevel level) async {
    widget.soundService.playUiTap();
    await Navigator.of(context).push(
      waterWipePageRoute<void>(
        LevelStudioEditor(
          initial: level,
          progress: _progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: (p) {
            setState(() => _progress = p);
            widget.onProgressChanged(p);
          },
        ),
        reducedMotion: _progress.reducedMotion,
      ),
    );
    if (mounted) setState(() {});
  }

  void _newLevel() {
    if (_levels.length >= MyLevels.maxSlots) return;
    final level = StudioLevel.blank(
      id: 'lvl_${DateTime.now().millisecondsSinceEpoch}',
      authorName: _progress.displayName,
    );
    _persist(MyLevels.upsert(_levels, level));
    _openEditor(level);
  }

  void _import() {
    final result = StudioCodec.decode(_importCtrl.text);
    setState(() {
      _importError = result.error;
    });
    if (!result.isOk) return;
    final level = result.level!.copyWith(
      authorName: result.level!.authorName,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    // Shared codes open the play screen; local save optional from there.
    Navigator.of(context).push(
      waterWipePageRoute<void>(
        PlaySharedLevelScreen(
          level: level,
          warnings: result.warnings,
          progress: _progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: (p) {
            setState(() => _progress = p);
            widget.onProgressChanged(p);
          },
          onSaveCopy: (copy) {
            _persist(MyLevels.upsert(_levels, copy));
          },
        ),
        reducedMotion: _progress.reducedMotion,
      ),
    );
  }

  Future<void> _rename(StudioLevel level) async {
    final ctrl = TextEditingController(text: level.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final t = ctx.tokens;
        return AlertDialog(
          backgroundColor: t.surface,
          title: Text(ctx.l10n.studioRename, style: t.title),
          content: TextField(controller: ctrl, maxLength: StudioLevel.maxNameLen),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(ctx.l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: Text(ctx.l10n.done),
            ),
          ],
        );
      },
    );
    ctrl.dispose();
    if (name == null || name.isEmpty) return;
    _persist(
      MyLevels.upsert(
        _levels,
        level.copyWith(
          name: name,
          updatedAtMs: DateTime.now().millisecondsSinceEpoch,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final levels = _levels;
    final short = MediaQuery.sizeOf(context).height < 400;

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
                      'Level Studio',
                      style: t.h2.copyWith(color: t.ink),
                    ),
                  ),
                  SplashButton(
                    size: SplashButtonSize.s,
                    onPressed:
                        levels.length >= MyLevels.maxSlots ? null : _newLevel,
                    child: Text(l10n.studioNew),
                  ),
                ],
              ),
              SizedBox(height: t.space2),
              GlassCard(
                opaque: true,
                padding: EdgeInsets.all(t.space2),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('studio_import_field'),
                        controller: _importCtrl,
                        decoration: const InputDecoration(
                          hintText: 'SPLASH2:… or SPLASH1:…',
                          labelText: 'Import code',
                        ),
                        minLines: 1,
                        maxLines: short ? 1 : 2,
                      ),
                    ),
                    SplashIconButton(
                      icon: Icons.paste_rounded,
                      tooltip: 'Paste',
                      onPressed: () async {
                        final data =
                            await Clipboard.getData(Clipboard.kTextPlain);
                        if (data?.text != null) {
                          _importCtrl.text = data!.text!;
                        }
                      },
                    ),
                    SplashButton(
                      size: SplashButtonSize.s,
                      onPressed: _import,
                      child: Text(l10n.studioOpen),
                    ),
                  ],
                ),
              ),
              if (_importError != null) ...[
                SizedBox(height: t.space1),
                Text(_importError!, style: t.caption.copyWith(color: t.coral)),
              ],
              SizedBox(height: t.space2),
              Text(
                'My Levels (${levels.length}/${MyLevels.maxSlots})',
                style: t.label.copyWith(color: t.ink),
              ),
              SizedBox(height: t.space1),
              Expanded(
                child: levels.isEmpty
                    ? Center(
                        child: Text(
                          'Create a level or import a code to get started.',
                          style: t.caption.copyWith(color: t.inkSoft),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                        itemCount: levels.length,
                        separatorBuilder: (_, _) => SizedBox(height: t.space2),
                        itemBuilder: (context, i) {
                          final level = levels[i];
                          final edited = DateTime.fromMillisecondsSinceEpoch(
                            level.updatedAtMs,
                          );
                          return GlassCard(
                            opaque: true,
                            padding: EdgeInsets.all(t.space2),
                            child: InkWell(
                              onTap: () => _openEditor(level),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 72,
                                    height: 48,
                                    child: ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(t.radiusSm),
                                      child: CachedSceneBackdrop(
                                        scene: level.scene,
                                        gradient: LinearGradient(
                                          colors: [
                                            t.azure.withValues(alpha: 0.2),
                                            t.aqua.withValues(alpha: 0.05),
                                          ],
                                        ),
                                        reducedMotion: _progress.reducedMotion,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: t.space2),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${level.emoji} ${level.name}',
                                          style: t.label.copyWith(color: t.ink),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          'Edited ${edited.year}-'
                                          '${edited.month.toString().padLeft(2, '0')}-'
                                          '${edited.day.toString().padLeft(2, '0')}',
                                          style: t.caption
                                              .copyWith(color: t.inkSoft),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (level.verified)
                                    const SplashBadge(
                                      label: 'Verified',
                                      kind: SplashBadgeKind.rare,
                                      icon: Icons.verified_rounded,
                                    ),
                                  SplashIconButton(
                                    icon: Icons.drive_file_rename_outline,
                                    tooltip: 'Rename',
                                    onPressed: () => _rename(level),
                                  ),
                                  SplashIconButton(
                                    icon: Icons.copy_rounded,
                                    tooltip: 'Duplicate',
                                    onPressed: () {
                                      widget.soundService.playUiTap();
                                      _persist(
                                        MyLevels.duplicate(_levels, level.id),
                                      );
                                    },
                                  ),
                                  SplashIconButton(
                                    icon: Icons.delete_outline_rounded,
                                    tooltip: 'Delete',
                                    onPressed: () {
                                      widget.soundService.playUiTap();
                                      _persist(
                                        MyLevels.remove(_levels, level.id),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
