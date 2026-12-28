import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/account/password_field.dart';
import 'package:asakim/features/me/lang_switch.dart';
import 'package:asakim/features/me/legal_links.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

enum Door { signUp, signIn, forgot, reset }

class AccountViewModel extends LedgerModel {
  AccountViewModel(this.door) : super(locator<LedgerService>());

  final Account account = locator<Account>();
  Door door;
  late String name = ledger.personName;
  String email = '';
  String password = '';
  String again = '';
  String code = '';
  bool terms = false;

  /// The code of what is wrong, by field.
  Map<String, String> wrong = {};

  void go(Door d) {
    door = d;
    wrong = {};
    password = again = code = '';
    notifyListeners();
  }

  void set(void Function() f) {
    f();
    wrong = {};
    notifyListeners();
  }

  bool _check() {
    final fresh = door == Door.signUp || door == Door.reset;
    wrong = {
      if (door == Door.signUp && name.trim().isEmpty) 'name': 'name',
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())) 'email': 'email',
      if (fresh && password.length < 8) 'password': 'short',
      if (door == Door.signIn && password.isEmpty) 'password': 'missing',
      if (fresh && password != again) 'again': 'different',
      if (door == Door.reset && code.trim().length != 6) 'code': 'code',
      if (door == Door.signUp && !terms) 'terms': 'terms',
    };
    notifyListeners();
    return wrong.isEmpty;
  }

  /// True when the person is in.
  Future<bool> send() async {
    if (!_check()) return false;
    setBusy(true);
    try {
      switch (door) {
        case Door.signUp:
          final typed = name.trim();
          await account.signUp(name: typed, email: email.trim(), password: password, lang: ledger.lang);
          await _settle(typed);
          return true;
        case Door.signIn:
          await account.signIn(email: email.trim(), password: password);
          await _settle(null);
          return true;
        case Door.forgot:
          await account.forgot(email.trim(), ledger.lang);
          go(Door.reset);
        case Door.reset:
          await account.reset(code: code.trim(), email: email.trim(), password: password);
          final p = password;
          await account.signIn(email: email.trim(), password: p);
          await _settle(null);
          return true;
      }
    } on ApiError catch (e) {
      wrong = {'form': e.offline ? 'offline' : e.code};
    } finally {
      setBusy(false);
    }
    return false;
  }

  /// Takes the ledger of the account, then writes the name when it has none.
  Future<void> _settle(String? typed) async {
    await locator<Sync>().run();
    if (typed != null && ledger.personName.isEmpty) await ledger.notebook.setSettings({'name': typed});
    if (ledger.mine.isNotEmpty) await ledger.ensureBoxes();
  }
}

/// Creating an account, signing in, and getting back in.
class AccountView extends StackedView<AccountViewModel> {
  const AccountView({this.signIn = false, super.key});

  final bool signIn;

  @override
  AccountViewModel viewModelBuilder(BuildContext context) => AccountViewModel(signIn ? Door.signIn : Door.signUp);

