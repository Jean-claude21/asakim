// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// StackedNavigatorGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:asakim/features/account/account_view.dart' as _i19;
import 'package:asakim/features/adapt/adapt_sheet_view.dart' as _i18;
import 'package:asakim/features/adapt/adapt_view.dart' as _i17;
import 'package:asakim/features/business/business_view.dart' as _i9;
import 'package:asakim/features/contacts/contact_view.dart' as _i14;
import 'package:asakim/features/first_day/first_day_view.dart' as _i3;
import 'package:asakim/features/home/home_view.dart' as _i4;
import 'package:asakim/features/items/item_view.dart' as _i10;
import 'package:asakim/features/journal/journal_page.dart' as _i8;
import 'package:asakim/features/journal/move_view.dart' as _i7;
import 'package:asakim/features/log/log_view.dart' as _i5;
import 'package:asakim/features/log/move_form_view.dart' as _i6;
import 'package:asakim/features/me/admin_view.dart' as _i21;
import 'package:asakim/features/me/boxes_view.dart' as _i16;
import 'package:asakim/features/report/report_view.dart' as _i15;
import 'package:asakim/features/sheets/sheet_form_view.dart' as _i13;
import 'package:asakim/features/sheets/sheet_view.dart' as _i12;
import 'package:asakim/features/sheets/sheets_view.dart' as _i11;
import 'package:asakim/features/startup/startup_view.dart' as _i2;
import 'package:asakim/features/team/team_view.dart' as _i20;
import 'package:asakim_engine/asakim_engine.dart' as _i23;
import 'package:flutter/material.dart' as _i22;
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart' as _i1;
import 'package:stacked_services/stacked_services.dart' as _i24;

class Routes {
  static const startupView = '/';

  static const firstDayView = '/first-day-view';

  static const homeView = '/home-view';

  static const logView = '/log-view';

  static const moveFormView = '/move-form-view';

  static const moveView = '/move-view';

  static const historyView = '/history-view';

  static const businessView = '/business-view';

  static const itemsView = '/items-view';

  static const itemView = '/item-view';

  static const sheetsView = '/sheets-view';

  static const sheetView = '/sheet-view';

  static const sheetFormView = '/sheet-form-view';

  static const agendaView = '/agenda-view';

  static const contactsView = '/contacts-view';

  static const contactView = '/contact-view';

  static const reportView = '/report-view';

  static const boxesView = '/boxes-view';

  static const adaptView = '/adapt-view';

  static const adaptSheetView = '/adapt-sheet-view';

  static const accountView = '/account-view';

  static const deleteAccountView = '/delete-account-view';

  static const teamView = '/team-view';

  static const adminView = '/admin-view';

  static const all = <String>{
    startupView,
    firstDayView,
    homeView,
    logView,
    moveFormView,
    moveView,
    historyView,
    businessView,
    itemsView,
    itemView,
    sheetsView,
    sheetView,
    sheetFormView,
    agendaView,
    contactsView,
    contactView,
    reportView,
    boxesView,
    adaptView,
    adaptSheetView,
    accountView,
    deleteAccountView,
    teamView,
    adminView,
  };
}

class StackedRouter extends _i1.RouterBase {
  final _routes = <_i1.RouteDef>[
    _i1.RouteDef(Routes.startupView, page: _i2.StartupView),
    _i1.RouteDef(Routes.firstDayView, page: _i3.FirstDayView),
    _i1.RouteDef(Routes.homeView, page: _i4.HomeView),
    _i1.RouteDef(Routes.logView, page: _i5.LogView),
    _i1.RouteDef(Routes.moveFormView, page: _i6.MoveFormView),
    _i1.RouteDef(Routes.moveView, page: _i7.MoveView),
    _i1.RouteDef(Routes.historyView, page: _i8.HistoryView),
    _i1.RouteDef(Routes.businessView, page: _i9.BusinessView),
    _i1.RouteDef(Routes.itemsView, page: _i9.ItemsView),
    _i1.RouteDef(Routes.itemView, page: _i10.ItemView),
    _i1.RouteDef(Routes.sheetsView, page: _i11.SheetsView),
    _i1.RouteDef(Routes.sheetView, page: _i12.SheetView),
    _i1.RouteDef(Routes.sheetFormView, page: _i13.SheetFormView),
    _i1.RouteDef(Routes.agendaView, page: _i11.AgendaView),
    _i1.RouteDef(Routes.contactsView, page: _i14.ContactsView),
    _i1.RouteDef(Routes.contactView, page: _i14.ContactView),
    _i1.RouteDef(Routes.reportView, page: _i15.ReportView),
    _i1.RouteDef(Routes.boxesView, page: _i16.BoxesView),
    _i1.RouteDef(Routes.adaptView, page: _i17.AdaptView),
    _i1.RouteDef(Routes.adaptSheetView, page: _i18.AdaptSheetView),
    _i1.RouteDef(Routes.accountView, page: _i19.AccountView),
    _i1.RouteDef(Routes.deleteAccountView, page: _i19.DeleteAccountView),
    _i1.RouteDef(Routes.teamView, page: _i20.TeamView),
    _i1.RouteDef(Routes.adminView, page: _i21.AdminView),
  ];

