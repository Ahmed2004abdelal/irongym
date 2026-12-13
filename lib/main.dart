import 'package:material_ui/material_ui.dart';

import 'core/database/database.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_shell.dart';

void main() {
  runApp(IronGymApp(database: AppDatabase()));
}

class IronGymApp extends StatelessWidget {
  const IronGymApp({super.key, required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Iron Gym',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: AppShell(database: database),
    );
  }
}
