import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/colors.dart';
import '../../constants/strings.dart';
import '../../constants/size_constants.dart';
import '../../cubit/task_cubit.dart';
import '../widgets/empty_state.dart';

class InsightsTab extends StatelessWidget {
  const InsightsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        final cubit = context.read<TaskCubit>();

        final total = cubit.totalTasks;
        final completed = cubit.completedCount;
        final pending = cubit.pendingCount;
        final completionRate = total == 0 ? 0.0 : (completed / total.toDouble());

        final series = cubit.completedPerDay.entries.toList();

        if (total == 0) {
          return const EmptyState(
            title: kEmptyInsightsTitle,
            subtitle: kEmptyInsightsSubtitle,
            icon: Icons.insights_rounded,
          );
        }

        return _InsightsContent(
          total: total,
          completed: completed,
          pending: pending,
          completionRate: completionRate,
          dailyCompletion: series,
        );
      },
    );
  }
}

class _InsightsContent extends StatelessWidget {
  const _InsightsContent({
    required this.total,
    required this.completed,
    required this.pending,
    required this.completionRate,
    required this.dailyCompletion,
  });

  final int total;
  final int completed;
  final int pending;
  final double completionRate;
  final List<MapEntry<DateTime, int>> dailyCompletion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(label: kInsightsTotal, value: '$total', accent: kNeonCyan),
            ),
            const SizedBox(width: AppSizes.spacingMd),
            Expanded(
              child: _StatCard(label: kInsightsDone, value: '$completed', accent: kNeonGreen),
            ),
            const SizedBox(width: AppSizes.spacingMd),
            Expanded(
              child: _StatCard(label: kInsightsNew, value: '$pending', accent: kNeonYellow),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spacingLg),
        _StatCard(
          label: kInsightsCompletionRate,
          value: '${(completionRate * 100).toStringAsFixed(0)}%',
          accent: kNeonViolet,
          trailing: LinearProgressIndicator(
            value: completionRate.clamp(0, 1),
            minHeight: 6,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation(Color(0xFF7C4DFF)),
          ),
        ),
        const SizedBox(height: AppSizes.spacingLg),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              border: Border.all(color: kNeonCyan, width: AppSizes.cardBorderWidth),
              gradient: const LinearGradient(
                colors: [kCardSurface, kGradientDeep],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.all(AppSizes.statCardPadding),
            child: dailyCompletion.isEmpty
                ? Center(
                    child: Text(
                      kEmptyStreakMessage,
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  )
                : _DailyCompletionBars(dailyCompletion: dailyCompletion),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.accent, this.trailing});

  final String label;
  final String value;
  final Color accent;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSizes.statCardPadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.statCardRadius),
        border: Border.all(color: accent.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.3),
            blurRadius: 18,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          ),
        ],
        gradient: const LinearGradient(
          colors: [kCardSurface, kGradientDeep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(color: Colors.white60, letterSpacing: 1.2),
          ),
          const SizedBox(height: AppSizes.spacingXs),
          Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          if (trailing != null) ...[const SizedBox(height: AppSizes.spacingSm), trailing!],
        ],
      ),
    );
  }
}

class _DailyCompletionBars extends StatelessWidget {
  const _DailyCompletionBars({required this.dailyCompletion});

  final List<MapEntry<DateTime, int>> dailyCompletion;

  @override
  Widget build(BuildContext context) {
    final maxValue = dailyCompletion.fold<int>(0, (prev, e) => e.value > prev ? e.value : prev);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          kInsightsCompletedPerDay,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: AppSizes.spacingMd),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < dailyCompletion.length; i++) ...[
                _SingleBar(
                  date: dailyCompletion[i].key,
                  value: dailyCompletion[i].value,
                  maxValue: maxValue,
                ),
                if (i != dailyCompletion.length - 1) const SizedBox(width: AppSizes.spacingSm),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SingleBar extends StatelessWidget {
  const _SingleBar({required this.date, required this.value, required this.maxValue});

  final DateTime date;
  final int value;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final heightFactor = maxValue == 0 ? 0.0 : (value / maxValue.toDouble()).clamp(0, 1);

    final label = '${date.day}/${date.month}';

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            flex: 8,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 80 * heightFactor + 10,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSizes.spacingSm * 1.33),
                  gradient: const LinearGradient(
                    colors: [kNeonCyan, kNeonViolet],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  boxShadow: const [
                    BoxShadow(color: kNeonCyanShadow, blurRadius: 18, offset: Offset(0, 6)),
                  ],
                ),
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spacingXs,
                    vertical: AppSizes.spacingXs,
                  ),
                  child: Text(
                    '$value',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacingSm),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ],
      ),
    );
  }
}
