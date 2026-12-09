import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Flags new hard-coded `Text('...')` literals with letters under screens/widgets.
/// Debug gallery paths are allow-listed.
void main() {
  final textLiteral = RegExp(
    r"""Text\s*\(\s*(?:const\s+)?['\"]([^'\"]*[A-Za-z][^'\"]*)['\"]""",
  );

  const allowPathFragments = [
    'lib/screens/dev/',
    'lib\\screens\\dev\\',
  ];

  /// Known leftovers that are intentionally non-user-facing or pending.
  const allowExact = <String>{
    // none — keep empty; use path allow-list for debug only
  };

  test('no hard-coded Text literals with letters in screens/widgets', () {
    final roots = [
      Directory('lib/screens'),
      Directory('lib/widgets'),
    ];
    final offenders = <String>[];

    for (final root in roots) {
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final path = entity.path.replaceAll('\\', '/');
        if (allowPathFragments.any((a) => path.contains(a.replaceAll('\\', '/')))) {
          continue;
        }
        final lines = entity.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trimLeft().startsWith('//')) continue;
          for (final match in textLiteral.allMatches(line)) {
            final value = match.group(1)!;
            if (allowExact.contains(value)) continue;
            // Skip pure interpolation shells without static letters outside $.
            offenders.add('$path:${i + 1}: Text(\'$value\')');
          }
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason: 'Hard-coded Text literals found:\n${offenders.join('\n')}',
    );
  });
}
