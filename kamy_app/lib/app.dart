import 'package:flutter/material.dart';

import 'data/api_client.dart';
import 'data/app_state.dart';
import 'data/preferences.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/rangkai_screen.dart';
import 'screens/vocabulary_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/animated_icon.dart';
import 'widgets/frosted_card.dart';

class KamyApp extends StatefulWidget {
  const KamyApp({super.key, this.stateController, this.preferencesController});

  final AppStateController? stateController;
  final PreferencesController? preferencesController;

  @override
  State<KamyApp> createState() => _KamyAppState();
}

class _KamyAppState extends State<KamyApp> {
  late final AppStateController _stateController;
  late final PreferencesController _preferencesController;
  late final bool _ownsStateController;
  late final bool _ownsPreferencesController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsStateController = widget.stateController == null;
    _ownsPreferencesController = widget.preferencesController == null;
    _stateController = widget.stateController ?? AppStateController(ApiClient());
    _preferencesController =
        widget.preferencesController ?? PreferencesController();

    _preferencesController.load();
    _stateController.refresh();
  }

  @override
  void dispose() {
    if (_ownsStateController) {
      _stateController.dispose();
    }
    if (_ownsPreferencesController) {
      _preferencesController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _preferencesController,
      builder: (context, _) {
        final preferences = _preferencesController.preferences;

        return MaterialApp(
          title: 'kamy dev',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(
            theme: preferences.theme,
            accent: preferences.accent,
          ),
          locale: appLocale(preferences.locale),
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(preferences.textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Builder(
            builder: (context) {
              final colors = context.appColors;

              return Scaffold(
                appBar: AppBar(
                  toolbarHeight: 56,
                  title: const Text('kamy dev'),
                  backgroundColor: colors.bgBase,
                  surfaceTintColor: Colors.transparent,
                ),
                body: SafeArea(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: [
                      HomeScreen(controller: _stateController),
                      VocabularyScreen(controller: _stateController),
                      RangkaiScreen(controller: _stateController),
                      ProfileScreen(controller: _preferencesController),
                    ],
                  ),
                ),
                bottomNavigationBar: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.lg,
                    0,
                    AppSpace.lg,
                    AppSpace.lg,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                    child: NavigationBar(
                      height: 64,
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (index) {
                        setState(() => _selectedIndex = index);
                      },
                      backgroundColor: colors.surfaceSubtle,
                      indicatorColor: colors.primary,
                      shadowColor: const Color(0x1F000000),
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.home_outlined, size: 24),
                          selectedIcon: Icon(Icons.home, size: 24),
                          label: 'Beranda',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.book_outlined, size: 24),
                          selectedIcon: Icon(Icons.book, size: 24),
                          label: 'Kosakata',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.notes_outlined, size: 24),
                          selectedIcon: Icon(Icons.notes, size: 24),
                          label: 'Rangkai',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.person_outline, size: 24),
                          selectedIcon: Icon(Icons.person, size: 24),
                          label: 'Profil',
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
