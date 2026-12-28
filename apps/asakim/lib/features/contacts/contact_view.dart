import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/journal/move_row.dart';
import 'package:asakim/features/sheets/field_editor.dart';
import 'package:asakim/features/sheets/sheet_row.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class ContactViewModel extends LedgerModel {
  ContactViewModel(this.id) : super(locator<LedgerService>());

  final String id;

  Contact? get contact {
    final c = ledger.contact(id);
    return c == null || c.rec.deleted ? null : c;
  }

  Books get books => ledger.notebook.books(contact!.rec.space);
  int get owes => books.debtOf(id);
  int get owed => books.owedTo(id);
  List<Move> get moves => [
    for (final r in books.moves.reversed)
      if (Move(r).contact == id) Move(r),
  ];
  List<Sheet> get sheets => ledger.sheets(open: true).where((s) => s.contact == id).toList();

  /// The fields added in any of this person's businesses, once each.
  List<FieldDef> get extra {
    final seen = <String>{};
    return [
      for (final b in contact!.businesses)
        if (ledger.business(b) != null)
          for (final f in ledger.setup(b).extra('contact'))
            if (seen.add(f.key)) f,
    ];
  }
}

class ContactView extends StackedView<ContactViewModel> {
  const ContactView({required this.id, super.key});

  final String id;

  @override
  ContactViewModel viewModelBuilder(BuildContext context) => ContactViewModel(id);

  Future<void> _remind(BuildContext context, ContactViewModel m) async {
    final t = context.t;
    final c = m.contact!;
    if (c.phone.isEmpty) {
      await editContact(context, contact: c, focusPhone: true);
      return;
    }
    final name = m.ledger.personName;
    final msg = t.remindMessage(c.name, m.ledger.money(m.owes)) + (name.isEmpty ? '' : ' $name');
    final ok = await locator<Device>().whatsApp(c.phone, msg);
    if (!ok && context.mounted) told(context, t.whatsAppFailed);
  }

  @override
  Widget builder(BuildContext context, ContactViewModel m, Widget? child) {
    final t = context.t;
    final c = m.contact;
    if (c == null) return PageBack(title: t.gone, children: [AEmpty(t.goneBody)]);
    final l = m.ledger;
    final moves = m.moves;
    return PageBack(
      title: c.name,
      sub: [if (c.supplier) t.supplier, c.phone].where((x) => x.isNotEmpty).join(' · '),
      actions: [
        if (c.phone.isNotEmpty)
          IconButton(tooltip: t.call, onPressed: () => unawaited(locator<Device>().open('tel:${c.phone.replaceAll(' ', '')}')), icon: const Icon(Icons.phone_outlined, color: Tone.brand)),
        IconButton(tooltip: t.edit, onPressed: () => unawaited(editContact(context, contact: c)), icon: const Icon(Icons.edit_outlined, color: Tone.brand)),
      ],
      bottom: m.owes > 0
          ? AButton(t.gCollect, onTap: () => unawaited(nav.navigateToMoveFormView(drafts: [Draft(type: MoveType.collect, contact: c.rec.id, amount: m.owes)])))
          : m.owed > 0
          ? AButton(t.gPay, onTap: () => unawaited(nav.navigateToMoveFormView(drafts: [Draft(type: MoveType.pay, contact: c.rec.id, amount: m.owed)])))
          : null,
      children: [
        if (m.owes > 0) ...[
          _Big(t.heOwesYou, l.money(m.owes, c.rec.space)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.side),
            child: Align(alignment: Alignment.centerLeft, child: ALink(t.remindWhatsApp, icon: Icons.chat_outlined, onTap: () => unawaited(_remind(context, m)))),
          ),
        ],
        if (m.owed > 0) _Big(t.youOweHim, l.money(m.owed, c.rec.space)),
        if (m.owes == 0 && m.owed == 0) AEmpty(t.nothingBetween),
        if (m.extra.isNotEmpty) ...[
          const SizedBox(height: 16),
          FieldValues(fields: m.extra, values: (c.rec.data['fields'] as Map?)?.cast<String, dynamic>() ?? const {}, space: c.rec.space),
        ],
        if (m.sheets.isNotEmpty) ASection(t.inProgress, children: [for (final s in m.sheets) SheetRow(s, withBusiness: true)]),
        if (moves.isNotEmpty) ASection(t.history, children: [for (final x in moves.take(30)) MoveRow(x, withBusiness: l.all.length > 1)]),
      ],
    );
  }
}

