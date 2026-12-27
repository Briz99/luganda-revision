import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luganda_revision/app/providers.dart';
import 'package:luganda_revision/core/settings/app_settings.dart';
import 'package:luganda_revision/features/course/course_screen.dart';
import 'package:luganda_revision/features/home/home_screen.dart';
import 'package:luganda_revision/features/progress/progress_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Deep green, used as the seed of the colour scheme.
const _seedColor = Color(0xFF1F6B3F);

class RevisionApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    return MaterialApp(
      title: 'Luganda',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: _seedColor),
      darkTheme: ThemeData(
        colorSchemeSeed: _seedColor,
        brightness: Brightness.dark,
      ),
      themeMode: switch (settings.theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },
      // The app's text size multiplies the phone's own setting, never
      // replaces it.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: _ScaledTextScaler(media.textScaler, settings.textScale),
          ),
          child: child!,
        );
      },
      home: const AppShell(),
    );
  }
}

class _ScaledTextScaler extends TextScaler {
  const new(this._base, this._factor);

  final TextScaler _base;
  final double _factor;

  @override
  double scale(double fontSize) => _base.scale(fontSize) * _factor;

  @override
  // The text scale factor is deprecated but still part of the contract.
  // ignore: deprecated_member_use
  double get textScaleFactor => _base.textScaleFactor * _factor;

  @override
  bool operator ==(Object other) =>
      other is _ScaledTextScaler &&
      other._base == _base &&
      other._factor == _factor;

  @override
  int get hashCode => Object.hash(_base, _factor);
}

/// Three tabs: today's session, the course and progress.
class AppShell extends StatefulWidget {
  const new({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: IndexedStack(
        index: _tab,
        children: const [HomeScreen(), CourseScreen(), ProgressScreen()],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (tab) => setState(() => _tab = tab),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.school_outlined),
          selectedIcon: Icon(Icons.school),
          label: 'Réviser',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          selectedIcon: Icon(Icons.menu_book),
          label: 'Cours',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights),
          label: 'Progression',
        ),
      ],
    ),
  );
}
