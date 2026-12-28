import 'package:asakim_engine/src/catalog.dart';
import 'package:asakim_engine/src/records.dart';

/// What a business really uses: the catalog, changed by what the person adapted.
class Setup {
  Setup(this.catalog, this.business);

  final Catalog catalog;
  final Business business;

  Json _own(String key) => (business.own[key] as Map?)?.cast<String, dynamic>() ?? const {};

  /// The types of sheet switched on, in the order of the modules.
  late final List<SheetType> sheets = [
    for (final m in business.modules)
      if (type(m) case final SheetType t) t,
  ];

  /// By module key or by sheet key.
  SheetType? type(String key) {
    final sheetKey = catalog.module(key)?.sheet ?? key;
    final own = _own(sheetKey);
    if (own['own'] == true) {
      final put = ((own['hidden'] as List?) ?? const []).cast<String>();
      return SheetType({
        ...own,
        'key': sheetKey,
        'fields': [
          for (final f in jsonList(own['fields']))
            if (!put.contains(f['key'])) f,
        ],
      });
    }
    final base = catalog.sheetTypes.where((t) => t.key == sheetKey).firstOrNull;
    if (base == null) return null;
    final hidden = ((own['hidden'] as List?) ?? const []).cast<String>();
    return SheetType({
      ...base.json,
      for (final k in ['label', 'plural', 'icon', 'title', 'add'])
        if (own[k] != null) k: own[k],
      'fields': [
        for (final f in jsonList(base.json['fields']))
          if (!hidden.contains(f['key'])) f,
        ...jsonList(own['fields']),
      ],
      if (own['stages'] != null) 'stages': own['stages'],
    });
  }

  /// The fields the person added to items or contacts.
  List<FieldDef> extra(String kind) => jsonList(_own(kind)['fields']).map(FieldDef.new).toList();

  /// Fields of the catalog this person put away.
  List<FieldDef> hiddenFields(String sheetKey) {
    final base = catalog.sheetTypes.where((t) => t.key == sheetKey).firstOrNull;
    final hidden = ((_own(sheetKey)['hidden'] as List?) ?? const []).cast<String>();
    return [
      for (final f in base?.fields ?? jsonList(_own(sheetKey)['fields']).map(FieldDef.new))
        if (hidden.contains(f.key)) f,
    ];
  }

  bool has(String module) => business.modules.contains(module);

  /// Items that rentals keep away.
  bool holds(Sheet s) => s.rec.business == business.rec.id && s.closed == null && (type(s.type)?.holds ?? false);

  /// The person's own word for a module.
  Object? label(ModuleDef m) => m.sheet == null ? m.label : (_own(m.sheet!)['plural'] ?? m.label);
}

/// Changes a business record to adapt it. Each function gives the new record and leaves the data alone.
extension Adapt on Business {
  Rec _patch(String key, Json changes) {
    final mine = {...?(own[key] as Map?)?.cast<String, dynamic>(), ...changes}..removeWhere((_, v) => v == null);
    return rec.put({
      'own': {...own, key: mine},
    });
  }

  Json _mine(String key) => (own[key] as Map?)?.cast<String, dynamic>() ?? const {};

  Rec withModule(String module, {required bool on}) => rec.put({
    'modules': on ? {...modules, module}.toList() : modules.where((m) => m != module).toList(),
  });

  Rec withField(String key, Json field) {
    final fields = jsonList(_mine(key)['fields']);
    final at = fields.indexWhere((f) => f['key'] == field['key']);
    final next = {...field, 'own': true};
    return _patch(key, {
      'fields': at < 0 ? [...fields, next] : ([...fields]..[at] = next),
    });
  }

  Rec withoutField(String key, String field) =>
      _patch(key, {'fields': jsonList(_mine(key)['fields']).where((f) => f['key'] != field).toList()});

  Rec withHidden(String key, String field, {required bool hidden}) {
    final h = ((_mine(key)['hidden'] as List?) ?? const []).cast<String>().toSet();
    hidden ? h.add(field) : h.remove(field);
    return _patch(key, {'hidden': h.toList()});
  }

  Rec withStages(String key, List<Json> stages) => _patch(key, {'stages': stages});

  Rec withName(String key, {String? label, String? plural}) => _patch(key, {'label': label, 'plural': plural});

  /// A section made by the person, with its own list, fields and stages.
  Rec withSection({required String name, String icon = 'list', bool bills = false}) {
    final key = 'own_${newId().substring(0, 8)}';
    final added = _patch(key, {
      'own': true,
      'label': name,
      'plural': name,
      'icon': icon,
      'bills': bills,
      'fields': <Json>[
        {'key': 'contact', 'type': 'contact', 'label': catalogContactLabel},
        {'key': 'due', 'type': 'date', 'label': catalogDateLabel},
        if (bills) {'key': 'amount', 'type': 'money', 'label': catalogAmountLabel},
      ],
      'stages': <Json>[
        {'key': 'open', 'label': catalogOpenLabel},
        {'key': 'done', 'label': catalogDoneLabel, 'end': 'done'},
      ],
    });
    return Business(added).withModule(key, on: true);
  }
}

const catalogContactLabel = {'fr': 'Avec qui', 'en': 'With whom'};
const catalogDateLabel = {'fr': 'Date', 'en': 'Date'};
const catalogAmountLabel = {'fr': 'Montant', 'en': 'Amount'};
const catalogOpenLabel = {'fr': 'En cours', 'en': 'In progress'};
const catalogDoneLabel = {'fr': 'Terminé', 'en': 'Done'};
