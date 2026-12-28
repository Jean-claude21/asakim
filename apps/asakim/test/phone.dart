import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/asakim_app.dart';
import 'package:asakim/app/boot.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _dot = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

/// What the app asked the phone to do.
class FakeDevice extends Device {
  FakeDevice();
  final List<String> done = [];

  @override
  Future<String?> picture({required bool camera}) async => _dot;
  @override
  Future<bool> open(String url) async {
    done.add(url);
    return true;
  }

  @override
  Future<void> shareFile(String name, String text, String mime) async => done.add(text);
  @override
  Future<void> shareText(String text) async => done.add(text);
}

/// A phone in someone's hand: a small screen, no network unless one is given.
class Phone {
  Phone(this.tester, {this.width = 360, this.text = 1, this.lang = 'fr'});

  final WidgetTester tester;
  final double width;
  final double text;
  final String lang;
  final MemoryStorage storage = MemoryStorage();
  final FakeDevice device = FakeDevice();
  DateTime now = DateTime(2026, 12, 14, 9);
  static bool _fonts = false;

  Future<void> open({http.Client? client}) async {
    await tester.runAsync(() async {
      if (!_fonts) {
        _fonts = true;
        final icons = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        for (final (family, bytes) in [
          ('packages/asakim_ui/Manrope', File('../../packages/asakim_ui/fonts/Manrope.ttf')),
          ('Manrope', File('../../packages/asakim_ui/fonts/Manrope.ttf')),
          ('packages/asakim_ui/Signs', File('../../packages/asakim_ui/fonts/Signs-Bold.ttf')),
          ('MaterialIcons', icons),
        ]) {
          if (bytes.existsSync()) {
            await (FontLoader(family)..addFont(bytes.readAsBytes().then(ByteData.sublistView))).load();
          }
        }
      }
      await locator.reset();
      await boot(
        storage: storage,
        api: Api('https://test', client: client ?? MockClient((_) async => throw const SocketException('no network'))),
        safe: MemorySafe(),
        device: device,
        catalog: Catalog(
          (jsonDecode(File('../../packages/asakim_engine/data/catalog.json').readAsStringSync()) as Map).cast(),
        ),
        now: () => now,
      );
    });
    tester.view
      ..physicalSize = Size(width * 2, 740 * 2)
      ..devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.platformDispatcher.localesTestValue = [Locale(lang)];
    tester.platformDispatcher.localeTestValue = Locale(lang);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(RepaintBoundary(key: const Key('phone'), child: AsakimApp(key: UniqueKey())));
    await settle();
  }

  LedgerService get ledger => locator<LedgerService>();

  Future<void> settle() async {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Finder _found(String what) {
    final exact = find.text(what);
    return exact.evaluate().isNotEmpty ? exact : find.textContaining(what);
  }

  /// Brings something on screen the way a thumb does, then touches it.
  Future<void> tap(String what, {bool last = false}) async {
    var f = _found(what);
    if (f.hitTestable().evaluate().isEmpty) await scrollTo(what);
    f = _found(what).hitTestable();
    if (f.evaluate().isEmpty) await shot('fail-${what.replaceAll(RegExp('[^A-Za-z0-9]'), '')}');
    expect(f, findsWidgets, reason: 'nothing to touch: $what');
    await tester.tap(last ? f.last : f.first);
    await settle();
  }

  Future<void> scrollTo(String what) async {
    for (final way in [-300.0, 300.0]) {
      for (var i = 0; i < 12 && _found(what).hitTestable().evaluate().isEmpty; i++) {
        final lists = find.byType(Scrollable).hitTestable();
        if (lists.evaluate().isEmpty) return;
        final vertical = lists.evaluate().where((e) => (e.widget as Scrollable).axisDirection == AxisDirection.down).lastOrNull;
        if (vertical == null) return;
        await tester.drag(find.byWidget(vertical.widget).last, Offset(0, way), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 300));
      }
      if (_found(what).hitTestable().evaluate().isNotEmpty) return;
    }
  }

  /// Writes in the field that carries this label.
  Future<void> write(String label, String text) async {
    Finder field() => find.descendant(
      of: find.ancestor(of: _found(label).first, matching: find.byType(AField)).first,
      matching: find.byType(EditableText),
    );
    if (_found(label).evaluate().isEmpty || field().hitTestable().evaluate().isEmpty) await scrollTo(label);
    await tester.enterText(field().first, text);
    await settle();
  }

  Future<void> say(String sentence) async {
    await tester.enterText(find.byType(EditableText).hitTestable().first, sentence);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle();
  }

  Future<void> icon(String tooltip) async {
    if (find.byTooltip(tooltip).hitTestable().evaluate().isEmpty) await shot('fail-icon');
    await tester.tap(find.byTooltip(tooltip).hitTestable().first);
    await settle();
  }

  Future<void> back() async {
    await tester.binding.handlePopRoute();
    await settle();
  }

  void sees(String what) => expect(_found(what), findsWidgets, reason: 'not on screen: $what');
  void seesNot(String what) => expect(find.textContaining(what), findsNothing, reason: 'should not be on screen: $what');

  /// Keeps a picture to look at when SHOTS is set.
  Future<void> shot(String name) async {
    final dir = Platform.environment['SHOTS'];
    if (dir == null) return;
    final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('phone')));
    await tester.runAsync(() async {
      final im = await box.toImage(pixelRatio: 1.5);
      final data = await im.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  }
}
