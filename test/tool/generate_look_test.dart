import 'package:flutter_test/flutter_test.dart';

import '../../tool/generate_look.dart';

const _css = '''
/* --kf-comment: nonsense; */
:root {
  --kf-radius: 0.375rem;
}

:root,
.light {
  --kf-ground: #ffffff;
  --kf-ink: #131a16;
  --kf-line-strong: var(--kf-ink);
  --kf-tint: var(--kf-ground);
  --kf-book-spine: rgb(0 0 0 / 0.2);
  --kf-person-1: #f2b632;
  --kf-cover-fish: #2f6f86;
  --kf-cover-fish-ink: #e2f3f8;
  --ui-bg: var(--kf-ground);
}

.dark {
  --kf-ground: #111714;
}

.kf-admin {
  --kf-ink: #000000;
}

.dark.kf-admin {
  --kf-ground: #000000;
}
''';

const _covers = '''
{
  "words": {"fish": "fish cod"},
  "borrowed": ["fish"],
  "drawings": {
    "fish": {"circles": [[52, 55, 2.5]], "paths": ["M1 2h3"]},
    "pot": {"paths": ["M4 5v6"]}
  }
}
''';

void main() {
  test('a colour becomes a field with a light and a dark value', () {
    final source = writeColorsSource(_css);

    final light = source.substring(
      source.indexOf('static const light'),
      source.indexOf('static const dark'),
    );
    final dark = source.substring(source.indexOf('static const dark'));
    expect(light, contains('ground: Color(0xFFFFFFFF),'));
    expect(light, contains('lineStrong: Color(0xFF131A16),'));
    expect(dark, contains('ground: Color(0xFF111714),'));
    expect(source, contains('final Color lineStrong;'));
  });

  test('a variable that names another is resolved after dark is laid over '
      'light', () {
    final source = writeColorsSource(_css);

    final dark = source.substring(source.indexOf('static const dark'));
    expect(dark, contains('tint: Color(0xFF111714),'));
  });

  test('admin, the covers, books and Nuxt variables are no colours', () {
    final source = writeColorsSource(_css);

    expect(source, isNot(contains('cover')));
    expect(source, isNot(contains('book')));
    expect(source, isNot(contains('uiBg')));
    expect(source, isNot(contains('0xFF000000')));
  });

  const refused = {
    'a colour written another way': '--kf-scrim: rgb(0 0 0 / 0.2);',
    'a variable that resolves to nothing': '--kf-scrim: var(--color-gone-600);',
    'variables that name each other':
        '--kf-scrim: var(--kf-veil); --kf-veil: var(--kf-scrim);',
  };
  for (final MapEntry(key: name, value: declaration) in refused.entries) {
    test('the colours of people are among the colours', () {
      final source = writeColorsSource(_css);

      expect(source, contains('person1: Color(0xFFF2B632),'));
    });

    test('fails on $name, saying which', () {
      final css = _css.replaceFirst('.light {', '.light {\n  $declaration');

      expect(
        () => writeColorsSource(css),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('--kf-scrim'),
          ),
        ),
      );
    });
  }

  test('fails on a colour that only dark has', () {
    final css = _css.replaceFirst('.dark {', '.dark {\n --kf-glow: #000000;');

    expect(
      () => writeColorsSource(css),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('--kf-glow'),
        ),
      ),
    );
  });

  const misplaced = {
    'a rule inside the light one': (
      '.light {',
      '.light {\n  & .x { --kf-scrim: #000000; }',
    ),
    'a rule inside the dark one': (
      '.dark {',
      '.dark {\n  @media print { --kf-scrim: #000000; }',
    ),
    'a colour in another rule': (
      '.kf-admin {',
      '.kf-new {\n  --kf-scrim: #000000;\n}\n\n.kf-admin {',
    ),
    'a colour by name in another rule': (
      ':root {',
      ':root {\n  --kf-scrim: white;',
    ),
    'a colour in a rule inside @media': (
      '.kf-admin {',
      '@media print {\n  .dark {\n    --kf-scrim: rgb(0 0 0);\n  }\n}\n\n'
          '.kf-admin {',
    ),
    'a colour named through another variable': (
      '.kf-admin {',
      '.kf-new {\n  --kf-scrim: var(--kf-ink);\n}\n\n.kf-admin {',
    ),
  };
  for (final MapEntry(key: name, value: (from, to)) in misplaced.entries) {
    test('fails on $name, saying which', () {
      final css = _css.replaceFirst(from, to);

      expect(
        () => writeColorsSource(css),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('--kf-scrim'),
          ),
        ),
      );
    });
  }

  test('sizes in other rules, and colours in the known left-out ones, are '
      'fine', () {
    final css =
        '$_css\n@media (pointer: coarse) {\n  :root {\n'
        '    --kf-control: 2.75rem;\n    --kf-hit: 0px;\n'
        '    --kf-gap: var(--kf-radius);\n  }\n}\n'
        '.kf-night { --kf-ink: #ffffff; }\n'
        '.kf-on-bar { --kf-focus: var(--kf-ink); }\n';

    expect(() => writeColorsSource(css), returnsNormally);
  });

  test('the covers have their words, drawings and colours', () {
    final source = writeCoversSource(_css, _covers);

    expect(source, contains("'fish': 'fish cod',"));
    expect(source, contains("'pot': ("));
    expect(source, contains('(52, 55, 2.5),'));
    expect(source, contains("'M4 5v6',"));
    expect(
      source,
      contains("'fish': (ground: Color(0xFF2F6F86), ink: Color(0xFFE2F3F8)),"),
    );
  });

  test('fails on a cover with no colour in the theme', () {
    final css = _css.replaceFirst('--kf-cover-fish-ink: #e2f3f8;', '');

    expect(
      () => writeCoversSource(css, _covers),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('--kf-cover-fish-ink'),
        ),
      ),
    );
  });

  const turning = {
    'set in dark': ('.dark {', '.dark {\n  --kf-cover-fish: #000000;'),
    'that turns with another variable': (
      '--kf-cover-fish: #2f6f86;',
      '--kf-cover-fish: var(--kf-ground);',
    ),
  };
  for (final MapEntry(key: name, value: (from, to)) in turning.entries) {
    test('fails on a cover colour $name', () {
      expect(
        () => writeCoversSource(_css.replaceFirst(from, to), _covers),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('--kf-cover-fish'),
          ),
        ),
      );
    });
  }
}
