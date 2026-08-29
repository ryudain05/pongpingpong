import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/data/api_providers.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_pill.dart';
import '../../../shared/widgets/async_value_view.dart';

/// 수강생 - 탐색 홈 (연동 전)
class StudentExplorePage extends ConsumerStatefulWidget {
  const StudentExplorePage({super.key});

  @override
  ConsumerState<StudentExplorePage> createState() =>
      _StudentExplorePageState();
}

class _StudentExplorePageState extends ConsumerState<StudentExplorePage> {
  int _filter = 0;
  static const _filters = ['내 주변', '평일 오전', '주말'];

  @override
  Widget build(BuildContext context) {
    final clubs = ref.watch(clubsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.screenH,
                AppSpacing.screenH,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('탁구장 탐색', style: AppTypography.heading),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: '지역, 탁구장 이름으로 검색',
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, i) => AppPill(
                        label: _filters[i],
                        selected: _filter == i,
                        onTap: () => setState(() => _filter = i),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
            Expanded(
              child: AsyncValueView<List<Club>>(
                value: clubs,
                onRetry: () => ref.invalidate(clubsProvider),
                data: (list) => ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    0,
                    AppSpacing.screenH,
                    AppSpacing.screenH,
                  ),
                  itemCount: list.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) => _ClubCard(club: list[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClubCard extends StatelessWidget {
  const _ClubCard({required this.club});
  final Club club;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push('/student/club/${club.id}'),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.sports_tennis,
                color: AppColors.textSecondary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(club.name, style: AppTypography.bodyStrong),
                const SizedBox(height: AppSpacing.xs),
                Text(club.tagline, style: AppTypography.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}
