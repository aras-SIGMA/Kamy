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
  final TextEditingController _language = TextEditingController();
  final TextEditingController _word = TextEditingController();
  final TextEditingController _meaning = TextEditingController();
  final TextEditingController _example = TextEditingController();

  String? _error;
  String? _success;

  @override
  void dispose() {
    for (final controller in [
      _language,
      _word,
      _meaning,
      _example,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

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

  Future<void> _save() async {
    final language = _language.text.trim();
    final word = _word.text.trim();
    final meaning = _meaning.text.trim();
    final example = _example.text.trim();

    if ([language, word, meaning, example].any((value) => value.isEmpty)) {
      setState(() {
        _error = 'Lengkapi semua kolom.';
        _success = null;
      });
      return;
    }

    setState(() => _success = null);

    await widget.controller.addWord(
      date: _date,
      word: WordInput(
        language: language,
        word: word,
        meaning: meaning,
        example: example,
      ),
    );
    if (widget.controller.error != null) {
      return;
    }

    for (final controller in [_language, _word, _meaning, _example]) {
      controller.clear();
    }
    if (mounted) {
      setState(() {
        _error = null;
        _success = 'Kata tersimpan.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final colors = context.appColors;
        final state = widget.controller.state;
        final words = state?.words ?? const <WordSnapshot>[];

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
            if (widget.controller.error != null || _error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: Text(
                  _error ?? widget.controller.error!,
                  key: const Key('word-error'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.danger,
                  ),
                ),
              ),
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
            Text(
              'Tambah kata',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpace.md),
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
            const SizedBox(height: AppSpace.lg),
            FilledButton(
              key: const Key('save-word'),
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.textOnPrimary,
              ),
              child: const Text('Simpan kata'),
            ),
            const SizedBox(height: AppSpace.xl),
            Text(
              'Pustaka kosakata (${words.length})',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            if (words.isEmpty)
              Text(
                'Belum ada kosakata.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              )
            else
              Column(
                key: const Key('word-list'),
                children: [
                  for (final item in words)
                    _WordTile(
                      key: ValueKey('word-item-${item.id}'),
                      word: item,
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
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
        color: colors.pastelLime,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count dari 5 kata hari ini',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: colors.textOnPastel,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            'Sisa protect ${protect?.remaining ?? 0} dari '
            '${protect?.limit ?? 5}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.textMutedOnPastel,
            ),
          ),
        ],
      ),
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

class _WordTile extends StatelessWidget {
  const _WordTile({required super.key, required this.word});

  final WordSnapshot word;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Card(
      key: const Key('word-tile'),
      color: colors.surfaceRaised,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${word.word} · ${word.language}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(word.meaning, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpace.xs),
            Text(
              word.example,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
