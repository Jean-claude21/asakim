import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/fields/box_field.dart';
import 'package:asakim/core/fields/items_field.dart';
import 'package:asakim/core/fields/person_field.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/log/gestures.dart';
import 'package:asakim/features/log/move_form_viewmodel.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class MoveFormView extends StackedView<MoveFormViewModel> {
  const MoveFormView({required this.drafts, this.heard = false, super.key});

  final List<Draft> drafts;

  /// Filled from a sentence, a voice or a receipt: the person checks.
  final bool heard;

  @override
  MoveFormViewModel viewModelBuilder(BuildContext context) => MoveFormViewModel(drafts);

  Future<void> _save(BuildContext context, MoveFormViewModel m) async {
    final said = doneText(context, m);
    final undo = await m.commit();
    if (undo == null || !context.mounted) return;
    told(context, said, undo);
    if (m.last) {
      Navigator.pop(context, true);
    } else {
      m.next();
    }
  }

  @override
  Widget builder(BuildContext context, MoveFormViewModel m, Widget? child) {
    final t = context.t;
    final d = m.d;
    return PageBack(
      key: ValueKey(m.at),
      title: d.order ? t.gOrder : gestureTitle(t, d.type),
      sub: m.drafts.length > 1
          ? t.gestureOf(m.at + 1, m.drafts.length)
          : heard
          ? [if (m.alsoHeard.isNotEmpty) m.alsoHeard, t.checkThis].join(' · ')
          : (!m.asksBusiness ? m.ledger.business(d.business)?.name : null),
      actions: [
        if (!m.last) TextButton(onPressed: m.next, child: Text(t.skip)),
      ],
      bottom: AButton(
        d.type == MoveType.make || d.type == MoveType.countItem || d.type == MoveType.countBox || d.amount == 0
            ? (m.editing ? t.saveChanges : t.write)
            : m.editing
            ? t.saveAmount(m.ledger.money(d.amount, m.ledger.spaceOf(d.business)))
            : t.writeAmount(m.ledger.money(d.amount, m.ledger.spaceOf(d.business))),
        busy: m.isBusy,
        onTap: () => unawaited(_save(context, m)),
      ),
      children: [
        if (m.asksBusiness && !m.sharing)
          AField(
            t.whichBusiness,
            error: m.missing.contains(Missing.business) ? t.needBusiness : null,
            child: AChips(
              children: [
                for (final b in m.choices)
                  AChip(b.name, icon: iconOf(b.icon), on: b.rec.id == d.business, onTap: () => m.pickBusiness(b.rec.id)),
              ],
            ),
          ),
        ..._body(context, m),
        if (m.warnings.contains(Warn.stock)) _Warning(t.warnStock),
        if (m.warnings.contains(Warn.cash)) _Warning(t.warnCash(m.ledger.money(m.ledger.booksOf(d.business).box(d.box ?? '')))),
        ..._more(context, m),
      ],
    );
  }

  List<Widget> _body(BuildContext context, MoveFormViewModel m) {
    final t = context.t;
    final d = m.d;
    final cur = m.ledger.currencyOf(m.ledger.spaceOf(d.business));
    final noItem = m.missing.contains(Missing.item) ? t.needItem : null;
    Widget amount(String label, {String? hint, bool focus = false}) => AField(
      label,
      hint: hint,
      error: m.missing.contains(Missing.amount) ? t.needAmount : null,
      child: AMoneyInput(value: d.amount, currency: cur, onChanged: m.setAmount, autofocus: focus, label: label),
    );
    Widget who(String label, {bool supplier = false, List<String> first = const [], String? hint}) => AField(
      label,
      hint: hint,
      error: m.missing.contains(Missing.who) ? t.needWho : null,
      child: PersonField(
        contact: d.contact,
        fresh: d.newContact,
        business: d.business,
        supplier: supplier,
        first: first,
        onChanged: (id, name) => m.set((d) => d
          ..contact = id
          ..newContact = name),
      ),
    );
    Widget box(String label) =>
        AField(label, child: BoxField(value: d.box, business: d.business, onChanged: (v) => m.set((d) => d.box = v)));
    Widget items(String label, {bool many = true, bool quantities = true}) => d.business == null
        ? const SizedBox.shrink()
        : AField(
            label,
            error: noItem,
            child: ItemsField(
              items: m.items,
              lines: d.lines,
              fresh: d.newItem,
              freshQty: d.newQty,
              many: many,
              quantities: quantities,
              price: m.priceOf,
              hint: context.own(m.ledger.catalog.trade(m.ledger.business(d.business)?.trade).itemExample),
              onChanged: m.setLines,
              onFresh: d.type == MoveType.countItem || m.seller ? null : m.setFresh,
            ),
          );

    switch (d.type) {
      case MoveType.sell when d.order:
        return [
          AField(
            context.own(m.ledger.setup(d.business!).type('order')?.titleLabel),
            error: m.missing.contains(Missing.order) ? t.needTitle : null,
            child: AInput(value: d.label, onChanged: (v) => m.set((d) => d.label = v)),
          ),
          who(t.forWhom),
          amount(t.agreedPrice),
          AField(
            t.advanceNow,
            child: AMoneyInput(value: d.paid ?? 0, currency: cur, onChanged: (v) => m.set((d) => d.paid = v)),
          ),
          AField(t.dueOn, child: DayField(value: d.due, quick: const [1, 7], onChanged: (v) => m.set((d) => d.due = v))),
        ];
      case MoveType.sell:
        return [
          items(t.whatSold),
          amount(t.total),
          _Paid(m, all: t.paid, part: t.paidPart, later: t.onCredit),
          if (m.way != PayWay.all) who(t.whoOwes),
        ];
      case MoveType.buy:
        final stock = m.items.isNotEmpty || (m.ledger.business(d.business)?.has('stock') ?? false);
        final makes = m.ledger.business(d.business)?.has('making') ?? false;
        return [
          if (makes || !stock)
            AField(
              t.whatFor,
              child: AChips(
                children: [
                  AChip(t.forStock, on: d.use != 'supply', onTap: () => m.set((d) => d.use = null)),
                  AChip(
                    t.forMaking,
                    on: d.use == 'supply',
                    onTap: () => m.set((d) => d
                      ..use = 'supply'
                      ..lines = []
                      ..newItem = null),
                  ),
                ],
              ),
            ),
          if (d.use == 'supply')
            AField(t.whatBought, child: AInput(value: d.label, hint: t.whatBoughtHint, onChanged: (v) => m.set((d) => d.label = v)))
          else
            items(t.whatBought),
          amount(t.totalPaid),
          _Paid(m, all: t.paid, part: t.paidPart, later: t.payLater),
          if (m.way != PayWay.all) who(t.toWhomOwe, supplier: true),
        ];
      case MoveType.make:
        return [
          items(t.whatMade),
          amountOptional(m, t.madeCost, t.madeCostHint, cur),
        ];
      case MoveType.expense:
        return [
          if (m.canShare)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ASwitch(title: t.shareExpense, sub: t.shareExpenseHint, on: m.sharing, onChanged: m.setSharing),
            ),
          amount(t.howMuch),
          AField(
            t.whatExpense,
            child: AChips(
              children: [
                for (final c in m.ledger.catalog.expenses)
                  AChip(context.own(c.label), icon: iconOf(c.icon), on: d.category == c.key, onTap: () => m.set((d) => d.category = c.key)),
              ],
            ),
          ),
          if (m.sharing)
            AField(
              t.sharedBetween,
              error: m.missing.contains(Missing.business) ? t.needBusiness : null,
              child: AChips(
                children: [
                  for (final b in m.ledger.mine)
                    AChip(
                      m.parts.containsKey(b.rec.id) ? '${b.name} · ${m.ledger.money(m.parts[b.rec.id]!)}' : b.name,
                      on: m.parts.containsKey(b.rec.id),
                      onTap: () => m.togglePart(b.rec.id),
                    ),
                ],
              ),
            ),
          _Paid(m, all: t.paid, part: t.paidPart, later: t.payLater),
          if (m.way != PayWay.all) who(t.toWhomOwe, supplier: true),
        ];
      case MoveType.collect:
        final owes = m.ledger.booksOf(d.business).owedToMe;
        return [
          if (d.sheet == null)
            who(
              t.whoPays,
              first: [for (final x in owes) ?x.contact],
              hint: d.contact != null && m.ledger.booksOf(d.business).debtOf(d.contact!) > 0
                  ? t.owesYou(m.ledger.money(m.ledger.booksOf(d.business).debtOf(d.contact!)))
                  : null,
            ),
          amount(t.howMuch),
          box(t.whereGoes),
        ];
      case MoveType.pay:
        return [
          who(
            t.whoPaid,
            supplier: true,
            first: [for (final x in m.ledger.books.iOwe) ?x.contact],
            hint: d.contact != null && m.ledger.books.owedTo(d.contact!) > 0
                ? t.youOwe(m.ledger.money(m.ledger.books.owedTo(d.contact!)))
                : null,
          ),
          amount(t.howMuch),
          box(t.whereFrom),
        ];
      case MoveType.draw:
        return [
          amount(t.howMuch, focus: !m.editing),
          AField(
            t.whatForMe,
            child: AChips(
              children: [
                for (final c in m.ledger.catalog.draws)
                  AChip(context.own(c.label), icon: iconOf(c.icon), on: d.category == c.key, onTap: () => m.set((d) => d.category = c.key)),
              ],
            ),
          ),
          box(t.whereFrom),
        ];
      case MoveType.put:
        return [amount(t.howMuch, focus: !m.editing), box(t.whereGoes)];
      case MoveType.transfer:
        final several = m.ledger.mine.length > 1;
        return [
          amount(t.howMuch),
          box(t.whereFrom),
          AField(
            t.whereGoes,
            error: m.missing.contains(Missing.sameBox) ? t.needOtherBox : null,
            child: BoxField(value: d.toBox, onChanged: (v) => m.set((d) => d.toBox = v)),
          ),
          if (several) ...[
            AField(
              t.moneyOf,
              hint: t.moneyOfHint,
              child: AChips(
                children: [
                  for (final b in m.ledger.mine)
                    AChip(b.name, on: d.business == b.rec.id, onTap: () => m.set((d) => d.business = d.business == b.rec.id ? null : b.rec.id)),
                ],
              ),
            ),
            if (d.business != null)
              AField(
                t.helps,
                child: AChips(
                  children: [
                    for (final b in m.ledger.mine)
                      if (b.rec.id != d.business)
                        AChip(b.name, on: d.toBusiness == b.rec.id, onTap: () => m.set((d) => d.toBusiness = d.toBusiness == b.rec.id ? null : b.rec.id)),
                  ],
                ),
              ),
          ],
        ];
      case MoveType.countBox:
        final has = m.ledger.books.box(d.box ?? '');
        return [
          box(t.whichBox),
          AField(
            t.countedMoney,
            hint: t.countedHint(m.ledger.money(has)),
            child: AMoneyInput(value: d.counted.round(), currency: cur, onChanged: (v) => m.set((d) => d.counted = v)),
          ),
        ];
      case MoveType.countItem:
        final left = d.lines.isEmpty ? null : m.ledger.booksOf(d.business).stock(d.lines.first.item);
        return [
          items(t.whichItem, many: false, quantities: false),
          if (left != null)
            AField(
              t.countedItems,
              hint: t.countedHint(formatQty(left)),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AStepper(value: d.counted, less: t.less, more: t.more, onChanged: (v) => m.set((d) => d.counted = v)),
              ),
            ),
        ];
      case MoveType.openDebt:
        return [
          AField(
            t.whoOwesWhom,
            child: AChips(
              children: [
                AChip(t.theyOweMe, on: !d.iOwe, onTap: () => m.set((d) => d.iOwe = false)),
                AChip(t.iOweThem, on: d.iOwe, onTap: () => m.set((d) => d.iOwe = true)),
              ],
            ),
          ),
          who(t.whoIsIt, supplier: d.iOwe),
          amount(t.howMuch),
          AField(t.dueWhen, child: DayField(value: d.due, quick: const [7, 30], onChanged: (v) => m.set((d) => d.due = v))),
        ];
    }
  }

  Widget amountOptional(MoveFormViewModel m, String label, String hint, Currency cur) => AField(
    label,
    hint: hint,
    child: AMoneyInput(value: m.d.amount, currency: cur, onChanged: m.setAmount, label: label),
  );

  /// Everything that has a good default stays here.
  List<Widget> _more(BuildContext context, MoveFormViewModel m) {
    final t = context.t;
    final d = m.d;
    final boxShown = {MoveType.collect, MoveType.pay, MoveType.draw, MoveType.put, MoveType.transfer, MoveType.countBox}.contains(d.type);
    final moves = !boxShown && d.type != MoveType.countItem && d.type != MoveType.openDebt;
    final canOrder = d.type == MoveType.sell && !m.editing && !m.seller && d.business != null && (m.ledger.business(d.business)?.has('orders') ?? false);
    final day = d.day ?? m.ledger.today;
    return [
      if (canOrder)
        ASwitch(
          title: t.itsOrder,
          sub: t.itsOrderHint,
          icon: Icons.assignment_outlined,
          on: d.order,
          onChanged: (v) => m.set((d) => d
            ..order = v
            ..paid = null
            ..credit = false),
        ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.side),
        child: Align(
          alignment: Alignment.centerLeft,
          child: ALink(
            m.details ? t.lessDetails : t.moreDetails,
            icon: m.details ? Icons.expand_less : Icons.expand_more,
            onTap: m.toggleDetails,
          ),
        ),
      ),
      if (m.details) ...[
        const SizedBox(height: 10),
        AField(t.when, child: DayField(value: day, past: true, quick: const [0, -1], onChanged: (v) => m.set((d) => d.day = v))),
        if (moves && (d.paidNow > 0 || d.type == MoveType.make))
          AField(
            d.type == MoveType.sell ? t.whereGoes : t.whereFrom,
            child: BoxField(value: d.box, business: d.business, onChanged: (v) => m.set((d) => d.box = v)),
          ),
        if (m.owes && m.way != PayWay.all)
          AField(t.dueWhen, child: DayField(value: d.due, quick: const [1, 7, 30], onChanged: (v) => m.set((d) => d.due = v))),
        if (m.owes && m.way == PayWay.all)
          AField(
            d.type == MoveType.sell ? t.customer : t.supplier,
            child: PersonField(
              contact: d.contact,
              fresh: d.newContact,
              business: d.business,
              supplier: d.type != MoveType.sell,
              onChanged: (id, name) => m.set((d) => d
                ..contact = id
                ..newContact = name),
            ),
          ),
        if (!d.order && !(d.type == MoveType.buy && d.use == 'supply'))
          AField(t.noteLabel, child: AInput(value: d.label, hint: t.noteHint, onChanged: (v) => m.set((d) => d.label = v))),
        if (!d.order && !m.sharing)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 20),
            child: Row(
              children: [
                if (d.photo != null) ...[ATile(Icons.image_outlined, image: pictureOf(d.photo)), const SizedBox(width: 14)],
                ALink(
                  d.photo == null ? t.addPhoto : t.removePhoto,
                  icon: d.photo == null ? Icons.photo_camera_outlined : Icons.close,
                  onTap: () async {
                    if (d.photo != null) return m.set((d) => d.photo = null);
                    final p = await locator<Device>().picture(camera: true);
                    if (p != null) m.set((d) => d.photo = p);
                  },
                ),
              ],
            ),
          ),
      ],
    ];
  }
}

