import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/data/api_providers.dart';
import '../../../shared/models/models.dart';
import '../../../shared/utils/date_format.dart';
import '../../../shared/widgets/app_card.dart';

/// 수강생 - 보강요청 완료
class StudentMakeupDonePage extends ConsumerWidget {
  const StudentMakeupDonePage({super.key, this.lesson});

  final Lesson? lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final confirmed = lesson;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.successSurface,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child:
                    const Icon(Icons.check, color: AppColors.success, size: 32),
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text('보강이 확정되었습니다', style: AppTypography.heading),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '강사에게 확정 알림이 전송되었습니다',
                style: AppTypography.bodySm
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (confirmed != null)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormatKo.fullDateTime(confirmed.dateTime),
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${confirmed.coachName} · ${confirmed.clubName}',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              const Spacer(flex: 3),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    // 홈/마이페이지 데이터 갱신 후 이동
                    ref.invalidate(homeSummaryProvider);
                    ref.invalidate(myPageProvider);
                    context.go('/student/home');
                  },
                  child: const Text('홈으로 돌아가기'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
