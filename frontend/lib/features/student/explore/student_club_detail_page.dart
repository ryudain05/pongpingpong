import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/data/api_providers.dart';
import '../../../shared/models/dto.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_value_view.dart';

/// 수강생 - 탁구장 상세
class StudentClubDetailPage extends ConsumerWidget {
  const StudentClubDetailPage({super.key, required this.clubId});

  final String clubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = int.tryParse(clubId) ?? 0;
    final detail = ref.watch(clubDetailProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('탁구장 상세')),
      body: AsyncValueView<ClubDetail>(
        value: detail,
        onRetry: () => ref.invalidate(clubDetailProvider(id)),
        data: (d) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          children: [
            Container(
              height: 160,
              decoration: const BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.sports_tennis,
                  size: 48, color: AppColors.textTertiary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(d.club.name, style: AppTypography.heading),
            const SizedBox(height: AppSpacing.xs),
            Text(
              d.club.tagline,
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),
            const _SectionTitle('소개'),
            const SizedBox(height: AppSpacing.sm),
            Text(
              d.intro,
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),
            const _SectionTitle('강사'),
            const SizedBox(height: AppSpacing.sm),
            ...d.coaches.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _CoachItem(coach: c),
                )),
            const SizedBox(height: AppSpacing.xl),
            const _SectionTitle('레슨플랜'),
            const SizedBox(height: AppSpacing.sm),
            ...d.plans.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _PlanItem(plan: p),
                )),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.phone, size: 18),
                label: const Text('전화 문의하기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTypography.bodyStrong);
}

class _CoachItem extends StatelessWidget {
  const _CoachItem({required this.coach});
  final Coach coach;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primarySurface,
            child: Icon(Icons.person, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coach.name,
                  style: AppTypography.bodySm
                      .copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(coach.career, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanItem extends StatelessWidget {
  const _PlanItem({required this.plan});
  final LessonPlan plan;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(plan.detail, style: AppTypography.bodySm),
          Text(
            '${_formatPrice(plan.monthlyPrice)}원',
            style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  String _formatPrice(int price) {
    final s = price.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
