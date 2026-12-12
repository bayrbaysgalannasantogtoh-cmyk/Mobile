// ignore_for_file: prefer_const_constructors
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'login_screen.dart';
import 'profile.dart';
import 'screens.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.init();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  runApp(const SokhApp());
}

class SokhApp extends StatelessWidget {
  const SokhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'СӨХ менежер',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.paper,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.teal),
        textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.teal),
      ),
      home: ListenableBuilder(
        listenable: app,
        builder: (context, _) => app.loggedIn ? AppShell() : const LoginScreen(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String page = 'home';
  bool toast = false;
  Timer? _toastTimer;

  static const rootPages = ['home', 'payments', 'requests', 'notices', 'profile'];
  static const subPages = ['new-request', 'poll', 'report'];

  void open(String next) {
    if (next == 'notices') app.update(() => app.noticesRead = true);
    setState(() => page = next);
  }

  void _submitRequest() {
    _toastTimer?.cancel();
    setState(() {
      toast = true;
      page = 'requests';
    });
    _toastTimer = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) setState(() => toast = false);
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  Widget _content() {
    switch (page) {
      case 'home':
        return HomeScreen(open: open);
      case 'payments':
        return PaymentsScreen();
      case 'requests':
        return RequestsScreen(open: open);
      case 'notices':
        return NoticesScreen();
      case 'profile':
        return ProfileScreen();
      case 'new-request':
        return NewRequestScreen(done: _submitRequest);
      case 'poll':
        return PollScreen();
      default:
        return ReportScreen();
    }
  }

  ({String? title, bool back, String backTo}) _headerInfo() {
    switch (page) {
      case 'payments':
        return (title: 'Төлбөр', back: false, backTo: 'home');
      case 'requests':
        return (title: 'Засварын хүсэлт', back: false, backTo: 'home');
      case 'notices':
        return (title: 'Зарлал, мэдээлэл', back: false, backTo: 'home');
      case 'profile':
        return (title: 'Миний профайл', back: false, backTo: 'home');
      case 'new-request':
        return (title: 'Шинэ хүсэлт', back: true, backTo: 'requests');
      case 'poll':
        return (title: 'Санал хураалт', back: true, backTo: 'home');
      case 'report':
        return (title: 'Санхүүгийн тайлан', back: true, backTo: 'home');
      default:
        return (title: null, back: false, backTo: 'home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final header = _headerInfo();
    final showNav = !subPages.contains(page);
    final rootPage = rootPages.contains(page) ? page : 'home';

    // Android-ийн буцах товч: апп хаахгүй, өмнөх хуудас руу буцна
    return PopScope(
      canPop: page == 'home',
      onPopInvoked: (didPop) {
        if (!didPop) open(header.backTo);
      },
      child: Scaffold(
      backgroundColor: AppColors.outerBg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: AppColors.paper,
            child: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Column(
                    children: [
                      AppHeader(title: header.title, back: header.back, onBack: () => open(header.backTo), onBell: () => open('notices')),
                      Expanded(
                        child: SingleChildScrollView(
                          key: ValueKey(page), // хуудас солигдох бүрд scroll дээш буцна
                          padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
                          child: _content(),
                        ),
                      ),
                      if (showNav) BottomNav(active: rootPage, onSelect: open),
                    ],
                  ),
                  if (toast)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 92,
                      child: Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 250),
                          builder: (context, v, child) => Opacity(
                            opacity: v,
                            child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                            decoration: BoxDecoration(
                              color: const Color(0xFF163E3B),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, .22), blurRadius: 25, offset: Offset(0, 8))],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Ico(AppIcon.check, size: 18, color: Colors.white),
                                const SizedBox(width: 7),
                                Text('Хүсэлт амжилттай илгээгдлээ',
                                    style: ts(10, weight: FontWeight.w700, color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}
