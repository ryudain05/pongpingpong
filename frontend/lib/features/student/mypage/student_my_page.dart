import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/data/api_providers.dart';
import '../../../shared/models/dto.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../auth/presentation/auth_providers.dart';

/// 수강생 - 마이페이지 (연동 후)
class StudentMyPage extends ConsumerWidget {
  const StudentMyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myPage = ref.watch(myPageProvider);

    return Scaffold(
      body: SafeArea(
        child: AsyncValueView<MyPageData>(
          value: myPage,
          onRetry: () => ref.invalidate(myPageProvider),
          data: (mp) => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenH),
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primarySurface,
                    child:
                        Icon(Icons.person, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mp.name, style: AppTypography.subtitle),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        mp.phone ?? '',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                '연동된 탁구장 (${mp.enrollments.length}곳)',
                style: AppTypography.bodyStrong,
              ),
              const SizedBox(height: AppSpacing.md),
              ...mp.enrollments.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _EnrollmentCard(enrollment: e),
                  )),
              const SizedBox(height: AppSpacing.xl),
              const _MenuItem(label: '알림 설정'),
              const _MenuItem(label: '이용약관'),
              const _MenuItem(label: '고객센터'),
              _MenuItem(
                label: '로그아웃',
                onTap: () =>
                    ref.read(authNotifierProvider.notifier).logout(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EnrollmentCard extends StatelessWidget {
  const _EnrollmentCard({required this.enrollment});
  final EnrollmentInfo enrollment;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(enrollment.clubName, style: AppTypography.subtitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '담당 강사 · ${enrollment.coachName}',
            style:
                AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            '레슨플랜 · ${enrollment.planDetail}',
            style:
                AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTypography.body),
            const Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
