import 'package:material_ui/material_ui.dart';

import '../../features/home/presentation/home_page.dart';
import '../../features/members/presentation/members_page.dart';
import '../database/database.dart';
import 'side_nav_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.database});

  final AppDatabase database;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // في الاتجاه العربي أول عنصر بيبقى على اليمين
          SideNavBar(
            selectedIndex: _index,
            onSelected: (index) => setState(() => _index = index),
          ),
          Expanded(
            child: _index == 0
                ? HomePage(database: widget.database)
                : const MembersPage(),
          ),
        ],
      ),
    );
  }
}
