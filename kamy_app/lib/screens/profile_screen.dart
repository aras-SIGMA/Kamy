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
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final preferences = widget.controller.preferences;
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
            _ProfileTopBar(
              onEdit: _showNameDialog,
              onSettings: _showThemeDialog,
            ),
            const SizedBox(height: AppSpace.xl),
            _Header(preferences: preferences),
            const SizedBox(height: AppSpace.lg),
            FrostedCard(
              key: const Key('profile-summary'),
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpace.lg),
              radius: AppRadius.medium,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: AppSpace.xl,
                    backgroundColor: colors.primary,
                    child: Icon(
                      Icons.lock_outline,
                      size: AppText.subheading,
                      color: colors.textOnPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferensi lokal',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          'Tema, aksen, bahasa, dan ukuran teks tersimpan '
                          'di perangkat ini.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                      vertical: AppSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      'Lokal',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xxxl),
            const _GroupTitle(label: 'INFORMASI PROFIL'),
            const SizedBox(height: AppSpace.sm),
            _SettingRow(
              key: const Key('profile-name'),
              icon: Icons.badge_outlined,
              label: 'Nama tampilan',
              value: preferences.displayName,
              onTap: _showNameDialog,
            ),
            const SizedBox(height: AppSpace.sm),
            _SettingRow(
              key: const Key('profile-avatar'),
              icon: Icons.face_outlined,
              label: 'Avatar',
              value: _avatarLabel(preferences.avatar),
              onTap: _showAvatarDialog,
            ),
            const SizedBox(height: AppSpace.xxxl),
            const _GroupTitle(label: 'PENGATURAN'),
            const SizedBox(height: AppSpace.sm),
            _SettingRow(
              key: const Key('profile-theme'),
              icon: Icons.brightness_6_outlined,
              label: 'Tema aplikasi',
              value: preferences.theme == AppThemePreference.dark
                  ? 'Gelap'
                  : 'Terang',
              onTap: _showThemeDialog,
            ),
            const SizedBox(height: AppSpace.sm),
            _SettingRow(
              key: const Key('profile-accent'),
              icon: Icons.palette_outlined,
              label: 'Aksen',
              value: _accentLabel(preferences.accent),
              onTap: _showAccentDialog,
            ),
            const SizedBox(height: AppSpace.sm),
            _SettingRow(
              key: const Key('profile-text-scale'),
              icon: Icons.text_fields,
              label: 'Ukuran teks',
              value: _scaleLabel(preferences.textScale),
              onTap: _showTextScaleDialog,
            ),
            const SizedBox(height: AppSpace.sm),
            _SettingRow(
              key: const Key('profile-locale'),
              icon: Icons.language,
              label: 'Bahasa sistem',
              value: _localeLabel(preferences.locale),
              onTap: _showLocaleDialog,
            ),
            const SizedBox(height: AppSpace.xxxl),
            const _GroupTitle(label: 'DATA'),
            const SizedBox(height: AppSpace.sm),
            _SettingRow(
              key: const Key('profile-data'),
              icon: Icons.storage_outlined,
              label: 'Data',
              value: 'Info penyimpanan',
              onTap: _showDataDialog,
            ),
          ],
        );
      },
    );
  }

  void _showNameDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => _NameDialog(controller: widget.controller),
    );
  }

  void _showAvatarDialog() {
    showDialog<void>(
      context: context,
      builder: (context) {
        final preferences = widget.controller.preferences;
        return AlertDialog(
          key: const Key('avatar-dialog'),
          title: const Text('Avatar'),
          content: Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final entry in _avatars.entries)
                SettingsTile(
                  key: Key('avatar-${entry.key}'),
                  icon: entry.value,
                  selected: preferences.avatar == entry.key,
                  onTap: () {
                    widget.controller.setAvatar(entry.key);
                    Navigator.of(context).pop();
                  },
                  circle: true,
                ),
            ],
          ),
          actions: [
            TextButton(
              key: const Key('close-avatar'),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showThemeDialog() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final isDark =
                widget.controller.preferences.theme == AppThemePreference.dark;

            return AlertDialog(
              key: const Key('theme-dialog'),
              title: const Text('Tema aplikasi'),
              content: SwitchListTile(
                key: const Key('theme-switch'),
                title: const Text('Tema gelap'),
                subtitle: Text(isDark ? 'Aktif' : 'Nonaktif'),
                value: isDark,
                onChanged: (value) {
                  widget.controller.setTheme(
                    value ? AppThemePreference.dark : AppThemePreference.light,
                  );
                },
              ),
              actions: [
                TextButton(
                  key: const Key('close-theme'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAccentDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => _AccentDialog(controller: widget.controller),
    );
  }

  void _showTextScaleDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => _TextScaleDialog(controller: widget.controller),
    );
  }

  void _showLocaleDialog() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final isEnglish =
                widget.controller.preferences.locale ==
                LocalePreference.english;

            return AlertDialog(
              key: const Key('locale-dialog'),
              title: const Text('Bahasa sistem'),
              content: SwitchListTile(
                key: const Key('locale-switch'),
                title: Text(isEnglish ? 'English' : 'Indonesia'),
                subtitle: const Text('Nonaktif: Indonesia · Aktif: English'),
                value: isEnglish,
                onChanged: (value) {
                  widget.controller.setLocale(
                    value
                        ? LocalePreference.english
                        : LocalePreference.indonesian,
                  );
                },
              ),
              actions: [
                TextButton(
                  key: const Key('close-locale'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDataDialog() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          key: const Key('data-dialog'),
          title: const Text('Data'),
          content: const Text(
            'Kata dan cerita disimpan oleh Kamy; preferensi tampilan tersimpan '
            'lokal di perangkat dan tidak dikirim ke server.',
          ),
          actions: [
            TextButton(
              key: const Key('close-data'),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}

const Map<String, IconData> _avatars = {
  'person': Icons.person,
  'leaf': Icons.eco,
  'sun': Icons.wb_sunny,
  'star': Icons.star,
};

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({required this.onEdit, required this.onSettings});

  final VoidCallback onEdit;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleAction(
          actionKey: const Key('profile-header-edit'),
          icon: Icons.edit_outlined,
          label: 'Ubah nama tampilan',
          onTap: onEdit,
        ),
        Expanded(
          child: Center(
            child: Text(
              key: const Key('profile-title'),
              'Profil',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontSize: AppText.subheading),
            ),
          ),
        ),
        _CircleAction(
          actionKey: const Key('profile-header-settings'),
          icon: Icons.settings_outlined,
          label: 'Pengaturan tema',
          onTap: onSettings,
        ),
      ],
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.actionKey,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Key actionKey;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        key: actionKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: colors.border),
          ),
          child: Icon(icon, size: AppText.body, color: colors.textPrimary),
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Text(
      label,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        fontSize: AppText.caption,
        color: colors.textMuted,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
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
            _avatars[preferences.avatar] ?? Icons.person,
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
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
          decoration: BoxDecoration(
            color: colors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadius.medium),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: AppSpace.lg,
                backgroundColor: colors.surfaceSubtle,
                foregroundColor: colors.textPrimary,
                child: Icon(icon, size: AppText.body),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.bodyMedium),
                    Text(
                      value,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: AppText.subheading,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.controller});

  final PreferencesController controller;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: widget.controller.preferences.displayName,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('name-dialog'),
      title: const Text('Nama tampilan'),
      content: TextField(
        key: const Key('display-name-field'),
        controller: _name,
        decoration: const InputDecoration(
          labelText: 'Nama tampilan',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('close-name'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('save-name'),
          onPressed: () async {
            await widget.controller.setDisplayName(_name.text);
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _AccentDialog extends StatefulWidget {
  const _AccentDialog({required this.controller});

  final PreferencesController controller;

  @override
  State<_AccentDialog> createState() => _AccentDialogState();
}

class _AccentDialogState extends State<_AccentDialog> {
  late AccentPreference _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.controller.preferences.accent;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final previewTheme = buildAppTheme(
      theme: widget.controller.preferences.theme,
      accent: _draft,
    );
    final previewPalette = previewTheme.extension<AppPalette>()!;

    return AlertDialog(
      key: const Key('accent-dialog'),
      title: const Text('Aksen'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              key: const Key('accent-preview'),
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: previewPalette.primary,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Text(
                'Pratinjau aksen',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: previewPalette.textOnPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final accent in AccentPreference.values)
                  SettingsTile(
                    key: Key('accent-${accent.name}'),
                    label: _accentLabel(accent),
                    selected: _draft == accent,
                    onTap: () => setState(() => _draft = accent),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('cancel-accent'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('apply-accent'),
          onPressed: () async {
            await widget.controller.setAccent(_draft);
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          style: FilledButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.textOnPrimary,
          ),
          child: const Text('Terapkan'),
        ),
      ],
    );
  }
}

class _TextScaleDialog extends StatefulWidget {
  const _TextScaleDialog({required this.controller});

  final PreferencesController controller;

  @override
  State<_TextScaleDialog> createState() => _TextScaleDialogState();
}

class _TextScaleDialogState extends State<_TextScaleDialog> {
  late double _scale;

  @override
  void initState() {
    super.initState();
    _scale = widget.controller.preferences.textScale;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AlertDialog(
      key: const Key('text-scale-dialog'),
      title: const Text('Ukuran teks'),
      content: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aa Kamy — pratinjau teks',
              key: const Key('text-scale-preview'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: AppText.body * _scale,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final scale in UserPreferences.availableTextScales)
                  _TextScaleOption(
                    key: Key('text-scale-${_scaleKey(scale)}'),
                    scale: scale,
                    label: _scaleLabel(scale),
                    keyName: _scaleKey(scale),
                    selected: _scale == scale,
                    onTap: () async {
                      setState(() => _scale = scale);
                      await widget.controller.setTextScale(scale);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('close-text-scale'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}

class _TextScaleOption extends StatelessWidget {
  const _TextScaleOption({
    required super.key,
    required this.scale,
    required this.label,
    required this.keyName,
    required this.selected,
    required this.onTap,
  });

  final double scale;
  final String label;
  final String keyName;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final foreground = selected ? colors.textOnPrimary : colors.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppRadius.medium),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: Text(
                  'Aa',
                  key: Key('text-scale-sample-$keyName'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: AppText.body * scale,
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (selected)
                Icon(Icons.check, color: foreground, size: AppText.subheading),
            ],
          ),
        ),
      ),
    );
  }
}

String _avatarLabel(String value) {
  return switch (value) {
    'leaf' => 'Daun',
    'sun' => 'Matahari',
    'star' => 'Bintang',
    _ => 'Orang',
  };
}

String _accentLabel(AccentPreference value) {
  return switch (value) {
    AccentPreference.lime => 'Lime',
    AccentPreference.mint => 'Mint',
    AccentPreference.pink => 'Pink',
    AccentPreference.lavender => 'Lavender',
  };
}

String _scaleLabel(double value) {
  if (value == 0.9) return 'Kecil';
  if (value == 1.15) return 'Besar';
  return 'Sedang';
}

String _scaleKey(double value) {
  if (value == 0.9) return 'small';
  if (value == 1.15) return 'large';
  return 'normal';
}

String _localeLabel(LocalePreference value) {
  return switch (value) {
    LocalePreference.indonesian => 'Indonesia',
    LocalePreference.english => 'English',
  };
}
