import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

import '../challenge/challenge_codec.dart';
import '../l10n/l10n_ext.dart';
import '../models/game_models.dart';
import '../services/ad_service.dart';
import '../services/music_service.dart';
import '../services/shader_service.dart';
import '../services/sound_service.dart';
import '../ui/components/glass_card.dart';
import '../ui/components/splash_button.dart';
import '../ui/components/splash_icon_button.dart';
import '../ui/tokens/splash_tokens.dart';
import '../widgets/route_transitions.dart';
import 'game_screen.dart';

/// Paste / QR a `SPLASHC1:` challenge and launch the same seeded run.
class ChallengeEnterScreen extends StatefulWidget {
  const ChallengeEnterScreen({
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
  State<ChallengeEnterScreen> createState() => _ChallengeEnterScreenState();
}

class _ChallengeEnterScreenState extends State<ChallengeEnterScreen> {
  final _controller = TextEditingController();
  String? _error;
  ChallengeInvite? _invite;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _decode() {
    final result = ChallengeInvite.decode(_controller.text);
    setState(() {
      if (result.isOk) {
        _invite = result.invite;
        _error = null;
      } else {
        _invite = null;
        _error = result.error;
      }
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    _controller.text = text;
    _decode();
  }

  void _play() {
    final invite = _invite;
    if (invite == null) return;
    widget.soundService.playUiTap();
    final mode = switch (invite.mode) {
      'daily' => GameMode.daily,
      'endless' => GameMode.endless,
      _ => GameMode.campaignSingle,
    };
    Navigator.of(context).push(
      waterWipePageRoute<void>(
        GameScreen(
          mode: mode,
          initialLevelIndex: invite.levelIndex,
          progress: widget.progress,
          soundService: widget.soundService,
          musicService: widget.musicService,
          adService: widget.adService,
          shaderService: widget.shaderService,
          onProgressChanged: widget.onProgressChanged,
          timeAttack: invite.mode == 'timeAttack',
          challengeInvite: invite,
          forcedSeed: invite.seed,
        ),
        reducedMotion: widget.progress.reducedMotion,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final invite = _invite;
    final history = [
      for (final m in widget.progress.challengeHistoryJson)
        ChallengeHistoryEntry.fromJson(m),
    ].whereType<ChallengeHistoryEntry>().toList();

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
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      'Enter challenge code',
                      style: t.h2.copyWith(color: t.ink),
                    ),
                  ),
                ],
              ),
              SizedBox(height: t.space3),
              GlassCard(
                opaque: true,
                padding: EdgeInsets.all(t.space3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const ValueKey('challenge_code_field'),
                      controller: _controller,
                      minLines: 2,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'SPLASHC1:…',
                        labelText: 'Challenge code',
                        suffixIcon: IconButton(
                          tooltip: 'Paste',
                          onPressed: _paste,
                          icon: const Icon(Icons.paste_rounded),
                        ),
                      ),
                      onChanged: (_) => _decode(),
                    ),
                    if (_error != null) ...[
                      SizedBox(height: t.space2),
                      Text(
                        _error!,
                        style: t.caption.copyWith(color: t.coral),
                      ),
                    ],
                    if (invite != null) ...[
                      SizedBox(height: t.space3),
                      Center(
                        child: SizedBox(
                          width: 120,
                          height: 120,
                          child: PrettyQrView.data(
                            data: invite.encode(),
                            decoration: PrettyQrDecoration(
                              shape: PrettyQrSmoothSymbol(color: t.ink),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: t.space2),
                      Text(
                        '${invite.displayName} · ${invite.mode} · '
                        'Lv.${invite.levelIndex} · '
                        '${(invite.accuracy * 100).round()}% · '
                        '${invite.timeSec.toStringAsFixed(1)}s',
                        textAlign: TextAlign.center,
                        style: t.caption.copyWith(color: t.inkSoft),
                      ),
                      SizedBox(height: t.space3),
                      SplashButton(
                        key: const ValueKey('challenge_play'),
                        expanded: true,
                        onPressed: _play,
                        child: const Text('Accept challenge'),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: t.space3),
              Text('Recent challenges', style: t.label.copyWith(color: t.ink)),
              SizedBox(height: t.space2),
              Expanded(
                child: history.isEmpty
                    ? Text(
                        'No challenges yet — clear a stage and tap Challenge.',
                        style: t.caption.copyWith(color: t.inkSoft),
                      )
                    : ListView.separated(
                        itemCount: history.length,
                        separatorBuilder: (_, _) => SizedBox(height: t.space2),
                        itemBuilder: (context, i) {
                          final e = history[i];
                          return GlassCard(
                            opaque: true,
                            padding: EdgeInsets.all(t.space2),
                            child: Text(
                              '${e.invite.displayName} · '
                              '${e.iWon ? 'Won' : 'Lost'} · '
                              'You ${(e.myAccuracy * 100).round()}% / '
                              'Them ${(e.invite.accuracy * 100).round()}%',
                              style: t.caption.copyWith(color: t.ink),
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
