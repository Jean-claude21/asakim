const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'î': 'i', 'ï': 'i', 'í': 'i', 'ô': 'o', 'ö': 'o', 'ó': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u',
  'ñ': 'n', 'œ': 'oe', 'æ': 'ae', '’': "'",
};

/// Lower case, no accents: the form used to compare words.
String plain(String s) => s.toLowerCase().split('').map((c) => _accents[c] ?? c).join();

/// The words of [s], in their plain form.
List<String> words(String s) =>
    plain(s).split(RegExp('[^a-z0-9]+')).where((w) => w.isNotEmpty).toList();

String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Whether two plain words are the same one, plural or not, shortened or not.
bool sameWord(String a, String b) {
  if (a == b) return true;
  String stem(String w) => w.length > 3 && (w.endsWith('s') || w.endsWith('x')) ? w.substring(0, w.length - 1) : w;
  final x = stem(a);
  final y = stem(b);
  if (x == y) return true;
  return x.length > 4 && y.length > 4 && (x.startsWith(y) || y.startsWith(x));
}
