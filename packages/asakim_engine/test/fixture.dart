import 'dart:convert';
import 'dart:io';

import 'package:asakim_engine/asakim_engine.dart';

Catalog loadCatalog() {
  final f = File('data/catalog.json');
  return Catalog((jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>());
}

/// A small ledger to write tests with.
class Ledger {
  final List<Rec> recs = [];
  int _n = 0;

  Rec add(String kind, String id, Map<String, dynamic> data, {String? business}) {
    final r = Rec(id: id, kind: kind, space: 's', business: business, data: data);
    recs.add(r);
    return r;
  }

  Rec move(String type, String business, String day, Map<String, dynamic> data) =>
      add(Kind.move, 'm${_n.toString().padLeft(5, '0')}', {'type': type, 'day': day, 'at': _n++, ...data}, business: business);

  Books get books => Books(recs);
}
