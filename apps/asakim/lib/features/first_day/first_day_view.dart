import 'dart:async';

import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/first_day/first_day_viewmodel.dart';
import 'package:asakim/features/log/voice_button.dart';
import 'package:asakim/features/me/lang_switch.dart';
import 'package:asakim/features/me/legal_links.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class FirstDayView extends StackedView<FirstDayViewModel> {
  const FirstDayView({this.first = true, super.key});

  final bool first;

  @override
  FirstDayViewModel viewModelBuilder(BuildContext context) => FirstDayViewModel(first: first);

  @override
  Widget builder(BuildContext context, FirstDayViewModel m, Widget? child) => PopScope(
    canPop: m.step == FirstStep.choose,
    onPopInvokedWithResult: (done, _) {
      if (!done) m.back();
    },
    child: Scaffold(
      body: switch (m.step) {
        FirstStep.choose => _Choose(m),
        FirstStep.prepare => _Prepare(m, key: ValueKey(m.at)),
        FirstStep.start => _Start(m),
      },
    ),
  );
}

Future<void> _finish(BuildContext context, FirstDayViewModel m) async {
  final many = m.plans.length;
  final id = await m.create();
  if (!context.mounted) return;
  told(context, context.t.businessReady(many));
  if (m.first) {
    await nav.clearStackAndShow<void>(Routes.homeView);
  } else {
    await nav.replaceWithBusinessView(id: id);
  }
}

class _Choose extends StatelessWidget {
  const _Choose(this.m);

  final FirstDayViewModel m;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return APage(
      title: m.first ? t.firstTitle : t.newBusinessTitle,
      sub: m.first ? t.firstSub : t.newBusinessSub,
      back: m.first && !Navigator.canPop(context) ? null : () => Navigator.maybePop(context),
      backLabel: t.back,
      brand: m.first ? const AsakimLogo() : null,
      actions: [if (m.first) const LangSwitch()],
      bottom: AButton(
        m.picked.isEmpty ? t.chooseOne : t.continueWith(m.picked.length),
        onTap: m.picked.isEmpty ? null : m.prepare,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: AInput(
            value: m.said,
            label: t.describeLabel,
            hint: t.describeHint,
            onChanged: (v) => m.said = v,
            onDone: m.describe,
            suffix: m.isBusy
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : VoiceButton(
                    onText: (v) {
                      m.said = v;
                      unawaited(m.describe());
                    },
                    fallback: m.describe,
                  ),
          ),
        ),
        if (m.notFound)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 8, Gap.side, 0),
            child: Text(t.describeNotFound, style: Type.small),
          ),
        ASection(
          t.orTouch,
          top: 20,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.side, 4, Gap.side, 0),
              child: AChips(
                even: true,
                children: [
                  for (final x in m.trades)
                    AChip(context.own(x.label), icon: iconOf(x.icon), on: m.picked.contains(x), onTap: () => m.toggle(x)),
                ],
              ),
            ),
          ],
        ),
        if (m.first)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 24, Gap.side, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ALink(t.haveAccount, onTap: () => nav.navigateToAccountView(signIn: true)),
            ),
          ),
        if (m.first) const LegalLinks(),
      ],
    );
  }
}

class _Prepare extends StatelessWidget {
  const _Prepare(this.m, {super.key});

  final FirstDayViewModel m;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = m.plan;
    final last = m.at + 1 == m.plans.length;
    final keeps = p.modules.contains('stock') || p.modules.contains('rentals');
    return APage(
      title: p.name.trim().isEmpty ? context.own(p.trade.label) : p.name,
      sub: m.plans.length > 1 ? t.businessOf(m.at + 1, m.plans.length) : null,
      back: m.back,
      backLabel: t.back,
      bottom: AButton(
        last ? (m.first ? t.next : t.createBusiness) : t.nextBusiness(m.plans[m.at + 1].name),
        onTap: () {
          if (m.next()) unawaited(_finish(context, m));
        },
      ),
      children: [
        AField(
          t.businessName,
          error: m.nameMissing ? t.nameMissing : null,
          child: AInput(value: p.name, hint: context.own(p.trade.label), onChanged: m.rename),
        ),
        ASection(
          t.howYouWork,
          top: 0,
          children: [
            for (final q in ledgerNow.catalog.modules)
              if (!q.core)
                ASwitch(
                  title: context.own(q.question),
                  sub: context.own(q.hint),
                  icon: iconOf(q.icon),
                  on: p.modules.contains(q.key),
                  onChanged: (v) => m.module(q.key, v),
                ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.side, 6, Gap.side, 0),
              child: Text(t.changeLater, style: Type.small),
            ),
          ],
        ),
        ASection(
          p.modules.contains('rentals') && p.modules.length <= 2 ? t.firstRented : t.firstItem,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 14),
              child: Text(t.firstItemHint, style: Type.small),
            ),
            AField(
              t.itemName,
              child: AInput(
                value: p.item,
                hint: context.own(p.trade.itemExample),
                onChanged: (v) => m.edit((p) => p.item = v),
              ),
            ),
            if (p.item.trim().isNotEmpty) ...[
              AField(
                t.sellPrice,
                child: AMoneyInput(
                  value: p.price,
                  currency: m.ledger.currency,
                  onChanged: (v) => m.edit((p) => p.price = v),
                ),
              ),
              AField(
                p.trade.nature == 'service' ? t.costService : t.costUnit,
                hint: p.price > 0 && p.cost > 0
                    ? t.earnEach(m.ledger.money(p.price - p.cost))
                    : t.costHint,
                child: AMoneyInput(
                  value: p.cost,
                  currency: m.ledger.currency,
                  onChanged: (v) => m.edit((p) => p.cost = v),
                ),
              ),
              if (keeps && p.trade.nature != 'service')
                AField(
                  t.howManyNow,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AStepper(
                      value: p.opening,
                      less: t.less,
                      more: t.more,
                      onChanged: (v) => m.edit((p) => p.opening = v),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Start extends StatelessWidget {
  const _Start(this.m);

  final FirstDayViewModel m;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return APage(
      title: t.startTitle,
      sub: t.startSub,
      back: m.back,
      backLabel: t.back,
      bottom: AButton(t.openAsakim, onTap: () => unawaited(_finish(context, m))),
      children: [
        AField(
          t.yourName,
          child: AInput(value: m.person, onChanged: (v) => m.person = v, hints: const [AutofillHints.givenName]),
        ),
        for (final b in m.ledger.catalog.boxes)
          if (b['later'] != true)
            AField(
              t.moneyInside(context.own(b['label'])),
              child: AMoneyInput(
                value: m.money[b['icon']] ?? 0,
                currency: m.ledger.currency,
                onChanged: (v) => m.setMoney(b['icon'] as String, v),
              ),
            ),
        AField(
          t.currency,
          child: AChips(
            children: [
              for (final c in m.ledger.catalog.currencies)
                AChip(
                  '${c.symbol} ${c.code}',
                  on: c.code == m.ledger.currency.code,
                  onTap: () => unawaited(m.pickCurrency(c)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: Text(t.startLater, style: Type.small),
        ),
      ],
    );
  }
}
