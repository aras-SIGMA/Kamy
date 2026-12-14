import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';

class RangkaiScreen extends StatefulWidget {
  const RangkaiScreen({super.key, required this.controller});

  final AppStateController controller;

  @override
  State<RangkaiScreen> createState() => _RangkaiScreenState();
}

class _RangkaiScreenState extends State<RangkaiScreen> {
  final TextEditingController _story = TextEditingController();
  final TextEditingController _answer = TextEditingController();
  final Set<int> _selectedIds = <int>{};

  String? _error;
  String? _storySaved;
  String? _feedback;
  bool _seeded = false;
  bool _hasInput = false;

  @override
  void initState() {
    super.initState();
    _story.addListener(_markDirty);
    _answer.addListener(_markDirty);
    widget.controller.addListener(_seedFromState);
    _seedFromState();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_seedFromState);
    _story.removeListener(_markDirty);
    _answer.removeListener(_markDirty);
    _story.dispose();
    _answer.dispose();
    super.dispose();
  }

  void _markDirty() => _hasInput = true;

  void _seedFromState() {
    if (_seeded || _hasInput) {
      return;
    }
    final day = widget.controller.state?.day;
    if (day == null) {
      return;
    }
    _story.text = day.story;
    _selectedIds
      ..clear()
      ..addAll(day.wordIds);
    _seeded = true;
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

  Future<void> _saveStory() async {
    final story = _story.text.trim();
    if (_selectedIds.isEmpty || story.isEmpty) {
      setState(() {
        _error = 'Pilih kata dan isi cerita.';
        _storySaved = null;
      });
      return;
    }

    setState(() => _storySaved = null);

    await widget.controller.saveRangkai(
      date: _date,
      wordIds: _selectedIds.toList(),
      story: story,
    );
    if (widget.controller.error != null) {
      return;
    }
    if (mounted) {
      setState(() {
        _error = null;
        _storySaved = 'Cerita tersimpan.';
      });
    }
  }

  Future<void> _submitAnswer() async {
    final answer = _answer.text.trim();
    if (answer.isEmpty) {
      setState(() => _feedback = 'Isi jawaban dulu.');
      return;
    }

    setState(() => _feedback = null);

    await widget.controller.answerQuiz(answer: answer);
    if (widget.controller.error != null) {
      return;
    }
    _answer.clear();
    if (mounted) {
      setState(() => _feedback = 'Jawaban dikirim.');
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
        final quiz = state?.quiz;

        return ListView(
          key: const Key('screen-rangkai'),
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
                  key: const Key('rangkai-error'),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.danger),
                ),
              ),
            Text(
              'Pilih kata',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpace.md),
            if (words.isEmpty)
              Text(
                'Belum ada kata untuk dirangkai.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.textMuted),
              )
            else
              Column(
                key: const Key('word-picker'),
                children: [
                  for (final word in words)
                    CheckboxListTile(
                      key: ValueKey('word-option-${word.id}'),
                      value: _selectedIds.contains(word.id),
                      onChanged: (selected) {
                        setState(() {
                          _hasInput = true;
                          if (selected == true) {
                            _selectedIds.add(word.id);
                          } else {
                            _selectedIds.remove(word.id);
                          }
                        });
                      },
                      title: Text('${word.word} · ${word.language}'),
                      subtitle: Text(
                        word.meaning,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: AppSpace.lg),
            TextField(
              key: const Key('field-story'),
              controller: _story,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Cerita',
                hintText: 'Rangkai kata pilihan menjadi cerita',
                filled: true,
                fillColor: colors.surfaceRaised,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: BorderSide(color: colors.border),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            FilledButton(
              key: const Key('save-story'),
              onPressed: _saveStory,
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.textOnPrimary,
              ),
              child: const Text('Simpan cerita'),
            ),
            if (_storySaved != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Text(_storySaved!, key: const Key('story-saved')),
              ),
            const SizedBox(height: AppSpace.xl),
            if (quiz == null)
              Text(
                'Simpan cerita untuk membuka tes.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              )
            else
              _QuizCard(
                prompt: quiz.prompt,
                answer: _answer,
                feedback: _feedback,
                onSubmit: _submitAnswer,
              ),
          ],
        );
      },
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.prompt,
    required this.answer,
    required this.feedback,
    required this.onSubmit,
  });

  final String prompt;
  final TextEditingController answer;
  final String? feedback;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      key: const Key('quiz-section'),
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: colors.pastelMint,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tes',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.textMutedOnPastel,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            prompt,
            key: const Key('quiz-prompt'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: colors.textOnPastel,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            key: const Key('field-answer'),
            controller: answer,
            decoration: InputDecoration(
              labelText: 'Jawaban',
              filled: true,
              fillColor: colors.surfaceRaised,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: BorderSide(color: colors.border),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          FilledButton(
            key: const Key('submit-answer'),
            onPressed: onSubmit,
            style: FilledButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.textOnPrimary,
            ),
            child: const Text('Kirim jawaban'),
          ),
          if (feedback != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.sm),
              child: Text(
                feedback!,
                key: const Key('quiz-feedback'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textOnPastel,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
