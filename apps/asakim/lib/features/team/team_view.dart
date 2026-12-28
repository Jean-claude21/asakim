import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class TeamViewModel extends LedgerModel {
  TeamViewModel() : super(locator<LedgerService>());

  final Account account = locator<Account>();
  List<Json> members = [];
  List<Json> invites = [];
  String? wrong;

  Future<void> load() async {
    if (!account.signedIn) return;
    setBusy(true);
    await _do(() async {
      final j = await account.api.get('/v1/team');
      members = jsonList(j['members']);
      invites = jsonList(j['invites']);
    });
    setBusy(false);
  }

  Future<bool> _do(Future<void> Function() f) async {
    wrong = null;
    try {
      await f();
      return true;
    } on ApiError catch (e) {
      wrong = e.offline ? 'offline' : e.code;
      return false;
    }
  }

  /// The businesses must be on the server before someone opens them.
  Future<String?> invite(String role, List<String> businesses) async {
    String? code;
    await _do(() async {
      await locator<Sync>().run();
      code = (await account.api.post('/v1/team/invite', {'role': role, 'businesses': businesses}))['code'] as String;
    });
    await load();
    return code;
  }

  Future<void> remove(Json m) async {
    await _do(() => account.api.post('/v1/team/remove', {'id': m['id']}));
    await load();
  }

  Future<bool> join(String code) async {
    setBusy(true);
    final ok = await _do(() => account.api.post('/v1/team/join', {'code': code.trim().toUpperCase(), 'name': ledger.personName}));
    if (ok) await locator<Sync>().run();
    setBusy(false);
    return ok;
  }
}

/// Who writes in which business.
class TeamView extends StackedView<TeamViewModel> {
  const TeamView({super.key});

  @override
  TeamViewModel viewModelBuilder(BuildContext context) => TeamViewModel();

  @override
  void onViewModelReady(TeamViewModel viewModel) => unawaited(viewModel.load());

  Future<void> _invite(BuildContext context, TeamViewModel m) async {
    var role = 'seller';
    final chosen = <String>{if (m.ledger.mine.length == 1) m.ledger.mine.first.rec.id};
    String? code;
    var busy = false;
    var missing = false;
    await openPanel<void>(
      context,
      title: context.t.inviteSomeone,
      children: (context) => [
        StatefulBuilder(
          builder: (context, set) {
            final t = context.t;
            if (code != null) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(code!, style: Type.title.copyWith(letterSpacing: 4)),
                        const SizedBox(height: 6),
                        Text(t.inviteHow, style: Type.body),
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                    child: AButton(t.shareCode, icon: Icons.ios_share, onTap: () => unawaited(locator<Device>().shareText(t.inviteMessage(code!, siteUrl)))),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AField(
                  t.whatRole,
                  hint: role == 'seller' ? t.sellerCan : t.partnerCan,
                  child: AChips(
                    children: [
                      AChip(t.seller, on: role == 'seller', onTap: () => set(() => role = 'seller')),
                      AChip(t.partner, on: role == 'partner', onTap: () => set(() => role = 'partner')),
                    ],
                  ),
                ),
                AField(
                  t.whichBusinesses,
                  error: missing ? t.needBusiness : (m.wrong == null ? null : (m.wrong == 'offline' ? t.offline : t.serverFailed)),
                  child: AChips(
                    children: [
                      for (final b in m.ledger.mine)
                        AChip(b.name, icon: iconOf(b.icon), on: chosen.contains(b.rec.id), onTap: () => set(() => chosen.contains(b.rec.id) ? chosen.remove(b.rec.id) : chosen.add(b.rec.id))),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                  child: AButton(
                    t.makeCode,
                    busy: busy,
                    onTap: () async {
                      if (chosen.isEmpty) return set(() => missing = true);
                      set(() => busy = true);
                      final c = await m.invite(role, chosen.toList());
                      if (context.mounted) {
                        set(() {
                          busy = false;
                          code = c;
                        });
                      }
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

  Future<void> _join(BuildContext context, TeamViewModel m) async {
    var code = '';
    String? error;
    await openPanel<void>(
      context,
      title: context.t.haveCode,
      children: (context) => [
        StatefulBuilder(
          builder: (context, set) {
            final t = context.t;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AField(t.codeReceived, error: error, child: AInput(value: code, autofocus: true, onChanged: (v) => code = v)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                  child: AButton(
                    t.join,
                    onTap: () async {
                      final ok = await m.join(code);
                      if (!context.mounted) return;
                      if (!ok) return set(() => error = m.wrong == 'offline' ? t.offline : t.badInvite);
                      Navigator.pop(context);
                      told(context, t.joined);
                      await nav.clearStackAndShow<void>(Routes.homeView);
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

  @override
  Widget builder(BuildContext context, TeamViewModel m, Widget? child) {
    final t = context.t;
    final l = m.ledger;
    String names(Json x) => [
      for (final b in (x['businesses'] as List?) ?? const []) l.business(b as String)?.name,
    ].whereType<String>().join(', ');
    String role(Json x) => x['role'] == 'seller' ? t.seller : t.partner;
    if (!m.account.signedIn) {
      return PageBack(
        title: t.team,
        children: [
          AEmpty(
            t.teamNeedsAccount,
            action: AButton(t.createAccount, wide: false, onTap: () => unawaited(nav.navigateToAccountView())),
          ),
        ],
      );
    }
    return PageBack(
      title: t.team,
      sub: t.teamHint,
      bottom: l.mine.isEmpty ? null : AButton(t.inviteSomeone, icon: Icons.group_add_outlined, onTap: () => unawaited(_invite(context, m))),
      children: [
        if (m.wrong != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: ANotice(title: m.wrong == 'offline' ? t.offline : t.serverFailed, actions: [ALink(t.tryAgain, onTap: () => unawaited(m.load()))]),
          ),
        if (m.members.isEmpty && m.invites.isEmpty && m.wrong == null) AEmpty(m.isBusy ? t.loading : t.teamEmpty),
        for (final x in m.members)
          ARow(
            title: x['name'] as String? ?? '',
            sub: '${role(x)} · ${names(x)}',
            leading: AFace(x['name'] as String? ?? ''),
            trailing: ALink(
              t.remove,
              danger: true,
              onTap: () async {
                if (await confirm(context, title: t.removeAsk(x['name'] as String? ?? ''), body: t.removeBody, yes: t.remove)) await m.remove(x);
              },
            ),
          ),
        for (final x in m.invites)
          ARow(
            title: x['code'] as String,
            sub: '${t.waiting} · ${role(x)} · ${names(x)}',
            leading: const Icon(Icons.hourglass_empty, color: Tone.soft),
            trailing: ALink(t.cancel, onTap: () => unawaited(m.remove(x))),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.side, 14, Gap.side, 0),
          child: Align(alignment: Alignment.centerLeft, child: ALink(t.haveCode, icon: Icons.vpn_key_outlined, onTap: () => unawaited(_join(context, m)))),
        ),
      ],
    );
  }
}