class _Big extends StatelessWidget {
  const _Big(this.label, this.amount);

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Gap.side),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(label, style: Type.small), Text(amount, style: Type.title)],
    ),
  );
}

/// Adds or corrects someone.
Future<void> editContact(BuildContext context, {Contact? contact, bool focusPhone = false}) async {
  final l = ledgerNow;
  var name = contact?.name ?? '';
  var phone = contact?.phone ?? '';
  var supplier = contact?.supplier ?? false;
  final extra = contact == null ? const <FieldDef>[] : ContactViewModel(contact.rec.id).extra;
  final values = {...?(contact?.rec.data['fields'] as Map?)?.cast<String, dynamic>()};
  var missing = false;
  await openPanel<void>(
    context,
    title: contact == null ? context.t.newContact : context.t.edit,
    children: (context) => [
      StatefulBuilder(
        builder: (context, set) {
          final t = context.t;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AField(t.name, error: missing ? t.nameMissing : null, child: AInput(value: name, onChanged: (v) => name = v, autofocus: contact == null)),
              AField(
                t.phone,
                hint: t.phoneHint,
                child: AInput(value: phone, onChanged: (v) => phone = v, type: TextInputType.phone, autofocus: focusPhone),
              ),
              for (final f in extra) FieldEditor(field: f, value: values[f.key], onChanged: (v) => set(() => values[f.key] = v)),
              ASwitch(title: t.isSupplier, on: supplier, onChanged: (v) => set(() => supplier = v)),
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.side, 14, Gap.side, 0),
                child: AButton(
                  t.save,
                  onTap: () async {
                    if (name.trim().isEmpty) return set(() => missing = true);
                    final data = {'name': name.trim(), 'phone': phone.trim(), 'supplier': supplier, if (values.isNotEmpty) 'fields': values};
                    await l.save([contact?.rec.put(data) ?? l.clerk().contact(name, phone: phone, supplier: supplier)]);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ),
              if (contact != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.side, 8, Gap.side, 0),
                  child: ALink(
                    t.delete,
                    danger: true,
                    icon: Icons.delete_outline,
                    onTap: () async {
                      final b = l.notebook.books(contact.rec.space);
                      if (b.debtOf(contact.rec.id) + b.owedTo(contact.rec.id) > 0) {
                        Navigator.pop(context);
                        return told(context, t.contactOwes);
                      }
                      final undo = await l.notebook.delete([contact.rec]);
                      if (!context.mounted) return;
                      told(context, t.deleted, undo);
                      Navigator.pop(context);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class ContactsView extends StatefulWidget {
  const ContactsView({super.key});

  @override
  State<ContactsView> createState() => _ContactsViewState();
}

class _ContactsViewState extends State<ContactsView> {
  String _said = '';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ledgerNow.notebook,
    builder: (context, _) {
      final t = context.t;
      final l = ledgerNow;
      final list = [
        for (final c in l.contacts())
          if (plain('${c.name} ${c.phone}').contains(plain(_said))) c,
      ];
      return PageBack(
        title: t.allContacts,
        bottom: AButton(t.newContact, onTap: () => unawaited(editContact(context))),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 10),
            child: AInput(value: _said, label: t.search, hint: t.searchPerson, onChanged: (v) => setState(() => _said = v)),
          ),
          if (list.isEmpty) AEmpty(_said.isEmpty ? t.contactsEmpty : t.nothingFound),
          for (final c in list)
            ARow(
              title: c.name,
              sub: c.supplier ? t.supplier : c.phone,
              leading: AFace(c.name),
              value: l.books.debtOf(c.rec.id) > 0 ? l.money(l.books.debtOf(c.rec.id)) : null,
              valueSub: l.books.debtOf(c.rec.id) > 0 ? t.owesShort : null,
              onTap: () => unawaited(nav.navigateToContactView(id: c.rec.id)),
            ),
        ],
      );
    },
  );
}
