import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';

/// Debug-only gallery of Splash Glass tokens and components.
class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  bool _forceDark = false;
  int _tab = 0;
  bool _switch = true;
  double _slider = 0.55;
  int _stars = 2;

  @override
  Widget build(BuildContext context) {
    assert(kDebugMode, 'Design gallery is debug-only');
    final theme = _forceDark ? AppTheme.buildDark() : AppTheme.buildLight();

    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final t = context.tokens;
          return Scaffold(
            backgroundColor: t.canvas,
            appBar: AppBar(
              title: const Text('Splash Glass Gallery'),
              actions: [
                Row(
                  children: [
                    Text('Dark', style: t.caption),
                    Switch(
                      value: _forceDark,
                      onChanged: (v) => setState(() => _forceDark = v),
                    ),
                  ],
                ),
              ],
            ),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 700;
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(t.space4),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _tokensColumn(t)),
                                SizedBox(width: t.space4),
                                Expanded(child: _componentsColumn(t)),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _tokensColumn(t),
                                SizedBox(height: t.space5),
                                _componentsColumn(t),
                              ],
                            ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tokensColumn(SplashTokens t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Colors'),
        SizedBox(height: t.space3),
        Wrap(
          spacing: t.space2,
          runSpacing: t.space2,
          children: [
            _swatch('canvas', t.canvas, t),
            _swatch('surface', t.surface, t),
            _swatch('ink', t.ink, t),
            _swatch('azure', t.azure, t),
            _swatch('aqua', t.aqua, t),
            _swatch('gold', t.gold, t),
            _swatch('mint', t.mint, t),
            _swatch('coral', t.coral, t),
            _swatch('violet', t.violet, t),
          ],
        ),
        SizedBox(height: t.space4),
        const SectionHeader(title: 'Gradients'),
        SizedBox(height: t.space2),
        _gradBar(t.heroGradient, t),
        SizedBox(height: t.space2),
        _gradBar(t.rewardGradient, t),
        SizedBox(height: t.space2),
        _gradBar(t.dangerGradient, t),
        SizedBox(height: t.space4),
        const SectionHeader(title: 'Type'),
        SizedBox(height: t.space2),
        Text('Display', style: t.display),
        Text('Heading 1', style: t.h1),
        Text('Heading 2', style: t.h2),
        Text('Title', style: t.title),
        Text('Body copy for Splash Glass.', style: t.body),
        Text('Label / Caption 0123456789', style: t.caption),
      ],
    );
  }

  Widget _componentsColumn(SplashTokens t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Buttons'),
        SizedBox(height: t.space3),
        Wrap(
          spacing: t.space2,
          runSpacing: t.space2,
          children: [
            SplashButton(
              onPressed: () {},
              child: const Text('Primary'),
            ),
            SplashButton(
              variant: SplashButtonVariant.secondary,
              onPressed: () {},
              child: const Text('Glass'),
            ),
            SplashButton(
              variant: SplashButtonVariant.danger,
              onPressed: () {},
              child: const Text('Danger'),
            ),
            SplashButton(
              variant: SplashButtonVariant.ghost,
              onPressed: () {},
              child: const Text('Ghost'),
            ),
            SplashButton(
              loading: true,
              onPressed: () {},
              child: const Text('Loading'),
            ),
            SplashIconButton(
              icon: Icons.settings_rounded,
              onPressed: () {},
            ),
          ],
        ),
        SizedBox(height: t.space4),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: 'Glass Card'),
              SizedBox(height: t.space2),
              Text('Frosted surface with soft azure shadow.', style: t.body),
              SizedBox(height: t.space3),
              CurrencyPill(coins: 1280, delta: 25),
              SizedBox(height: t.space3),
              StarRow(stars: _stars),
              TextButton(
                onPressed: () =>
                    setState(() => _stars = _stars >= 3 ? 0 : _stars + 1),
                child: const Text('Cycle stars'),
              ),
              FancyProgressBar(value: _slider),
            ],
          ),
        ),
        SizedBox(height: t.space4),
        SegmentedTabs(
          labels: const ['Stages', 'Arcade', 'Lab'],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        SizedBox(height: t.space3),
        Wrap(
          spacing: t.space2,
          children: const [
            SplashBadge(label: 'NEW'),
            SplashBadge(label: 'LOCKED', kind: SplashBadgeKind.locked),
            SplashBadge(label: 'RARE', kind: SplashBadgeKind.rare),
            SplashBadge(label: 'EPIC', kind: SplashBadgeKind.epic),
            SplashBadge(label: 'LEGEND', kind: SplashBadgeKind.legendary),
          ],
        ),
        SizedBox(height: t.space3),
        SettingTile.switcher(
          title: 'Haptics',
          subtitle: 'Sample switch tile',
          value: _switch,
          onChanged: (v) => setState(() => _switch = v),
        ),
        SettingTile.slider(
          title: 'Volume',
          sliderValue: _slider,
          onSliderChanged: (v) => setState(() => _slider = v),
        ),
        SettingTile.choice(
          title: 'Theme mode',
          choices: const ['System', 'Light', 'Dark'],
          choiceIndex: _forceDark ? 2 : 1,
          onChoiceChanged: (i) => setState(() => _forceDark = i == 2),
        ),
        SizedBox(height: t.space3),
        ShimmerSkeleton(height: 48, width: double.infinity),
        SizedBox(height: t.space4),
        EmptyState(
          title: 'No stages yet',
          body: 'Unlock Chapter 1 to start pouring.',
          actionLabel: 'Got it',
          onAction: () {},
        ),
        SizedBox(height: t.space3),
        SplashButton(
          expanded: true,
          onPressed: () {
            SplashToast.show(
              context,
              title: 'Toast styled',
              description: 'Splash Glass toastification helper',
            );
          },
          child: const Text('Show Toast'),
        ),
        SizedBox(height: t.space2),
        SplashButton(
          variant: SplashButtonVariant.secondary,
          expanded: true,
          onPressed: () {
            showSplashDialog(
              context: context,
              builder: (ctx) => SplashDialog(
                title: 'Sample Dialog',
                actions: [
                  SplashButton(
                    variant: SplashButtonVariant.ghost,
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close'),
                  ),
                ],
                child: Text(
                  'Scale + fade scrim, no playfield blur.',
                  style: ctx.tokens.body,
                ),
              ),
            );
          },
          child: const Text('Show Dialog'),
        ),
        SizedBox(height: t.space2),
        SplashButton(
          variant: SplashButtonVariant.ghost,
          expanded: true,
          onPressed: () {
            showSplashBottomSheet(
              context: context,
              builder: (ctx) => Padding(
                padding: EdgeInsets.all(ctx.tokens.space4),
                child: Text('Bottom sheet content', style: ctx.tokens.body),
              ),
            );
          },
          child: const Text('Show Sheet'),
        ),
      ],
    );
  }

  Widget _swatch(String name, Color color, SplashTokens t) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(t.radiusSm),
            border: Border.all(color: t.line),
            boxShadow: t.shadowColored(t.azureDeep),
          ),
        ),
        SizedBox(height: t.space1),
        Text(name, style: t.caption),
      ],
    );
  }

  Widget _gradBar(Gradient g, SplashTokens t) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        gradient: g,
        borderRadius: BorderRadius.circular(t.radiusSm),
        boxShadow: t.shadowColored(t.azureDeep),
      ),
    );
  }
}