  @override
  Widget builder(BuildContext context, AccountViewModel m, Widget? child) {
    final t = context.t;
    String? why(String k) => switch (m.wrong[k]) {
      null => null,
      'name' => t.nameMissing,
      'email' => t.badEmail,
      'short' => t.shortPassword,
      'missing' => t.needPassword,
      'different' => t.passwordsDiffer,
      'code' => t.badCode,
      'terms' => t.needTerms,
      'offline' => t.offline,
      'email_taken' => t.emailTaken,
      'bad_login' => t.badLogin,
      'bad_code' => t.badCode,
      'too_many' => t.tooMany,
      _ => t.serverFailed,
    };
    final (title, sub, action) = switch (m.door) {
      Door.signUp => (t.createAccount, t.createAccountSub, t.createAccount),
      Door.signIn => (t.signIn, t.signInSub, t.signIn),
      Door.forgot => (t.forgot, t.forgotSub, t.sendCode),
      Door.reset => (t.newPassword, t.resetSub(m.email), t.changePassword),
    };
    return Scaffold(
      body: APage(
        title: title,
        sub: sub,
        back: () => m.door == Door.forgot || m.door == Door.reset ? m.go(Door.signIn) : Navigator.maybePop(context),
        backLabel: t.back,
        brand: Semantics(
          button: true,
          label: t.tabHome,
          child: InkWell(onTap: () => Navigator.maybePop(context), child: const AsakimLogo()),
        ),
        actions: const [LangSwitch()],
        bottom: AButton(
          action,
          busy: m.isBusy,
          onTap: () async {
            if (!await m.send() || !context.mounted) return;
            told(context, t.welcomeIn);
            await nav.clearStackAndShow<void>(m.ledger.all.isEmpty ? Routes.firstDayView : Routes.homeView);
          },
        ),
        children: [
          if (why('form') case final String e)
            Padding(padding: const EdgeInsets.only(bottom: 18), child: Semantics(liveRegion: true, child: ANotice(title: e))),
          if (m.door == Door.signUp)
            AField(t.yourName, error: why('name'), child: AInput(value: m.name, hints: const [AutofillHints.givenName], onChanged: (v) => m.set(() => m.name = v))),
          if (m.door != Door.reset)
            AField(
              t.email,
              error: why('email'),
              child: AInput(value: m.email, type: TextInputType.emailAddress, hints: const [AutofillHints.email], onChanged: (v) => m.set(() => m.email = v)),
            ),
          if (m.door == Door.reset)
            AField(
              t.codeReceived,
              error: why('code'),
              child: AInput(value: m.code, type: TextInputType.number, hints: const [AutofillHints.oneTimeCode], onChanged: (v) => m.set(() => m.code = v)),
            ),
          if (m.door != Door.forgot)
            PasswordField(
              label: m.door == Door.reset ? t.newPassword : t.password,
              hint: m.door == Door.signIn ? null : t.passwordHint,
              fresh: m.door != Door.signIn,
              value: m.password,
              error: why('password'),
              onChanged: (v) => m.set(() => m.password = v),
            ),
          if (m.door == Door.signUp || m.door == Door.reset)
            PasswordField(label: t.passwordAgain, fresh: true, value: m.again, error: why('again'), onChanged: (v) => m.set(() => m.again = v)),
          if (m.door == Door.signUp) ...[
            Padding(
              padding: const EdgeInsets.only(left: 8, right: Gap.side),
              child: MergeSemantics(
                child: InkWell(
                  onTap: () => m.set(() => m.terms = !m.terms),
                  child: Row(
                    children: [
                      Checkbox(value: m.terms, activeColor: Tone.brand, onChanged: (v) => m.set(() => m.terms = v ?? false)),
                      Expanded(child: Text(t.acceptTerms, style: Type.body)),
                    ],
                  ),
                ),
              ),
            ),
            if (why('terms') case final String e)
              Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.side), child: Text(e, style: Type.small.copyWith(color: Tone.bad))),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 6, Gap.side, 0),
            child: Wrap(
              spacing: 24,
              children: [
                if (m.door == Door.signUp) ALink(t.haveAccount, onTap: () => m.go(Door.signIn)),
                if (m.door == Door.signIn) ...[
                  ALink(t.forgot, onTap: () => m.go(Door.forgot)),
                  ALink(t.noAccount, onTap: () => m.go(Door.signUp)),
                ],
                if (m.door == Door.reset) ALink(t.sendAgain, onTap: () => m.go(Door.forgot)),
              ],
            ),
          ),
          const LegalLinks(),
        ],
      ),
    );
  }
}

/// Deleting the account: what is lost, then the password.
class DeleteAccountView extends StatefulWidget {
  const DeleteAccountView({super.key});

  @override
  State<DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<DeleteAccountView> {
  String _password = '';
  String? _error;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PageBack(
      title: t.deleteAccount,
      bottom: AButton(
        t.deleteForever,
        danger: true,
        busy: _busy,
        onTap: () async {
          setState(() => _busy = true);
          try {
            await locator<Account>().deleteForever(_password);
            if (!context.mounted) return;
            told(context, t.accountDeleted);
            await nav.clearStackAndShow<void>(Routes.firstDayView);
          } on ApiError catch (e) {
            _error = e.offline ? t.offline : (e.code == 'bad_login' ? t.badLogin : t.serverFailed);
          }
          if (mounted) setState(() => _busy = false);
        },
      ),
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 20), child: Text(t.deleteAccountBody, style: Type.body)),
        PasswordField(label: t.password, value: _password, error: _error, onChanged: (v) => _password = v),
      ],
    );
  }
}
