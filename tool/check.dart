// The rules of the project a compiler cannot see: dart run tool/check.dart
import 'dart:convert';
import 'dart:io';

final List<String> wrong = [];

Iterable<File> files(String root, List<String> ends) =>
    Directory(root)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => ends.any(f.path.endsWith))
        .where((f) => !RegExp(r'[\\/](build|node_modules|\.dart_tool|gen)[\\/]').hasMatch(f.path))
        .where((f) => !RegExp(r'app\.(locator|router)\.dart$').hasMatch(f.path));

Map<String, dynamic> json(String path) => (jsonDecode(File(path).readAsStringSync()) as Map).cast();

void main() {
  final code = [
    for (final r in ['apps/asakim/lib', 'packages', 'server/src', 'server/test']) ...files(r, ['.dart', '.ts']),
  ];

  // One file, one reason to change.
  for (final f in code) {
    final n = f.readAsLinesSync().length;
    if (n > 500) wrong.add('${f.path}: $n lines, 500 at most');
  }

  // A trade is data: none of them is named in the code.
  final trades = [
    for (final t in json('packages/asakim_engine/data/catalog.json')['trades'] as List) (t as Map)['key'] as String,
  ].where((k) => k != 'other');
  for (final f in code.where((f) => !f.path.contains('test') && !f.path.endsWith('icons.dart'))) {
    final s = f.readAsStringSync();
    for (final t in trades) {
      if (RegExp("['\"]$t['\"]").hasMatch(s)) wrong.add('${f.path}: names the trade "$t"');
    }
  }

  // Everything is said in French and in English.
  final fr = json('apps/asakim/lib/l10n/app_fr.arb');
  final en = json('apps/asakim/lib/l10n/app_en.arb');
  Set<String> keys(Map<String, dynamic> m) => m.keys.where((k) => !k.startsWith('@')).toSet();
  for (final k in keys(fr).difference(keys(en))) {
    wrong.add('text "$k" is missing in English');
  }
  for (final k in keys(en).difference(keys(fr))) {
    wrong.add('text "$k" is missing in French');
  }
  Set<String> holes(Object? s) => RegExp(r'\{([a-zA-Z]+)[,}]').allMatches('$s').map((m) => m[1]!).toSet();
  for (final k in keys(fr).intersection(keys(en))) {
    if (holes(fr[k]).difference(holes(en[k])).isNotEmpty) {
      wrong.add('text "$k": the two languages do not say the same things');
    }
  }

  // No text is written straight into a screen.
  for (final f in files('apps/asakim/lib', ['.dart'])) {
    for (final m in RegExp(r"Text\('([^'$]*[a-zà-ÿ]{3,}[^'$]*)'").allMatches(f.readAsStringSync())) {
      wrong.add('${f.path}: "${m[1]}" is not in the texts');
    }
  }

  if (wrong.isEmpty) return stdout.writeln('All the rules hold.');
  wrong.forEach(stderr.writeln);
  exitCode = 1;
}