  final _pagesMap = <Type, _i1.StackedRouteFactory>{
    _i2.StartupView: (data) {
      final args = data.getArgs<StartupViewArguments>(
        orElse: () => const StartupViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i2.StartupView(key: args.key),
        settings: data,
      );
    },
    _i3.FirstDayView: (data) {
      final args = data.getArgs<FirstDayViewArguments>(
        orElse: () => const FirstDayViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i3.FirstDayView(first: args.first, key: args.key),
        settings: data,
      );
    },
    _i4.HomeView: (data) {
      final args = data.getArgs<HomeViewArguments>(
        orElse: () => const HomeViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i4.HomeView(key: args.key),
        settings: data,
      );
    },
    _i5.LogView: (data) {
      final args = data.getArgs<LogViewArguments>(
        orElse: () => const LogViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i5.LogView(business: args.business, key: args.key),
        settings: data,
      );
    },
    _i6.MoveFormView: (data) {
      final args = data.getArgs<MoveFormViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i6.MoveFormView(
          drafts: args.drafts,
          heard: args.heard,
          key: args.key,
        ),
        settings: data,
      );
    },
    _i7.MoveView: (data) {
      final args = data.getArgs<MoveViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i7.MoveView(id: args.id, key: args.key),
        settings: data,
      );
    },
    _i8.HistoryView: (data) {
      final args = data.getArgs<HistoryViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i8.HistoryView(business: args.business, key: args.key),
        settings: data,
      );
    },
    _i9.BusinessView: (data) {
      final args = data.getArgs<BusinessViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i9.BusinessView(id: args.id, key: args.key),
        settings: data,
      );
    },
    _i9.ItemsView: (data) {
      final args = data.getArgs<ItemsViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i9.ItemsView(business: args.business, key: args.key),
        settings: data,
      );
    },
    _i10.ItemView: (data) {
      final args = data.getArgs<ItemViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i10.ItemView(id: args.id, key: args.key),
        settings: data,
      );
    },
    _i11.SheetsView: (data) {
      final args = data.getArgs<SheetsViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i11.SheetsView(
          business: args.business,
          type: args.type,
          key: args.key,
        ),
        settings: data,
      );
    },
    _i12.SheetView: (data) {
      final args = data.getArgs<SheetViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i12.SheetView(id: args.id, key: args.key),
        settings: data,
      );
    },
    _i13.SheetFormView: (data) {
      final args = data.getArgs<SheetFormViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i13.SheetFormView(
          business: args.business,
          type: args.type,
          id: args.id,
          key: args.key,
        ),
        settings: data,
      );
    },
    _i11.AgendaView: (data) {
      final args = data.getArgs<AgendaViewArguments>(
        orElse: () => const AgendaViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i11.AgendaView(key: args.key),
        settings: data,
      );
    },
    _i14.ContactsView: (data) {
      final args = data.getArgs<ContactsViewArguments>(
        orElse: () => const ContactsViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i14.ContactsView(key: args.key),
        settings: data,
      );
    },
    _i14.ContactView: (data) {
      final args = data.getArgs<ContactViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i14.ContactView(id: args.id, key: args.key),
        settings: data,
      );
    },
    _i15.ReportView: (data) {
      final args = data.getArgs<ReportViewArguments>(
        orElse: () => const ReportViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i15.ReportView(key: args.key),
        settings: data,
      );
    },
    _i16.BoxesView: (data) {
      final args = data.getArgs<BoxesViewArguments>(
        orElse: () => const BoxesViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i16.BoxesView(key: args.key),
        settings: data,
      );
    },
    _i17.AdaptView: (data) {
      final args = data.getArgs<AdaptViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i17.AdaptView(id: args.id, key: args.key),
        settings: data,
      );
    },
    _i18.AdaptSheetView: (data) {
      final args = data.getArgs<AdaptSheetViewArguments>(nullOk: false);
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i18.AdaptSheetView(
          business: args.business,
          on: args.on,
          key: args.key,
        ),
        settings: data,
      );
    },
    _i19.AccountView: (data) {
      final args = data.getArgs<AccountViewArguments>(
        orElse: () => const AccountViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i19.AccountView(signIn: args.signIn, key: args.key),
        settings: data,
      );
    },
    _i19.DeleteAccountView: (data) {
      final args = data.getArgs<DeleteAccountViewArguments>(
        orElse: () => const DeleteAccountViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i19.DeleteAccountView(key: args.key),
        settings: data,
      );
    },
    _i20.TeamView: (data) {
      final args = data.getArgs<TeamViewArguments>(
        orElse: () => const TeamViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i20.TeamView(key: args.key),
        settings: data,
      );
    },
    _i21.AdminView: (data) {
      final args = data.getArgs<AdminViewArguments>(
        orElse: () => const AdminViewArguments(),
      );
      return _i22.MaterialPageRoute<dynamic>(
        builder: (context) => _i21.AdminView(key: args.key),
        settings: data,
      );
    },
  };

  @override
  List<_i1.RouteDef> get routes => _routes;

  @override
  Map<Type, _i1.StackedRouteFactory> get pagesMap => _pagesMap;
}

