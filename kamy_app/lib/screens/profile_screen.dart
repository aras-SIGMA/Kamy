import 'package:flutter/material.dart';

import '../data/preferences.dart';
import '../theme/app_theme.dart';
import '../widgets/frosted_card.dart';
import '../widgets/settings_tile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.controller});

  final PreferencesController controller;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.controller.preferences.displayName,
    );
    widget.controller.addListener(_syncName);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncName);
    _nameController.dispose();
    super.dispose();
  }

  void _syncName() {
    final name = widget.controller.preferences.displayName;
    if (_nameController.text != name) {
      _nameController.text = name;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final preferences = widget.controller.preferences;
        final theme = Theme.of(context);
        final colors = context.appColors;

        return ListView(
          key: const Key('screen-profil'),
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xxl,
            AppSpace.lg,
            AppSpace.xxl,
            AppSpace.xxxl,
          ),
          children: [
            _Header(preferences: preferences),
            const SizedBox(height: AppSpace.xxxl),
            _PreferenceGroup(
              title: 'Akun',
              children: [
                TextField(
                  key: const Key('display-name-field'),
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama tampilan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('save-name'),
                    onPressed: () {
                      widget.controller.setDisplayName(_nameController.text);
                    },
                    child: const Text('Simpan nama'),
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                const Text('Avatar'),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.sm,
                  children: [
                    SettingsTile(
                      key: const Key('avatar-person'),
                      icon: Icons.person,
                      selected: preferences.avatar == 'person',
                      onTap: () => widget.controller.setAvatar('person'),
                      circle: true,
                    ),
                    SettingsTile(
                      key: const Key('avatar-leaf'),
                      icon: Icons.eco,
                      selected: preferences.avatar == 'leaf',
                      onTap: () => widget.controller.setAvatar('leaf'),
                      circle: true,
                    ),
                    SettingsTile(
                      key: const Key('avatar-sun'),
                      icon: Icons.wb_sunny,
                      selected: preferences.avatar == 'sun',
                      onTap: () => widget.controller.setAvatar('sun'),
                      circle: true,
                    ),
                    SettingsTile(
                      key: const Key('avatar-star'),
                      icon: Icons.star,
                      selected: preferences.avatar == 'star',
                      onTap: () => widget.controller.setAvatar('star'),
                      circle: true,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xxl),
            _PreferenceGroup(
              title: 'Tampilan',
              children: [
                const Text('Tema'),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.sm,
                  children: [
                    SettingsTile(
                      key: const Key('theme-light'),
                      label: 'Terang',
                      selected: preferences.theme == AppThemePreference.light,
                      onTap: () {
                        widget.controller.setTheme(AppThemePreference.light);
                      },
                    ),
                    SettingsTile(
                      key: const Key('theme-dark'),
                      label: 'Gelap',
                      selected: preferences.theme == AppThemePreference.dark,
                      onTap: () {
                        widget.controller.setTheme(AppThemePreference.dark);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                const Text('Aksen'),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    SettingsTile(
                      key: const Key('accent-lime'),
                      label: 'Lime',
                      selected: preferences.accent == AccentPreference.lime,
                      onTap: () {
                        widget.controller.setAccent(AccentPreference.lime);
                      },
                    ),
                    SettingsTile(
                      key: const Key('accent-mint'),
                      label: 'Mint',
                      selected: preferences.accent == AccentPreference.mint,
                      onTap: () {
                        widget.controller.setAccent(AccentPreference.mint);
                      },
                    ),
                    SettingsTile(
                      key: const Key('accent-pink'),
                      label: 'Pink',
                      selected: preferences.accent == AccentPreference.pink,
                      onTap: () {
                        widget.controller.setAccent(AccentPreference.pink);
                      },
                    ),
                    SettingsTile(
                      key: const Key('accent-lavender'),
                      label: 'Lavender',
                      selected: preferences.accent == AccentPreference.lavender,
                      onTap: () {
                        widget.controller.setAccent(AccentPreference.lavender);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                const Text('Ukuran teks'),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.sm,
                  children: [
                    SettingsTile(
                      key: const Key('text-scale-small'),
                      label: 'Kecil',
                      selected: preferences.textScale == 0.9,
                      onTap: () => widget.controller.setTextScale(0.9),
                    ),
                    SettingsTile(
                      key: const Key('text-scale-normal'),
                      label: 'Normal',
                      selected: preferences.textScale == 1.0,
                      onTap: () => widget.controller.setTextScale(1.0),
                    ),
                    SettingsTile(
                      key: const Key('text-scale-large'),
                      label: 'Besar',
                      selected: preferences.textScale == 1.15,
                      onTap: () => widget.controller.setTextScale(1.15),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                const Text('Bahasa tampilan'),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    SettingsTile(
                      key: const Key('locale-system'),
                      label: 'Ikuti sistem',
                      selected: preferences.locale == LocalePreference.system,
                      onTap: () {
                        widget.controller.setLocale(LocalePreference.system);
                      },
                    ),
                    SettingsTile(
                      key: const Key('locale-indonesian'),
                      label: 'Indonesia',
                      selected:
                          preferences.locale == LocalePreference.indonesian,
                      onTap: () {
                        widget.controller.setLocale(
                          LocalePreference.indonesian,
                        );
                      },
                    ),
                    SettingsTile(
                      key: const Key('locale-english'),
                      label: 'English',
                      selected: preferences.locale == LocalePreference.english,
                      onTap: () {
                        widget.controller.setLocale(LocalePreference.english);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  'Bahasa kata yang dicatat tetap bebas dan bisa campur.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xxl),
            _PreferenceGroup(
              title: 'Data',
              children: [
                Text(
                  'Kata dan cerita disimpan oleh kamy dev; preferensi tampilan '
                  'tersimpan lokal di perangkat dan tidak dikirim ke server.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.preferences});

  final UserPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        CircleAvatar(
          radius: AppSpace.xxl + AppSpace.sm,
          backgroundColor: colors.primary,
          child: Icon(
            _avatarIcon(preferences.avatar),
            size: AppText.heading,
            color: colors.textOnPrimary,
          ),
        ),
        const SizedBox(width: AppSpace.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                preferences.displayName,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Catatan kosakata harianmu',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreferenceGroup extends StatelessWidget {
  const _PreferenceGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: AppText.caption,
            color: colors.textMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppSpace.md),
        ...children,
      ],
    );
  }
}

IconData _avatarIcon(String value) {
  switch (value) {
    case 'leaf':
      return Icons.eco;
    case 'sun':
      return Icons.wb_sunny;
    case 'star':
      return Icons.star;
    default:
      return Icons.person;
  }
}
