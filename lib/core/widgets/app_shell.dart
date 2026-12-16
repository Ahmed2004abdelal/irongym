import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/home/presentation/home_page.dart';
import '../../features/members/presentation/members_page.dart';
import '../../features/reports/presentation/reports_page.dart';
import '../database/database.dart';
import 'password_dialog.dart';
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
  void initState() {
    super.initState();
    _archive();
  }

  /// أرشفة الحضور القديم مع كل فتح للبرنامج
  Future<void> _archive() async {
    try {
      final dir = await getApplicationSupportDirectory();
      await widget.database.archiveOldAttendance(
        '${dir.path}/gym_archive.sqlite',
      );
    } catch (error) {
      debugPrint('archive failed: $error');
    }
  }

  /// التقارير (رقم 2) محتاجة كلمة سر كل مرة
  Future<void> _select(int index) async {
    if (index == _index) return;
    if (index == 2 && !await askReportsPassword(context)) return;
    if (mounted) setState(() => _index = index);
  }

  Future<void> _backup() async {
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      final documents = await getApplicationDocumentsDirectory();
      final folder = Directory('${documents.path}/IronGymBackups');
      await folder.create(recursive: true);
      final now = DateTime.now();
      final date = now.toIso8601String().substring(0, 10);
      final path =
          '${folder.path}/gym_${date}_${now.millisecondsSinceEpoch}.sqlite';
      await widget.database.backupTo(path);
      message = 'النسخة اتحفظت في: $path';
    } catch (error) {
      debugPrint('backup failed: $error');
      message = 'النسخة الاحتياطية فشلت';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // في الاتجاه العربي أول عنصر بيبقى على اليمين
          SideNavBar(
            selectedIndex: _index,
            onSelected: _select,
            onBackup: _backup,
          ),
          Expanded(
            child: switch (_index) {
              0 => HomePage(database: widget.database),
              1 => MembersPage(database: widget.database),
              _ => ReportsPage(database: widget.database),
            },
          ),
        ],
      ),
    );
  }
}
