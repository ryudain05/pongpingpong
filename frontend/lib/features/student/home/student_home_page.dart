import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/data/api_providers.dart';
import '../../../shared/models/dto.dart';
import '../../../shared/models/models.dart';
import '../../../shared/utils/date_format.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_pill.dart';
import '../../../shared/widgets/async_value_view.dart';

/// 수강생 - 홈 (연동 후, 레슨일정)
class StudentHomePage extends ConsumerStatefulWidget {
  const StudentHomePage({super.key});

  @override
  ConsumerState<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends ConsumerState<StudentHomePage> {
  int _clubFilter = 0; // 0=전체

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeSummaryProvider);

    return Scaffold(
      body: SafeArea(
        child: AsyncValueView<HomeSummary>(
          value: home,
          onRetry: () => ref.invalidate(homeSummaryProvider),
          data: (h) => _buildContent(h),
        ),
      ),
    );
  }

  Widget _buildContent(HomeSummary h) {
    final clubNames = <String>[
      '전체',
      ...{for (final l in h.weekLessons) l.clubName},
    ];
    if (_clubFilter >= clubNames.length) _clubFilter = 0;

    final lessons = _clubFilter == 0
        ? h.weekLessons
        : h.weekLessons
            .where((l) => l.clubName == clubNames[_clubFilter])
            .toList();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenH),
      children: [
        Text('안녕하세요, ${h.studentName}님', style: AppTypography.subtitle),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '다니고 있는 탁구장 ${h.enrollmentCount}곳',
          style:
              AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: clubNames.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, i) => AppPill(
              label: clubNames[i],
              selected: _clubFilter == i,
              onTap: () => setState(() => _clubFilter = i),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (h.nextLesson != null) _NextLessonCard(lesson: h.nextLesson!),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: '이번달 보강 가능',
                value: '${h.makeupUsed}/${h.makeupTotal}회',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                label: '이번달 진행 레슨',
                value: '${h.monthlyLessonCount}회',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const Text('이번주 일정', style: AppTypography.bodyStrong),
        const SizedBox(height: AppSpacing.md),
        ...lessons.map(
          (l) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _WeekLessonItem(lesson: l),
          ),
        ),
      ],
    );
  }
}

class _NextLessonCard extends StatelessWidget {
  const _NextLessonCard({required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.primary,
      borderColor: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '다음 레슨',
            style: TextStyle(fontSize: 12, color: AppColors.primarySurface),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            DateFormatKo.fullDateTime(lesson.dateTime),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${lesson.coachName} · ${lesson.clubName}',
            style:
                const TextStyle(fontSize: 13, color: AppColors.primarySurface),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: AppTypography.stat),
        ],
      ),
    );
  }
}

class _WeekLessonItem extends StatelessWidget {
  const _WeekLessonItem({required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                DateFormatKo.weekday(lesson.dateTime),
                style: AppTypography.captionSm,
              ),
              Text(
                '${lesson.dateTime.day}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson.clubName, style: AppTypography.captionSm),
                const SizedBox(height: 2),
                Text(
                  DateFormatKo.time(lesson.dateTime),
                  style: AppTypography.bodySm,
                ),
              ],
            ),
          ),
          if (lesson.type == LessonType.makeup)
            const AppTag(label: '보강')
          else
            const AppTag(
              label: '정규레슨',
              color: AppColors.primary,
              surface: AppColors.primarySurface,
            ),
        ],
      ),
    );
  }
}
