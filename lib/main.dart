// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';

import 'admin.dart';
import 'finance.dart';
import 'login_screen.dart';
import 'profile.dart';
import 'screens.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.init();
  runApp(const SokhApp());
}

class SokhApp extends StatelessWidget {
  const SokhApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'СӨХ менежер',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.paper,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.teal),
          filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
        ),
        // Жижиг фонтыг бүх төхөөрөмж дээр уншигдахуйц болгоно
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          final k = mq.size.shortestSide >= 600 ? 1.25 : 1.1;
          final user = mq.textScaler.scale(1).clamp(1.0, 1.2);
          return MediaQuery(data: mq.copyWith(textScaler: TextScaler.linear(k * user)), child: child!);
        },
        home: ListenableBuilder(
          listenable: app,
          builder: (context, _) => !app.loggedIn ? const LoginScreen() : (app.isAdmin ? AdminScreen() : AppShell()),
        ),
      );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String page = 'home';

  static const titles = {
    'payments': 'Төлбөр', 'requests': 'Засварын хүсэлт', 'notices': 'Зарлал, мэдээлэл', 'profile': 'Миний профайл',
    'new-request': 'Шинэ хүсэлт', 'poll': 'Санал хураалт', 'report': 'Санхүүгийн тайлан',
  };
  static const subPages = ['new-request', 'poll', 'report'];

  void open(String next) {
    if (next == 'notices') app.openNotices();
    setState(() => page = next);
  }

  void _submitted() {
    open('requests');
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Хүсэлт амжилттай илгээгдлээ'), behavior: SnackBarBehavior.floating));
  }

  Widget _content() => switch (page) {
        'home' => HomeScreen(open: open),
        'payments' => PaymentsScreen(),
        'requests' => RequestsScreen(open: open),
        'notices' => NoticesScreen(),
        'profile' => ProfileScreen(),
        'new-request' => NewRequestScreen(done: _submitted),
        'poll' => PollScreen(),
        _ => const FinanceView(),
      };

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 700 && size.height >= 500; // таблет, компьютер
    final extended = size.width >= 1100;
    final sub = subPages.contains(page);
    final backTo = page == 'new-request' ? 'requests' : 'home';
    final root = sub ? (page == 'new-request' ? 'requests' : 'home') : page;

    return PopScope(
      canPop: page == 'home',
      onPopInvoked: (didPop) {
        if (!didPop) open(backTo);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Row(children: [
            if (wide)
              NavigationRail(
                backgroundColor: Colors.white,
                extended: extended,
                labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
                selectedIndex: navItems.indexWhere((n) => n.id == root),
                onDestinationSelected: (i) => open(navItems[i].id),
                destinations: [
                  for (final n in navItems)
                    NavigationRailDestination(
                        icon: Ico(n.icon), selectedIcon: Ico(n.icon, color: AppColors.teal), label: Text(n.label)),
                ],
              ),
            Expanded(
              child: Column(children: [
                AppHeader(title: titles[page], back: sub, onBack: () => open(backTo), onBell: () => open('notices')),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    layoutBuilder: (current, previous) =>
                        Stack(fit: StackFit.expand, children: [...previous, if (current != null) current]),
                    child: SingleChildScrollView(
                      key: ValueKey(page),
                      padding: EdgeInsets.all(wide ? 28 : 18),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: SizedBox(width: double.infinity, child: _content()),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!wide && !sub) BottomNav(active: root, onSelect: open),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}