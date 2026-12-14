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
    _stateController =
        widget.stateController ?? AppStateController(ApiClient());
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

  Widget _navTab(
    BuildContext context,
    AppPalette colors, {
    required int index,
    required Key buttonKey,
    required Key iconKey,
    required String asset,
    required String label,
  }) {
    final selected = _selectedIndex == index;
    final foreground = selected ? colors.primary : colors.textMuted;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          key: buttonKey,
          onTap: () => setState(() => _selectedIndex = index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KamyAnimatedIcon(
                key: iconKey,
                asset: asset,
                size: 24,
                color: foreground,
                animate: selected,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: foreground, fontSize: AppText.caption),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _preferencesController,
      builder: (context, _) {
        final preferences = _preferencesController.preferences;

        return MaterialApp(
          title: 'Kamy',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(
            theme: preferences.theme,
            accent: preferences.accent,
          ),
          locale: appLocale(preferences.locale),
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(preferences.textScale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Builder(
            builder: (context) {
              final colors = context.appColors;

              return Scaffold(
                appBar: AppBar(
                  toolbarHeight: 56,
                  title: const Text('Kamy'),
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
                  child: FrostedCard(
                    key: const Key('frosted-nav'),
                    height: 80,
                    radius: AppRadius.large,
                    child: Row(
                      children: [
                        _navTab(
                          context,
                          colors,
                          index: 0,
                          buttonKey: const Key('nav-home'),
                          iconKey: const Key('tab-icon-home'),
                          asset: 'assets/icons/home.json',
                          label: 'Beranda',
                        ),
                        _navTab(
                          context,
                          colors,
                          index: 1,
                          buttonKey: const Key('nav-vocabulary'),
                          iconKey: const Key('tab-icon-book'),
                          asset: 'assets/icons/book.json',
                          label: 'Kosakata',
                        ),
                        _navTab(
                          context,
                          colors,
                          index: 2,
                          buttonKey: const Key('nav-rangkai'),
                          iconKey: const Key('tab-icon-layers'),
                          asset: 'assets/icons/layers.json',
                          label: 'Rangkai',
                        ),
                        _navTab(
                          context,
                          colors,
                          index: 3,
                          buttonKey: const Key('nav-profile'),
                          iconKey: const Key('tab-icon-avatar'),
                          asset: 'assets/icons/avatar.json',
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