class StartupViewArguments {
  const StartupViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant StartupViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class FirstDayViewArguments {
  const FirstDayViewArguments({this.first = true, this.key});

  final bool first;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"first": "$first", "key": "$key"}';
  }

  @override
  bool operator ==(covariant FirstDayViewArguments other) {
    if (identical(this, other)) return true;
    return other.first == first && other.key == key;
  }

  @override
  int get hashCode {
    return first.hashCode ^ key.hashCode;
  }
}

class HomeViewArguments {
  const HomeViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant HomeViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class LogViewArguments {
  const LogViewArguments({this.business, this.key});

  final String? business;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"business": "$business", "key": "$key"}';
  }

  @override
  bool operator ==(covariant LogViewArguments other) {
    if (identical(this, other)) return true;
    return other.business == business && other.key == key;
  }

  @override
  int get hashCode {
    return business.hashCode ^ key.hashCode;
  }
}

class MoveFormViewArguments {
  const MoveFormViewArguments({
    required this.drafts,
    this.heard = false,
    this.key,
  });

  final List<_i23.Draft> drafts;

  final bool heard;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"drafts": "$drafts", "heard": "$heard", "key": "$key"}';
  }

  @override
  bool operator ==(covariant MoveFormViewArguments other) {
    if (identical(this, other)) return true;
    return other.drafts == drafts && other.heard == heard && other.key == key;
  }

  @override
  int get hashCode {
    return drafts.hashCode ^ heard.hashCode ^ key.hashCode;
  }
}

class MoveViewArguments {
  const MoveViewArguments({required this.id, this.key});

  final String id;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"id": "$id", "key": "$key"}';
  }

  @override
  bool operator ==(covariant MoveViewArguments other) {
    if (identical(this, other)) return true;
    return other.id == id && other.key == key;
  }

  @override
  int get hashCode {
    return id.hashCode ^ key.hashCode;
  }
}

class HistoryViewArguments {
  const HistoryViewArguments({required this.business, this.key});

  final String business;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"business": "$business", "key": "$key"}';
  }

  @override
  bool operator ==(covariant HistoryViewArguments other) {
    if (identical(this, other)) return true;
    return other.business == business && other.key == key;
  }

  @override
  int get hashCode {
    return business.hashCode ^ key.hashCode;
  }
}

class BusinessViewArguments {
  const BusinessViewArguments({required this.id, this.key});

  final String id;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"id": "$id", "key": "$key"}';
  }

  @override
  bool operator ==(covariant BusinessViewArguments other) {
    if (identical(this, other)) return true;
    return other.id == id && other.key == key;
  }

  @override
  int get hashCode {
    return id.hashCode ^ key.hashCode;
  }
}

class ItemsViewArguments {
  const ItemsViewArguments({required this.business, this.key});

  final String business;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"business": "$business", "key": "$key"}';
  }

  @override
  bool operator ==(covariant ItemsViewArguments other) {
    if (identical(this, other)) return true;
    return other.business == business && other.key == key;
  }

  @override
  int get hashCode {
    return business.hashCode ^ key.hashCode;
  }
}

class ItemViewArguments {
  const ItemViewArguments({required this.id, this.key});

