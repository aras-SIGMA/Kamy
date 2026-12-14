import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({super.key, required this.controller});

  final AppStateController controller;

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  String? _selectedLanguage;
  String? _success;

  String get _date {
    final state = widget.controller.state;
    if (state != null) {
      return state.date;
    }
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _openAddWord({String language = ''}) async {
    setState(() => _success = null);

    final savedLanguage = await showDialog<String>(
      context: context,
      builder: (context) {
        return Theme(
          data: Theme.of(context)
              .copyWith(textTheme: _vocabularyTextTheme(context)),
          child: _AddWordDialog(
            controller: widget.controller,
            initialLanguage: language,
            date: _date,
          ),
        );
      },
    );
    if (savedLanguage == null || !mounted) {
      return;
    }

    setState(() {
      _selectedLanguage = savedLanguage;
      _success = 'Kata tersimpan.';
    });
  }

  void _showWordDetail(WordSnapshot word) {
    showDialog<void>(
      context: context,
      builder: (context) => Theme(
        data: Theme.of(context)
            .copyWith(textTheme: _vocabularyTextTheme(context)),
        child: _WordDetailDialog(word: word),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context)
          .copyWith(textTheme: _vocabularyTextTheme(context)),
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final colors = context.appColors;
          final state = widget.controller.state;
          final words = state?.words ?? const <WordSnapshot>[];
          final languages = _languagesFrom(words);
          final selected =
              _selectedLanguage != null && languages.contains(_selectedLanguage)
              ? _selectedLanguage
              : null;

          if (selected != null) {
            return _languagePage(
              colors: colors,
              language: selected,
              words: words.where((item) => item.language == selected).toList(),
            );
          }

          return ListView(
            key: const Key('screen-kosakata'),
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xxl,
              AppSpace.lg,
              AppSpace.xxl,
              AppSpace.xxxl,
            ),
            children: [
              if (widget.controller.isLoading)
                LinearProgressIndicator(minHeight: 2, color: colors.primary),
              if (_success != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.md),
                  child: Text(
                    _success!,
                    key: const Key('word-saved'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              _ProgressCard(state: state),
              const SizedBox(height: AppSpace.xl),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Bahasa',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Pilih bahasa untuk melihat kosakatanya.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.textMuted),
              ),
              const SizedBox(height: AppSpace.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('add-language'),
                  onPressed: () => _openAddWord(),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.textOnPrimary,
                  ),
                  icon: const Icon(Icons.add, size: AppText.subheading),
                  label: const Text('Tambah bahasa'),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              if (languages.isEmpty)
                Text(
                  'Belum ada kosakata.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.textMuted),
                )
              else
                Column(
                  key: const Key('language-list'),
                  children: [
                    for (final language in languages)
                      _LanguageCard(
                        key: Key('language-card-$language'),
                        language: language,
                        count: words
                            .where((item) => item.language == language)
                            .length,
                        onTap: () =>
                            setState(() => _selectedLanguage = language),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _languagePage({
    required AppPalette colors,
    required String language,
    required List<WordSnapshot> words,
  }) {
    return ListView(
      key: Key('language-page-$language'),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xxl,
        AppSpace.lg,
        AppSpace.xxl,
        AppSpace.xxxl,
      ),
      children: [
        if (widget.controller.isLoading)
          LinearProgressIndicator(minHeight: 2, color: colors.primary),
        if (_success != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: Text(
              _success!,
              key: const Key('word-saved'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        Row(
          children: [
            IconButton(
              key: const Key('back-to-languages'),
              onPressed: () => setState(() {
                _selectedLanguage = null;
                _success = null;
              }),
              icon: const Icon(Icons.arrow_back),
              color: colors.textPrimary,
              tooltip: 'Kembali ke daftar bahasa',
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Text(
                'Kosakata $language',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          '${words.length} kata tersimpan.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: AppSpace.lg),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('add-word'),
            onPressed: () => _openAddWord(language: language),
            style: FilledButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.textOnPrimary,
            ),
            icon: const Icon(Icons.add, size: AppText.subheading),
            label: const Text('Tambah kata'),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        if (words.isEmpty)
          Text(
            'Belum ada kosakata dalam bahasa ini.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.textMuted),
          )
        else
          Column(
            key: const Key('word-list'),
            children: [
              for (final word in words)
                _WordCard(
                  key: ValueKey('word-card-${word.id}'),
                  word: word,
                  onTap: () => _showWordDetail(word),
                ),
            ],
          ),
      ],
    );
  }
}

List<String> _languagesFrom(List<WordSnapshot> words) {
  final seen = <String>{};
  final languages = <String>[];
  for (final word in words) {
    if (seen.add(word.language)) {
      languages.add(word.language);
    }
  }
  return languages;
}

TextTheme _vocabularyTextTheme(BuildContext context) {
  final base = Theme.of(context).textTheme;

  TextStyle? manrope(TextStyle? style, {double weight = 400}) {
    return style?.copyWith(
      fontFamily: AppText.fontBody,
      fontVariations: <FontVariation>[FontVariation('wght', weight)],
    );
  }

  return base.copyWith(
    bodyLarge: manrope(base.bodyLarge),
    bodyMedium: manrope(base.bodyMedium),
    bodySmall: manrope(base.bodySmall),
    labelLarge: manrope(base.labelLarge, weight: 600),
  );
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.state});

  final AppState? state;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final today = state?.date ?? '';
    final count =
        state?.words.where((item) => item.addedOn == today).length ?? 0;
    final protect = state?.protect;

    return Container(
      key: const Key('vocabulary-progress'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: colors.cardPurple,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count dari 5 kata hari ini',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: colors.textOnPastel),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            'Sisa protect ${protect?.remaining ?? 0} dari '
            '${protect?.limit ?? 5}',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.textMutedOnPastel),
          ),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required super.key,
    required this.language,
    required this.count,
    required this.onTap,
  });

  final String language;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Card(
      color: colors.surfaceRaised,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: AppSpace.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primary,
          foregroundColor: colors.textOnPrimary,
          child: const Icon(Icons.translate, size: AppText.subheading),
        ),
        title: Text(
          language,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '$count kata',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Icon(Icons.chevron_right, color: colors.textMuted),
        onTap: onTap,
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({
    required super.key,
    required this.word,
    required this.onTap,
  });

  final WordSnapshot word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Card(
      color: colors.surfaceRaised,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: AppSpace.sm),
      child: ListTile(
        title: Text(
          word.word,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          word.meaning,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textMuted),
        ),
        trailing: Icon(Icons.chevron_right, color: colors.textMuted),
        onTap: onTap,
      ),
    );
  }
}

class _WordDetailDialog extends StatelessWidget {
  const _WordDetailDialog({required this.word});

  final WordSnapshot word;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return AlertDialog(
      key: const Key('word-detail-dialog'),
      title: Text(word.word),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bahasa: ${word.language}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(
              'Pengertian',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              word.meaning,
              key: const Key('detail-meaning'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpace.lg),
            Text(
              'Contoh penggunaan',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              word.example,
              key: const Key('detail-example'),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('close-detail'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}

class _AddWordDialog extends StatefulWidget {
  const _AddWordDialog({
    required this.controller,
    required this.initialLanguage,
    required this.date,
  });

  final AppStateController controller;
  final String initialLanguage;
  final String date;

  @override
  State<_AddWordDialog> createState() => _AddWordDialogState();
}

class _AddWordDialogState extends State<_AddWordDialog> {
  late final TextEditingController _language;
  late final TextEditingController _word;
  late final TextEditingController _meaning;
  late final TextEditingController _example;
  String? _error;

  @override
  void initState() {
    super.initState();
    _language = TextEditingController(text: widget.initialLanguage);
    _word = TextEditingController();
    _meaning = TextEditingController();
    _example = TextEditingController();
  }

  @override
  void dispose() {
    for (final controller in [_language, _word, _meaning, _example]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final language = _language.text.trim();
    final word = _word.text.trim();
    final meaning = _meaning.text.trim();
    final example = _example.text.trim();

    if ([language, word, meaning, example].any((value) => value.isEmpty)) {
      setState(() => _error = 'Lengkapi semua kolom.');
      return;
    }

    setState(() => _error = null);
    await widget.controller.addWord(
      date: widget.date,
      word: WordInput(
        language: language,
        word: word,
        meaning: meaning,
        example: example,
      ),
    );
    if (widget.controller.error != null || !mounted) {
      return;
    }

    Navigator.of(context).pop(language);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('add-word-dialog'),
      title: const Text('Tambah kosakata'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final colors = context.appColors;
            final error = _error ?? widget.controller.error;

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: Text(
                        error,
                        key: const Key('word-error'),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.danger),
                      ),
                    ),
                  _LabeledField(
                    fieldKey: const Key('field-language'),
                    label: 'Bahasa',
                    controller: _language,
                    hint: 'Inggris, 日本語, ...',
                  ),
                  const SizedBox(height: AppSpace.md),
                  _LabeledField(
                    fieldKey: const Key('field-word'),
                    label: 'Kata',
                    controller: _word,
                    hint: 'Kata yang ingin disimpan',
                  ),
                  const SizedBox(height: AppSpace.md),
                  _LabeledField(
                    fieldKey: const Key('field-meaning'),
                    label: 'Pengertian',
                    controller: _meaning,
                    hint: 'Arti kata',
                  ),
                  const SizedBox(height: AppSpace.md),
                  _LabeledField(
                    fieldKey: const Key('field-example'),
                    label: 'Contoh penggunaan',
                    controller: _example,
                    hint: 'Kalimat contoh',
                    maxLines: 3,
                  ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          key: const Key('cancel-add-word'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('save-word'),
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: context.appColors.primary,
            foregroundColor: context.appColors.textOnPrimary,
          ),
          child: const Text('Simpan kata'),
        ),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return TextField(
      key: fieldKey,
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: colors.surfaceRaised,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: BorderSide(color: colors.border),
        ),
      ),
    );
  }
}
