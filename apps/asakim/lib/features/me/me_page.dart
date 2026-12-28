import 'dart:async';
import 'dart:convert';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/lock_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/me/lock_view.dart';
import 'package:asakim/features/me/sync_dot.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class MeViewModel extends LedgerModel {
  MeViewModel() : super(locator<LedgerService>()) {
    sync.addListener(notifyListeners);
  }

  final Account account = locator<Account>();
  final Sync sync = locator<Sync>();
  final LockService lock = locator<LockService>();

  @override
  void dispose() {
    sync.removeListener(notifyListeners);
    super.dispose();
  }
}

/// The person, their businesses, their settings.
class MePage extends StackedView<MeViewModel> {
  const MePage({super.key});

  @override
  MeViewModel viewModelBuilder(BuildContext context) => MeViewModel();

  Future<void> _name(BuildContext context, LedgerService l) async {
    var v = l.personName;
    await openPanel<void>(
      context,
      title: context.t.yourName,
      children: (context) => [
        AField(context.t.yourName, child: AInput(value: v, autofocus: true, onChanged: (x) => v = x)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: AButton(
            context.t.save,
            onTap: () async {
              await l.notebook.setSettings({'name': v.trim().isEmpty ? null : v.trim()});
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }

  Future<void> _currency(BuildContext context, LedgerService l) => openPanel<void>(
    context,
    title: context.t.currency,
    children: (context) => [
      Padding(
        padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 14),
        child: Text(context.t.currencyWarning, style: Type.small),
      ),
      for (final c in l.catalog.currencies)
        ARow(
          title: c.code,
          sub: c.symbol,
          trailing: c.code == l.currency.code ? const Icon(Icons.check, color: Tone.brand) : null,
          onTap: () async {
            await l.setCurrency(c);
            if (context.mounted) Navigator.pop(context);
          },
        ),
    ],
  );

  Future<void> _restore(BuildContext context, LedgerService l) async {
    final t = context.t;
    final bytes = await (await FilePicker.pickFile())?.readAsBytes();
    if (bytes == null || !context.mounted) return;
    if (!await confirm(context, title: t.restoreAsk, body: t.restoreBody, yes: t.restore)) return;
    try {
      final n = await l.notebook.restore(utf8.decode(bytes));
      if (context.mounted) told(context, t.restored(n));
    } on Object {
      if (context.mounted) told(context, t.restoreFailed);
    }
  }

  Future<void> _signOut(BuildContext context, MeViewModel m) async {
    final t = context.t;
    await m.sync.run();
    if (!context.mounted) return;
    final unsent = m.ledger.notebook.pending.isNotEmpty;
    if (!await confirm(context, title: t.signOutAsk, body: unsent ? t.signOutUnsent : t.signOutBody, yes: t.signOut)) return;
    await m.account.signOut();
    await m.lock.set(null);
    await nav.clearStackAndShow<void>(Routes.firstDayView);
  }

  @override
  Widget builder(BuildContext context, MeViewModel m, Widget? child) {
    final t = context.t;
    final l = m.ledger;
    final a = m.account;
    Widget row(IconData icon, String title, VoidCallback onTap, {String? sub}) => ARow(
      title: title,
      sub: sub,
      strong: false,
      leading: Icon(icon, color: Tone.soft),
      trailing: const Icon(Icons.chevron_right, color: Tone.soft),
      onTap: onTap,
    );
    return APage(
      title: t.tabMe,
      children: [
        ARow(
          title: l.personName.isEmpty ? t.yourName : l.personName,
          sub: a.signedIn ? a.email : t.notSignedIn,
          leading: AFace(l.personName),
          trailing: const Icon(Icons.edit_outlined, color: Tone.brand),
          onTap: () => unawaited(_name(context, l)),
        ),
        if (!a.signedIn)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ANotice(
              title: t.keepSafe,
              body: t.keepSafeBody,
              actions: [ALink(t.createAccount, onTap: () => unawaited(nav.navigateToAccountView()))],
            ),
          )
        else
          row(Icons.cloud_done_outlined, t.saving, () => unawaited(m.sync.run()), sub: syncText(t, m.sync.state)),
        ASection(
          t.yourBusinesses,
          top: 24,
          action: ALink(t.add, icon: Icons.add, onTap: () => unawaited(nav.navigateToFirstDayView(first: false))),
          children: [
            for (final b in l.mine)
              ARow(
                title: b.name,
                leading: ATile(iconOf(b.icon), size: 40),
                trailing: IconButton(
                  tooltip: t.adaptThis(b.name),
                  onPressed: () => unawaited(nav.navigateToAdaptView(id: b.rec.id)),
                  icon: const Icon(Icons.tune, color: Tone.brand),
                ),
                onTap: () => unawaited(nav.navigateToBusinessView(id: b.rec.id)),
              ),
            for (final b in l.archived)
              ARow(
                title: b.name,
                sub: t.archivedOne,
                titleColor: Tone.soft,
                leading: ATile(iconOf(b.icon), size: 40),
                trailing: ALink(t.bringBack, onTap: () => unawaited(l.save([b.rec.put({'archived': null})]))),
              ),
          ],
        ),
        ASection(
          t.settings,
          top: 24,
          children: [
            row(Icons.payments_outlined, t.moneyYouHave, () => unawaited(nav.navigateToBoxesView())),
            row(Icons.group_add_outlined, t.team, () => unawaited(nav.navigateToTeamView()), sub: t.teamHint),
            row(Icons.language, t.language, () => unawaited(l.setLang(l.lang == 'fr' ? 'en' : 'fr')), sub: l.lang == 'fr' ? 'Français' : 'English'),
            row(Icons.currency_exchange, t.currency, () => unawaited(_currency(context, l)), sub: '${l.currency.code} (${l.currency.symbol})'),
            ASwitch(
              title: t.lockCode,
              sub: t.lockHint,
              icon: Icons.lock_outline,
              on: m.lock.on,
              onChanged: (v) async {
                if (v) {
                  await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const LockView(create: true)));
                } else {
                  await m.lock.set(null);
                }
                m.notifyListeners();
              },
            ),
          ],
        ),
        ASection(
          t.yourData,
          top: 24,
          children: [
            row(Icons.save_alt, t.backup, () => unawaited(locator<Device>().shareFile('asakim-${l.today}.json', l.notebook.backup(), 'application/json')), sub: t.backupHint),
            row(Icons.settings_backup_restore, t.restore, () => unawaited(_restore(context, l)), sub: t.restoreHint),
          ],
        ),
        ASection(
          t.about,
          top: 24,
          children: [
            for (final (k, name) in [('notice', t.legalNotice), ('terms', t.terms), ('privacy', t.privacy)])
              row(Icons.description_outlined, name, () => unawaited(locator<Device>().open('$siteUrl/legal/$k?lang=${l.lang}'))),
            row(Icons.mail_outline, t.contactUs, () => unawaited(locator<Device>().open('mailto:contact@kete.digital')), sub: 'contact@kete.digital'),
          ],
        ),
        if (a.signedIn)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 20, Gap.side, 0),
            child: Wrap(
              spacing: 24,
              children: [
                ALink(t.signOut, icon: Icons.logout, onTap: () => unawaited(_signOut(context, m))),
                ALink(t.deleteAccount, danger: true, onTap: () => unawaited(nav.navigateToDeleteAccountView())),
              ],
            ),
          ),
        if (a.admin)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: row(Icons.admin_panel_settings_outlined, t.administration, () => unawaited(nav.navigateToAdminView())),
          ),
      ],
    );
  }
}
