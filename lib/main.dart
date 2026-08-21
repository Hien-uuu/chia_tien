import 'package:chia_tien/core/di/app_dependencies.dart';
import 'package:chia_tien/data/datasources/local/hive_local_storage.dart';
import 'package:chia_tien/domain/repositories/expense_repository.dart';
import 'package:chia_tien/domain/repositories/friend_invite_repository.dart';
import 'package:chia_tien/domain/repositories/friend_repository.dart';
import 'package:chia_tien/domain/repositories/group_repository.dart';
import 'package:chia_tien/domain/repositories/ledger_repository.dart';
import 'package:chia_tien/domain/repositories/profile_repository.dart';
import 'package:chia_tien/domain/repositories/share_view_repository.dart';
import 'package:chia_tien/presentation/providers/share_session_provider.dart';
import 'package:chia_tien/presentation/providers/theme_provider.dart';
import 'package:chia_tien/screens/group_list_screen.dart';
import 'package:chia_tien/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final deps = kIsWeb ? AppDependencies.stub() : await AppDependencies.init();

  runApp(
    MultiProvider(
      providers: [
        Provider<HiveLocalStorage>.value(value: deps.storage),
        Provider<ProfileRepository>.value(value: deps.profileRepository),
        Provider<GroupRepository>.value(value: deps.groupRepository),
        Provider<GroupMemberRepository>.value(value: deps.groupMemberRepository),
        Provider<LedgerRepository>.value(value: deps.ledgerRepository),
        Provider<ExpenseRepository>.value(value: deps.expenseRepository),
        Provider<FriendRepository>.value(value: deps.friendRepository),
        Provider<FriendInviteRepository>.value(value: deps.friendInviteRepository),
        ChangeNotifierProvider<ShareSessionProvider>.value(
          value: deps.shareSessionProvider,
        ),
        Provider<ShareViewRepository>.value(value: deps.shareViewRepository),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().mode;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chia tien',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const GroupListScreen(),
    );
  }
}