/// The sentence shown once it is written.
String doneText(BuildContext context, MoveFormViewModel m) {
  final t = context.t;
  final money = m.ledger.money(m.d.amount, m.ledger.spaceOf(m.d.business));
  if (m.editing) return t.changed;
  if (m.d.order) return t.orderWritten;
  return switch (m.d.type) {
    MoveType.sell => t.soldDone(money),
    MoveType.collect => t.collectedDone(money),
    MoveType.expense || MoveType.buy || MoveType.pay => t.spentDone(money),
    MoveType.draw => t.drawnDone(money),
    _ => t.written,
  };
}

class _Paid extends StatelessWidget {
  const _Paid(this.m, {required this.all, required this.part, required this.later});

  final MoveFormViewModel m;
  final String all;
  final String part;
  final String later;

  @override
  Widget build(BuildContext context) => AField(
    context.t.paidHow,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AChips(
          children: [
            AChip(all, on: m.way == PayWay.all, onTap: () => m.setWay(PayWay.all)),
            AChip(later, on: m.way == PayWay.later, onTap: () => m.setWay(PayWay.later)),
            AChip(part, on: m.way == PayWay.part, onTap: () => m.setWay(PayWay.part)),
          ],
        ),
        if (m.way == PayWay.part) ...[
          const SizedBox(height: 12),
          AMoneyInput(
            value: m.d.paid ?? 0,
            label: context.t.paidNow,
            currency: m.ledger.currencyOf(m.ledger.spaceOf(m.d.business)),
            onChanged: (v) => m.set((d) => d.paid = v > d.amount ? d.amount : v),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(context.t.leftAmount(m.ledger.money(m.d.amount - m.d.paidNow, m.ledger.spaceOf(m.d.business))), style: Type.small),
          ),
        ],
      ],
    ),
  );
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Semantics(liveRegion: true, child: ANotice(title: text)),
  );
}
