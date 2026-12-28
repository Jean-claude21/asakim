import 'dart:convert';

import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:stacked/stacked.dart';

/// The ledger as the screens need it. It reads and writes; the engine computes.
class LedgerService with ListenableServiceMixin {
  LedgerService(this.notebook, this.catalog, {DateTime Function()? now}) : now = now ?? DateTime.now {
    notebook.addListener(notifyListeners);
  }

  final Notebook notebook;
  final Catalog catalog;
  final DateTime Function() now;

  Day get today => dayOf(now());

  // -- settings ---------------------------------------------------------------------------------

  /// The language of the phone until the person picks one.
  String get lang =>
      notebook.storage.meta('lang') ??
      (WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'fr' ? 'fr' : 'en');

  Future<void> setLang(String v) async {
    await notebook.storage.setMeta('lang', v);
    notifyListeners();
  }

  String get personName => notebook.settings['name'] as String? ?? '';
  Currency currencyOf([String? space]) {
    final own = space == null || space == notebook.space
        ? notebook.settings
        : (notebook.find('settings-$space')?.data ?? const <String, dynamic>{});
    return catalog.currency(own['currency'] as String?);
  }

  Currency get currency => currencyOf();

  /// Another currency keeps the figures as they are written: 500 F becomes 500 GH₵.
  Future<void> setCurrency(Currency to) async {
    final from = currency;
    final changed = <Rec>[];
    if (from.unit != to.unit) {
      final own = _businessesOfMine();
      for (final r in notebook.everything) {
        if (r.space != notebook.space || r.deleted || r.kind == Kind.settings) continue;
        final fields = switch (r.kind) {
          Kind.sheet when r.business != null && notebook.find(r.business) != null => setup(r.business!).type(Sheet(r).type)?.fields,
          Kind.item || Kind.contact => [for (final b in own) ...setup(b).extra(r.kind)],
          _ => null,
        };
        final next = rescaled(r, from.unit, to.unit, fields: fields ?? const []);
        if (jsonEncode(next.data) != jsonEncode(r.data)) changed.add(next);
      }
    }
    await notebook.save([...changed, notebook.settingsWith({'currency': to.code})]);
  }

  List<String> _businessesOfMine() => [for (final r in notebook.of(Kind.business)) r.id];
  String text(Object? v) => tr(v, lang);
  String money(int v, [String? space]) => currencyOf(space).format(v);

  // -- reading ----------------------------------------------------------------------------------

  List<Business> _businesses(String space) =>
      notebook.of(Kind.business, space: space).map(Business.new).where((b) => !b.archived).toList()
        ..sort((a, b) => _rank(a).compareTo(_rank(b)));

  static String _rank(Business b) => '${b.rec.data['order'] ?? 5000}'.padLeft(6, '0') + (b.rec.data['since'] as String? ?? '') + b.name;

  List<Business> get mine => _businesses(notebook.space);
  List<Business> get shared => [for (final s in notebook.shared) ..._businesses(s.id)];
  List<Business> get all => [...mine, ...shared];
  List<Business> get archived => notebook.of(Kind.business).map(Business.new).where((b) => b.archived).toList();

  /// Shared businesses are only a part of someone's life: a seller has nothing else on screen.
  bool get onlySells => mine.isEmpty && shared.isNotEmpty && shared.every((b) => isSeller(b.rec.id));

  Business? business(String? id) {
    final r = notebook.find(id);
    return r == null || r.kind != Kind.business ? null : Business(r);
  }

  String spaceOf(String? businessId) => notebook.find(businessId)?.space ?? notebook.space;
  bool isMine(String? businessId) => spaceOf(businessId) == notebook.space;
  bool isSeller(String? businessId) => notebook.sharedSpace(spaceOf(businessId))?.seller ?? false;

  Setup setup(String businessId) => Setup(catalog, Business(notebook.find(businessId)!));
  Books get books => notebook.books();
  Books booksOf(String? businessId) => notebook.books(spaceOf(businessId));

  List<Item> items(String businessId) =>
      notebook.of(Kind.item, space: spaceOf(businessId), business: businessId).map(Item.new).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Item? item(String? id) {
    final r = notebook.find(id);
    return r == null || r.kind != Kind.item ? null : Item(r);
  }

