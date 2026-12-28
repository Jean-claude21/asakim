import 'dart:math';

import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double ratio(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (max(x, y) + .05) / (min(x, y) + .05);
}

void main() {
  test('every text pair is readable in the sun', () {
    for (final (name, front, back) in [
      ('text', Tone.text, Tone.paper),
      ('soft', Tone.soft, Tone.paper),
      ('soft on muted', Tone.soft, Tone.muted),
      ('brand', Tone.brand, Tone.paper),
      ('brand on tint', Tone.brand, Tone.brandTint),
      ('button', Tone.paper, Tone.brand),
      ('disabled button', Tone.paper, Tone.soft),
      ('bad', Tone.bad, Tone.paper),
      ('notice', Tone.onNotice, Tone.notice),
      ('brand on notice', Tone.brand, Tone.notice),
    ]) {
      expect(ratio(front, back), greaterThanOrEqualTo(4.5), reason: name);
    }
  });
}