  final String id;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"id": "$id", "key": "$key"}';
  }

  @override
  bool operator ==(covariant ItemViewArguments other) {
    if (identical(this, other)) return true;
    return other.id == id && other.key == key;
  }

  @override
  int get hashCode {
    return id.hashCode ^ key.hashCode;
  }
}

class SheetsViewArguments {
  const SheetsViewArguments({
    required this.business,
    required this.type,
    this.key,
  });

  final String business;

  final String type;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"business": "$business", "type": "$type", "key": "$key"}';
  }

  @override
  bool operator ==(covariant SheetsViewArguments other) {
    if (identical(this, other)) return true;
    return other.business == business && other.type == type && other.key == key;
  }

  @override
  int get hashCode {
    return business.hashCode ^ type.hashCode ^ key.hashCode;
  }
}

class SheetViewArguments {
  const SheetViewArguments({required this.id, this.key});

  final String id;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"id": "$id", "key": "$key"}';
  }

  @override
  bool operator ==(covariant SheetViewArguments other) {
    if (identical(this, other)) return true;
    return other.id == id && other.key == key;
  }

  @override
  int get hashCode {
    return id.hashCode ^ key.hashCode;
  }
}

class SheetFormViewArguments {
  const SheetFormViewArguments({
    required this.business,
    required this.type,
    this.id,
    this.key,
  });

  final String business;

  final String type;

  final String? id;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"business": "$business", "type": "$type", "id": "$id", "key": "$key"}';
  }

  @override
  bool operator ==(covariant SheetFormViewArguments other) {
    if (identical(this, other)) return true;
    return other.business == business &&
        other.type == type &&
        other.id == id &&
        other.key == key;
  }

  @override
  int get hashCode {
    return business.hashCode ^ type.hashCode ^ id.hashCode ^ key.hashCode;
  }
}

class AgendaViewArguments {
  const AgendaViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant AgendaViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class ContactsViewArguments {
  const ContactsViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant ContactsViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class ContactViewArguments {
  const ContactViewArguments({required this.id, this.key});

  final String id;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"id": "$id", "key": "$key"}';
  }

  @override
  bool operator ==(covariant ContactViewArguments other) {
    if (identical(this, other)) return true;
    return other.id == id && other.key == key;
  }

  @override
  int get hashCode {
    return id.hashCode ^ key.hashCode;
  }
}

class ReportViewArguments {
  const ReportViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant ReportViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class BoxesViewArguments {
  const BoxesViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant BoxesViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class AdaptViewArguments {
  const AdaptViewArguments({required this.id, this.key});

  final String id;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"id": "$id", "key": "$key"}';
  }

  @override
  bool operator ==(covariant AdaptViewArguments other) {
    if (identical(this, other)) return true;
    return other.id == id && other.key == key;
  }

  @override
  int get hashCode {
    return id.hashCode ^ key.hashCode;
  }
}

class AdaptSheetViewArguments {
  const AdaptSheetViewArguments({
    required this.business,
    required this.on,
    this.key,
  });

  final String business;

  final String on;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"business": "$business", "on": "$on", "key": "$key"}';
  }

  @override
  bool operator ==(covariant AdaptSheetViewArguments other) {
    if (identical(this, other)) return true;
    return other.business == business && other.on == on && other.key == key;
  }

  @override
  int get hashCode {
    return business.hashCode ^ on.hashCode ^ key.hashCode;
  }
}

class AccountViewArguments {
  const AccountViewArguments({this.signIn = false, this.key});

  final bool signIn;

  final _i22.Key? key;

  @override
  String toString() {
    return '{"signIn": "$signIn", "key": "$key"}';
  }

  @override
  bool operator ==(covariant AccountViewArguments other) {
    if (identical(this, other)) return true;
    return other.signIn == signIn && other.key == key;
  }

  @override
  int get hashCode {
    return signIn.hashCode ^ key.hashCode;
  }
}

