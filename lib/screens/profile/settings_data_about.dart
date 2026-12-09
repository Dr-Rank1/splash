import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n_ext.dart';
import '../../live/live_services.dart';
import '../../models/game_models.dart';
import '../../services/app_links.dart';
import '../../services/progress_codec.dart';
import '../../services/sound_service.dart';
import '../../ui/ui.dart';
import '../../widgets/cloud_backup_card.dart';
import '../../widgets/perf_overlay.dart';
import '../dev/design_gallery_screen.dart';
import 'settings_scroll.dart';

/// Export / import / reset / privacy tiles.
class DataPrivacySettingsPanel extends StatelessWidget {
  const DataPrivacySettingsPanel({
    super.key,
    required this.progress,
    required this.onChanged,
    required this.onResetStats,
    required this.soundService,
    this.onRestorePurchases,
    this.liveServices,
  });

  final PlayerProgress progress;
  final ValueChanged<PlayerProgress> onChanged;
  final Future<void> Function() onResetStats;
  final SoundService soundService;
  final Future<void> Function()? onRestorePurchases;
  final LiveServices? liveServices;

  Future<void> _export(BuildContext context) async {
    final l10n = context.l10n;
    final json = ProgressCodec.encode(progress);
    final bytes = utf8.encode(json);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              Uint8List.fromList(bytes),
              mimeType: 'application/json',
              name: 'splash_progress.json',
            ),
          ],
          text: 'Splash! progress backup',
        ),
      );
      if (context.mounted) {
        SplashToast.show(context, title: l10n.exportSuccess);
      }
    } catch (_) {
      if (context.mounted) {
        SplashToast.show(context, title: l10n.importFailed);
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    final l10n = context.l10n;
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return;
    String? raw;
    try {
      raw = utf8.decode(await file.readAsBytes());
    } catch (_) {
      raw = null;
    }
    if (raw == null) {
      if (context.mounted) {
        SplashToast.show(context, title: l10n.importFailed);
      }
      return;
    }
    final incoming = ProgressCodec.tryDecode(raw);
    if (incoming == null) {
      if (context.mounted) {
        SplashToast.show(context, title: l10n.importFailed);
      }
      return;
    }
    if (!context.mounted) return;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.importMergeTitle),
        content: Text(l10n.importMergeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'merge'),
            child: Text(l10n.importMerge),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, 'replace'),
            child: Text(l10n.importReplace),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    final next = choice == 'merge'
        ? ProgressCodec.merge(progress, incoming)
        : incoming;
    soundService.playUiTap();
    onChanged(next);
    SplashToast.show(context, title: l10n.importSuccess);
  }

  Future<void> _reset(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            final matches = controller.text.trim() == 'RESET';
            return AlertDialog(
              title: Text(l10n.resetTypeConfirmTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.resetTypeConfirmBody),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    decoration: InputDecoration(hintText: l10n.resetTypeHint),
                    onChanged: (_) => setLocal(() {}),
                    autofocus: true,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: matches ? () => Navigator.pop(ctx, true) : null,
                  child: Text(l10n.reset),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
    if (ok == true) await onResetStats();
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final live = liveServices;
    final user = live?.auth.currentUser;
    return SettingsScrollList(
      children: [
        if (live != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CloudBackupCard(
              progress: progress,
              live: live,
              onProgressChanged: onChanged,
            ),
          ),
          if (user != null)
            SettingTile.action(
              title: l10n.cloudBackupSignedIn,
              subtitle: user.isGoogleLinked
                  ? l10n.cloudBackupSignedInHint
                  : l10n.cloudBackupLinkGoogle,
              onTap: () async {
                soundService.playUiTap();
                if (!user.isGoogleLinked) {
                  await live.auth.linkGoogle();
                }
                await live.sync.pullAndMerge(progress);
              },
            ),
          if (user != null)
            SettingTile.action(
              title: l10n.cloudBackupSignOut,
              subtitle: user.uid,
              onTap: () async {
                soundService.playUiTap();
                await live.auth.signOut();
                onChanged(progress);
              },
            ),
          SettingTile.action(
            title: l10n.leaderboards,
            subtitle: l10n.leaderboardsHint,
            onTap: () async {
              soundService.playUiTap();
              if (!live.leaderboards.isSignedIn) {
                await live.leaderboards.signIn();
              }
              await live.leaderboards.syncFromProgress(progress);
              await live.leaderboards.showLeaderboards();
            },
          ),
        ],
        SettingTile.action(
          title: l10n.exportProgress,
          subtitle: l10n.exportProgressHint,
          onTap: () => _export(context),
        ),
        SettingTile.action(
          title: l10n.importProgress,
          subtitle: l10n.importProgressHint,
          onTap: () => _import(context),
        ),
        SettingTile.action(
          title: l10n.resetStats,
          subtitle: l10n.resetTypeConfirmBody,
          onTap: () => _reset(context),
        ),
        SettingTile.switcher(
          title: l10n.analyticsConsent,
          subtitle: l10n.analyticsConsentHint,
          value: progress.analyticsConsent,
          onChanged: (v) => onChanged(progress.copyWith(analyticsConsent: v)),
        ),
        SettingTile.action(
          title: 'Ad personalization (UMP)',
          subtitle: progress.umpConsentStatus == 'unknown'
              ? 'Consent form placeholder — wire Google UMP next'
              : 'Status: ${progress.umpConsentStatus}',
          onTap: () {
            // Placeholder for UMP consent form. Marks as obtained locally.
            soundService.playUiTap();
            onChanged(progress.copyWith(umpConsentStatus: 'obtained'));
            SplashToast.show(
              context,
              title: 'Privacy preference saved (placeholder)',
            );
          },
        ),
        if (onRestorePurchases != null)
          SettingTile.action(
            title: 'Restore purchases',
            subtitle: 'Reload Remove Ads / Starter Pack entitlements',
            onTap: () async {
              soundService.playUiTap();
              await onRestorePurchases!();
              if (context.mounted) {
                SplashToast.show(context, title: 'Purchases restored');
              }
            },
          ),
        SettingTile.action(
          title: l10n.privacyPolicy,
          subtitle: l10n.privacyPolicyHint,
          onTap: () => _open(AppLinks.privacyPolicy),
        ),
        SettingTile.action(
          title: l10n.supportLink,
          subtitle: l10n.supportLinkHint,
          onTap: () => _open(AppLinks.support),
        ),
      ],
    );
  }
}

