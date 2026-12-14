import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/frosted_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final AppStateController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final state = controller.state;
        final colors = context.appColors;

        return ListView(
          key: const Key('screen-beranda'),
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xxl,
            AppSpace.lg,
            AppSpace.xxl,
            AppSpace.xxxl,
          ),
          children: [
            if (controller.isLoading)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.lg),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: colors.primary,
                ),
              ),
            if (controller.error != null)
              _ErrorBanner(message: controller.error!),
            if (state != null) ...[
              _Header(date: state.date, streak: state.streak),
              const SizedBox(height: AppSpace.xxl),
              _ProgressCard(state: state),
              const SizedBox(height: AppSpace.xl),
              _DebtsSection(debts: state.debts),
              const SizedBox(height: AppSpace.md),
              _ArchiveSection(items: state.archive),
            ] else if (controller.error == null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.xl),
                child: Text(
                  'Menyiapkan data...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      key: const Key('home-error'),
      margin: const EdgeInsets.only(bottom: AppSpace.lg),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: colors.danger),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: colors.danger,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.date, required this.streak});

  final String date;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      key: const Key('home-streak'),
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, hari ini',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                date,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(
            'Streak $streak',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.textOnPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.state});

  final AppState? state;

  @override
  Widget build(BuildContext context) {
    final today = state?.date ?? '';
    final wordCount =
        state?.words.where((item) => item.addedOn == today).length ?? 0;
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Container(
      key: const Key('home-progress'),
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
            'Progres hari ini',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textMutedOnPastel,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            '$wordCount dari 5 kata',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.textOnPastel,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Sisa protect ${state?.protect.remaining ?? 0} dari '
            '${state?.protect.limit ?? 5}',
            key: const Key('home-protect'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textMutedOnPastel,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: wordCount / 5,
              minHeight: 6,
              backgroundColor: colors.surfaceInverse.withValues(alpha: 0.6),
              color: colors.textPrimary,
            ),
          ),
          if (state?.day?.story != null) ...[
            const SizedBox(height: AppSpace.md),
            Text(
              state!.day!.story,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textOnPastel,
              ),
            ),
          ] else if (state != null && wordCount == 0)
            Padding(
              key: const Key('home-empty'),
              padding: const EdgeInsets.only(top: AppSpace.md),
              child: Text(
                'Belum ada kata tercatat hari ini.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textMutedOnPastel,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DebtsSection extends StatelessWidget {
  const _DebtsSection({required this.debts});

  final List<DebtSnapshot> debts;

  @override
  Widget build(BuildContext context) {
    return _ListSection(
      key: const Key('debts-section'),
      title: 'Utang',
      count: debts.length,
      emptyText: 'Tidak ada utang.',
      rows: [
        for (final debt in debts)
          _ListRow(
            word: debt.word,
            caption: 'Gagal ${debt.failedOn}',
          ),
      ],
    );
  }
}

class _ArchiveSection extends StatelessWidget {
  const _ArchiveSection({required this.items});

  final List<ArchivedDebtSnapshot> items;

  @override
  Widget build(BuildContext context) {
    return _ListSection(
      key: const Key('archive-section'),
      title: 'Arsip',
      count: items.length,
      emptyText: 'Belum ada arsip.',
      rows: [
        for (final item in items)
          _ListRow(
            word: item.word,
            caption: 'Diarsipkan ${item.archivedOn}',
          ),
      ],
    );
  }
}

class _ListSection extends StatelessWidget {
  const _ListSection({
    required super.key,
    required this.title,
    required this.count,
    required this.emptyText,
    required this.rows,
  });

  final String title;
  final int count;
  final String emptyText;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: colors.border),
      child: ExpansionTile(
        title: Text(
          '$title ($count)',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
        children:
            rows.isEmpty
                ? [
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.md),
                    child: Text(
                      emptyText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ]
                : rows,
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.word, required this.caption});

  final String word;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
      title: Text(word),
      subtitle: Text(
        caption,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: colors.textMuted,
          fontSize: AppText.caption,
        ),
      ),
    );
  }
}