  /// Known people, those of the business first.
  List<Contact> contacts({String? business, bool? supplier}) {
    final l = notebook
        .of(Kind.contact, space: spaceOf(business))
        .map(Contact.new)
        .where((c) => supplier == null || c.supplier == supplier)
        .toList();
    int near(Contact c) => business != null && c.businesses.contains(business) ? 0 : 1;
    return l..sort((a, b) {
      final n = near(a) - near(b);
      return n != 0 ? n : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  }

  Contact? contact(String? id) {
    final r = notebook.find(id);
    return r == null || r.kind != Kind.contact ? null : Contact(r);
  }

  List<CashBox> boxes([String? business]) =>
      notebook.of(Kind.box, space: spaceOf(business)).map(CashBox.new).toList()
        ..sort((a, b) => (a.rec.data['order'] as int? ?? 0).compareTo(b.rec.data['order'] as int? ?? 0));

  CashBox? box(String? id) {
    final r = notebook.find(id);
    return r == null || r.kind != Kind.box ? null : CashBox(r);
  }

  List<Sheet> sheets({String? business, String? type, bool? open}) {
    final l = [
      for (final r in notebook.everything)
        if (!r.deleted && r.kind == Kind.sheet)
          if ((business == null || r.business == business) &&
              (type == null || r.data['type'] == type) &&
              (open == null || (r.data['closed'] == null) == open) &&
              this.business(r.business)?.archived == false)
            Sheet(r),
    ];
    final late = open == false;
    return l..sort((a, b) {
      final x = a.due ?? '9999';
      final y = b.due ?? '9999';
      final c = late ? b.rec.updatedAt.compareTo(a.rec.updatedAt) : x.compareTo(y);
      return c != 0 ? c : a.title.compareTo(b.title);
    });
  }

  SheetType? typeOf(Sheet s) => s.rec.business == null || business(s.rec.business) == null
      ? null
      : setup(s.rec.business!).type(s.type);

  /// Open sheets with a date, in every business.
  List<Sheet> agenda() => [
    for (final s in sheets(open: true))
      if (s.due != null && (typeOf(s)?.stages.isNotEmpty ?? false)) s,
  ];

  /// What waits today, late ones first.
  List<Sheet> dueToday() => agenda().where((s) => s.due!.compareTo(today) <= 0).toList();

  List<Rec> notesOn(String id) => notebook.everything
      .where((r) => !r.deleted && r.kind == Kind.note && r.data['on'] == id)
      .toList()
    ..sort((a, b) => ((b.data['at'] as int?) ?? 0).compareTo((a.data['at'] as int?) ?? 0));

  Advisor get advisor => Advisor(
    books,
    catalog,
    today,
    businesses: mine,
    items: notebook.of(Kind.item).map(Item.new).toList(),
  );

  Set<String> get refused => ((notebook.settings['refused'] as List?) ?? const []).cast<String>().toSet();
  Future<void> refuse(String business, String module) =>
      notebook.setSettings({'refused': [...refused, '$business:$module']});

  Hearing hearing({String? current}) => Hearing(
    catalog: catalog,
    currency: currency,
    today: today,
    businesses: all,
    items: notebook.everything.where((r) => !r.deleted && r.kind == Kind.item).map(Item.new).toList(),
    contacts: notebook.everything.where((r) => !r.deleted && r.kind == Kind.contact).map(Contact.new).toList(),
    boxes: boxes(current),
    current: current ?? (all.length == 1 ? all.first.rec.id : null),
    iOwe: {for (final d in books.iOwe) ?d.contact},
  );

  // -- writing ----------------------------------------------------------------------------------

  Clerk clerk([String? businessId]) => Clerk(
    space: spaceOf(businessId),
    today: today,
    find: notebook.find,
    author: isMine(businessId) ? null : personName,
  );

  Future<Undo> save(List<Rec> recs) => notebook.save(recs);
  Future<void> undo(Undo u) => notebook.undo(u);

  /// The boxes everyone starts with.
  Future<void> ensureBoxes() async {
    if (boxes().isNotEmpty) return;
    var n = 0;
    await save([
      for (final b in catalog.boxes)
        if (b['later'] != true)
          clerk().box(text(b['label']), b['icon'] as String, 0).put({'order': n++}),
    ]);
  }
}

/// A viewmodel that follows the ledger.
abstract class LedgerModel extends ReactiveViewModel {
  LedgerModel(this.ledger);

  final LedgerService ledger;

  @override
  List<ListenableServiceMixin> get listenableServices => [ledger];
}