/// Version, licenses, credits, debug gallery.
class AboutSettingsPanel extends StatefulWidget {
  const AboutSettingsPanel({super.key, required this.soundService});

  final SoundService soundService;

  @override
  State<AboutSettingsPanel> createState() => _AboutSettingsPanelState();
}

class _AboutSettingsPanelState extends State<AboutSettingsPanel> {
  PackageInfo? _info;
  int _taps = 0;
  DateTime? _lastTap;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _info = info);
    });
  }

  void _onVersionTap() {
    final now = DateTime.now();
    if (_lastTap == null ||
        now.difference(_lastTap!) > const Duration(seconds: 2)) {
      _taps = 0;
    }
    _lastTap = now;
    _taps++;
    if (_taps >= 5) {
      _taps = 0;
      widget.soundService.playUiTap();
      PerfDebugGate.enabled = !PerfDebugGate.enabled;
      final l10n = context.l10n;
      SplashToast.show(
        context,
        title: PerfDebugGate.enabled
            ? l10n.perfOverlayUnlocked
            : l10n.perfOverlayLocked,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final version = _info?.version ?? '1.1.0';
    final build = _info?.buildNumber ?? '2';
    return SettingsScrollList(
      children: [
        SettingTile.action(
          title: l10n.versionLabel(version),
          subtitle: l10n.aboutBuild(build),
          onTap: _onVersionTap,
          trailing: const SizedBox.shrink(),
        ),
        SettingTile.action(
          title: l10n.aboutLicenses,
          subtitle: l10n.aboutLicensesHint,
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Splash!',
            applicationVersion: '$version+$build',
          ),
        ),
        SettingTile.action(
          title: l10n.aboutCredits,
          subtitle: l10n.aboutCreditsHint,
          onTap: () {
            showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(l10n.aboutCredits),
                content: Text(l10n.aboutCreditsBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l10n.cancel),
                  ),
                ],
              ),
            );
          },
        ),
        if (kDebugMode)
          SettingTile.action(
            title: 'Design Gallery',
            subtitle: 'Debug only',
            onTap: () {
              widget.soundService.playUiTap();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DesignGalleryScreen(),
                ),
              );
            },
          ),
      ],
    );
  }
}
