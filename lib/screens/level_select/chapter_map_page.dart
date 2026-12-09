import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../data/levels.dart';
import '../../l10n/l10n_ext.dart';
import '../../models/game_models.dart';
import '../../ui/tokens/splash_tokens.dart';
import 'cached_scene_backdrop.dart';
import 'chapter_header.dart';
import 'chapter_path_painter.dart';
import 'path_layout.dart';
import 'stage_node.dart';

/// One chapter page: backdrop, header, winding path + stage nodes.
class ChapterMapPage extends StatefulWidget {
  const ChapterMapPage({
    super.key,
    required this.chapterIndex,
    required this.progress,
    required this.gradient,
    required this.selectedLevelIndex,
    required this.onSelectLevel,
    required this.onClaimChest,
    required this.focusLevelIndex,
  });

  final int chapterIndex;
  final PlayerProgress progress;
  final Gradient gradient;
  final int? selectedLevelIndex;
  final ValueChanged<LevelConfig> onSelectLevel;
  final void Function(int threshold) onClaimChest;
  final int focusLevelIndex;

  @override
  State<ChapterMapPage> createState() => _ChapterMapPageState();
}

class _ChapterMapPageState extends State<ChapterMapPage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _dashPhase = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (widget.progress.reducedMotion) return;
      setState(() => _dashPhase = elapsed.inMilliseconds / 40.0);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  StageNodeState _stateFor(LevelConfig level) {
    final unlocked = LevelCatalog.isStageUnlocked(
      level.index,
      widget.progress.highestUnlockedLevel,
    );
    if (!unlocked) return StageNodeState.locked;
    final stars = widget.progress.starsByLevel[level.index] ?? 0;
    if (level.index == widget.focusLevelIndex) return StageNodeState.current;
    if (stars > 0 || level.index < widget.progress.highestUnlockedLevel) {
      return StageNodeState.completed;
    }
    return StageNodeState.current;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final levels = LevelCatalog.levelsForChapter(widget.chapterIndex);
    final scene = levels.isEmpty ? LevelScene.bathroom : levels.first.scene;

    return Column(
      children: [
        ChapterHeader(
          chapterIndex: widget.chapterIndex,
          progress: widget.progress,
          onClaimChest: widget.onClaimChest,
        ),
        SizedBox(height: t.space2),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(t.radiusMd),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CachedSceneBackdrop(
                    scene: scene,
                    gradient: widget.gradient,
                    reducedMotion: widget.progress.reducedMotion,
                  ),
                ),
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      final nodes = ChapterPathLayout.nodePositions(
                        size,
                        levels.length,
                      );
                      var completedThrough = -1;
                      for (var i = 0; i < levels.length; i++) {
                        final stars =
                            widget.progress.starsByLevel[levels[i].index] ?? 0;
                        final unlocked = LevelCatalog.isStageUnlocked(
                          levels[i].index,
                          widget.progress.highestUnlockedLevel,
                        );
                        if (unlocked &&
                            (stars > 0 ||
                                levels[i].index <
                                    widget.progress.highestUnlockedLevel)) {
                          completedThrough = i;
                        } else {
                          break;
                        }
                      }

                      return Stack(
                        children: [
                          CustomPaint(
                            size: size,
                            painter: ChapterPathPainter(
                              nodes: nodes,
                              completedThroughIndex: completedThrough,
                              gold: t.gold,
                              line: t.line,
                              dashPhase: widget.progress.reducedMotion
                                  ? 0
                                  : _dashPhase,
                            ),
                          ),
                          for (var i = 0; i < levels.length; i++)
                            Positioned(
                              left: nodes[i].dx - 36,
                              top: nodes[i].dy - 36,
                              child: StageNode(
                                key: ValueKey('stage_node_${levels[i].index}'),
                                level: levels[i],
                                state: _stateFor(levels[i]),
                                stars: widget.progress
                                        .starsByLevel[levels[i].index] ??
                                    0,
                                reducedMotion: widget.progress.reducedMotion,
                                showAvatar: levels[i].index ==
                                    widget.focusLevelIndex,
                                hat: widget.progress.equippedHat,
                                onTap: () {
                                  final unlocked =
                                      LevelCatalog.isStageUnlocked(
                                    levels[i].index,
                                    widget.progress.highestUnlockedLevel,
                                  );
                                  if (!unlocked) {
                                    final unlockAt = levels[i].index - 1;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          context.l10n
                                              .clearStageToUnlock(unlockAt),
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                    return;
                                  }
                                  widget.onSelectLevel(levels[i]);
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
