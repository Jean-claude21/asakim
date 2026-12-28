import 'package:asakim/features/account/account_view.dart';
import 'package:asakim/features/adapt/adapt_sheet_view.dart';
import 'package:asakim/features/adapt/adapt_view.dart';
import 'package:asakim/features/business/business_view.dart';
import 'package:asakim/features/contacts/contact_view.dart';
import 'package:asakim/features/first_day/first_day_view.dart';
import 'package:asakim/features/home/home_view.dart';
import 'package:asakim/features/items/item_view.dart';
import 'package:asakim/features/journal/journal_page.dart';
import 'package:asakim/features/journal/move_view.dart';
import 'package:asakim/features/log/log_view.dart';
import 'package:asakim/features/log/move_form_view.dart';
import 'package:asakim/features/me/admin_view.dart';
import 'package:asakim/features/me/boxes_view.dart';
import 'package:asakim/features/report/report_view.dart';
import 'package:asakim/features/sheets/sheet_form_view.dart';
import 'package:asakim/features/sheets/sheet_view.dart';
import 'package:asakim/features/sheets/sheets_view.dart';
import 'package:asakim/features/startup/startup_view.dart';
import 'package:asakim/features/team/team_view.dart';
import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';

/// Every screen and the navigation. What needs the phone is registered in `boot.dart`.
@StackedApp(
  routes: [
    MaterialRoute(page: StartupView, initial: true),
    MaterialRoute(page: FirstDayView),
    MaterialRoute(page: HomeView),
    MaterialRoute(page: LogView),
    MaterialRoute(page: MoveFormView),
    MaterialRoute(page: MoveView),
    MaterialRoute(page: HistoryView),
    MaterialRoute(page: BusinessView),
    MaterialRoute(page: ItemsView),
    MaterialRoute(page: ItemView),
    MaterialRoute(page: SheetsView),
    MaterialRoute(page: SheetView),
    MaterialRoute(page: SheetFormView),
    MaterialRoute(page: AgendaView),
    MaterialRoute(page: ContactsView),
    MaterialRoute(page: ContactView),
    MaterialRoute(page: ReportView),
    MaterialRoute(page: BoxesView),
    MaterialRoute(page: AdaptView),
    MaterialRoute(page: AdaptSheetView),
    MaterialRoute(page: AccountView),
    MaterialRoute(page: DeleteAccountView),
    MaterialRoute(page: TeamView),
    MaterialRoute(page: AdminView),
  ],
  dependencies: [LazySingleton<NavigationService>(classType: NavigationService)],
)
class App;
