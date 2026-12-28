import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// How the service is used. Counts only: never what people write.
class AdminView extends StatelessWidget {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PageBack(
      title: t.administration,
      sub: t.adminSub,
      children: [
        FutureBuilder(
          future: locator<Api>().get('/v1/admin/numbers'),
          builder: (context, s) {
            if (s.hasError) return AEmpty(t.serverFailed);
            if (!s.hasData) return AEmpty(t.loading);
            final j = s.data!;
            String n(String k) => '${j[k] ?? 0}';
            return ASums(
              lines: [
                (t.adminPeople, n('people')),
                (t.adminNew, n('newPeople')),
                (t.adminActive, n('active')),
                (t.adminBusinesses, n('businesses')),
                (t.adminMoves, n('moves')),
                (t.adminMembers, n('members')),
                (t.adminAi, n('ai')),
              ],
            );
          },
        ),
      ],
    );
  }
}