class DeleteAccountViewArguments {
  const DeleteAccountViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant DeleteAccountViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class TeamViewArguments {
  const TeamViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant TeamViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class AdminViewArguments {
  const AdminViewArguments({this.key});

  final _i22.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant AdminViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

extension NavigatorStateExtension on _i24.NavigationService {
  Future<dynamic> navigateToStartupView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.startupView,
      arguments: StartupViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToFirstDayView({
    bool first = true,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.firstDayView,
      arguments: FirstDayViewArguments(first: first, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToHomeView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.homeView,
      arguments: HomeViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToLogView({
    String? business,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.logView,
      arguments: LogViewArguments(business: business, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToMoveFormView({
    required List<_i23.Draft> drafts,
    bool heard = false,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.moveFormView,
      arguments: MoveFormViewArguments(drafts: drafts, heard: heard, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToMoveView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.moveView,
      arguments: MoveViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToHistoryView({
    required String business,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.historyView,
      arguments: HistoryViewArguments(business: business, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToBusinessView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.businessView,
      arguments: BusinessViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToItemsView({
    required String business,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.itemsView,
      arguments: ItemsViewArguments(business: business, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToItemView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.itemView,
      arguments: ItemViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToSheetsView({
    required String business,
    required String type,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.sheetsView,
      arguments: SheetsViewArguments(business: business, type: type, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToSheetView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.sheetView,
      arguments: SheetViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToSheetFormView({
    required String business,
    required String type,
    String? id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.sheetFormView,
      arguments: SheetFormViewArguments(
        business: business,
        type: type,
        id: id,
        key: key,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToAgendaView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.agendaView,
      arguments: AgendaViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToContactsView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.contactsView,
      arguments: ContactsViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToContactView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.contactView,
      arguments: ContactViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToReportView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.reportView,
      arguments: ReportViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToBoxesView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.boxesView,
      arguments: BoxesViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToAdaptView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.adaptView,
      arguments: AdaptViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToAdaptSheetView({
    required String business,
    required String on,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.adaptSheetView,
      arguments: AdaptSheetViewArguments(business: business, on: on, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToAccountView({
    bool signIn = false,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.accountView,
      arguments: AccountViewArguments(signIn: signIn, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToDeleteAccountView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.deleteAccountView,
      arguments: DeleteAccountViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToTeamView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.teamView,
      arguments: TeamViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> navigateToAdminView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return navigateTo<dynamic>(
      Routes.adminView,
      arguments: AdminViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithStartupView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.startupView,
      arguments: StartupViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithFirstDayView({
    bool first = true,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.firstDayView,
      arguments: FirstDayViewArguments(first: first, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithHomeView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.homeView,
      arguments: HomeViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithLogView({
    String? business,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.logView,
      arguments: LogViewArguments(business: business, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithMoveFormView({
    required List<_i23.Draft> drafts,
    bool heard = false,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.moveFormView,
      arguments: MoveFormViewArguments(drafts: drafts, heard: heard, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithMoveView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.moveView,
      arguments: MoveViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithHistoryView({
    required String business,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.historyView,
      arguments: HistoryViewArguments(business: business, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithBusinessView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.businessView,
      arguments: BusinessViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithItemsView({
    required String business,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.itemsView,
      arguments: ItemsViewArguments(business: business, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithItemView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.itemView,
      arguments: ItemViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithSheetsView({
    required String business,
    required String type,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.sheetsView,
      arguments: SheetsViewArguments(business: business, type: type, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithSheetView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.sheetView,
      arguments: SheetViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithSheetFormView({
    required String business,
    required String type,
    String? id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.sheetFormView,
      arguments: SheetFormViewArguments(
        business: business,
        type: type,
        id: id,
        key: key,
      ),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithAgendaView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.agendaView,
      arguments: AgendaViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithContactsView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.contactsView,
      arguments: ContactsViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithContactView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.contactView,
      arguments: ContactViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithReportView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.reportView,
      arguments: ReportViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithBoxesView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.boxesView,
      arguments: BoxesViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithAdaptView({
    required String id,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.adaptView,
      arguments: AdaptViewArguments(id: id, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithAdaptSheetView({
    required String business,
    required String on,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.adaptSheetView,
      arguments: AdaptSheetViewArguments(business: business, on: on, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithAccountView({
    bool signIn = false,
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.accountView,
      arguments: AccountViewArguments(signIn: signIn, key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithDeleteAccountView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.deleteAccountView,
      arguments: DeleteAccountViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithTeamView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.teamView,
      arguments: TeamViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }

  Future<dynamic> replaceWithAdminView({
    _i22.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
    transition,
  }) async {
    return replaceWith<dynamic>(
      Routes.adminView,
      arguments: AdminViewArguments(key: key),
      id: routerId,
      preventDuplicates: preventDuplicates,
      parameters: parameters,
      transition: transition,
    );
  }
}
