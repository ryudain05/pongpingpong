import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/data/api_providers.dart';
import '../../../shared/data/api_repository.dart';
import '../../../shared/models/dto.dart';
import '../../../shared/models/models.dart';
import '../../../shared/utils/date_format.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_value_view.dart';

/// 수강생 - 보강요청 (후보선택 → 확정 → 낙관적 검증).
/// 확정 시 서버가 409(선점)를 반환하면 실패 배너를 노출하고 슬롯 목록을 갱신한다.
class StudentMakeupPage extends ConsumerStatefulWidget {
  const StudentMakeupPage({super.key});

  @override
  ConsumerState<StudentMakeupPage> createState() => _StudentMakeupPageState();
}

class _StudentMakeupPageState extends ConsumerState<StudentMakeupPage> {
  String? _selectedSlotId;
  bool _showConflict = false;
  bool _submitting = false;

  Future<void> _confirm(int enrollmentId) async {
    final slotId = int.tryParse(_selectedSlotId ?? '');
    if (slotId == null) return;

    setState(() => _submitting = true);
    try {
      final lesson = await ref.read(apiRepositoryProvider).confirmMakeup(
            slotId: slotId,
            enrollmentId: enrollmentId,
          );
      if (!mounted) return;
      context.go('/student/makeup/done', extra: lesson);
    } on MakeupConflictException {
      if (!mounted) return;
      setState(() {
        _showConflict = true;
        _selectedSlotId = null;
      });
      ref.invalidate(makeupSlotsProvider); // 마감 반영
    } on MakeupNoRemainingException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이번달 보강 가능 횟수를 모두 사용했어요')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('보강 확정에 실패했어요. 다시 시도해주세요')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final myPage = ref.watch(myPageProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('보강 요청')),
      body: SafeArea(
        child: AsyncValueView<MyPageData>(
          value: myPage,
          onRetry: () => ref.invalidate(myPageProvider),
          data: (mp) {
            if (mp.enrollments.isEmpty) {
              return const Center(
                child: Text('연동된 탁구장이 없어요', style: AppTypography.bodySm),
              );
            }
            final enrollment = mp.enrollments.first;
            return _buildBody(enrollment);
          },
        ),
      ),
    );
  }

  Widget _buildBody(EnrollmentInfo enrollment) {
    final slots = ref.watch(makeupSlotsProvider(enrollment.clubId));

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screenH),
            children: [
              if (_showConflict) ...[
                _ConflictBanner(),
                const SizedBox(height: AppSpacing.lg),
              ],
              Text(
                _showConflict ? '원래 예정된 레슨' : '예정된 레슨',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(enrollment.clubName, style: AppTypography.subtitle),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '보강 가능 잔여 ${enrollment.makeupUsed}/${enrollment.makeupTotal}회 · 이번달',
                      style: AppTypography.captionSm,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text('보강 가능 시간', style: AppTypography.bodyStrong),
              const SizedBox(height: AppSpacing.md),
              AsyncValueView<List<MakeupSlot>>(
                value: slots,
                onRetry: () =>
                    ref.invalidate(makeupSlotsProvider(enrollment.clubId)),
                data: (list) => Column(
                  children: list
                      .map(
                        (s) => Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _SlotTile(
                            slot: s,
                            selected: _selectedSlotId == s.id,
                            onTap: s.taken
                                ? null
                                : () =>
                                    setState(() => _selectedSlotId = s.id),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _selectedSlotId == null || _submitting
                  ? null
                  : () => _confirm(enrollment.id),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.surface,
                      ),
                    )
                  : Text(_showConflict ? '시간을 다시 선택해주세요' : '확정하기'),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConflictBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.warningSurface,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '이미 선점된 시간이에요',
            style: AppTypography.bodyStrong
                .copyWith(color: AppColors.warningText),
          ),
          const SizedBox(height: 2),
          Text(
            '다른 시간을 선택해주세요',
            style:
                AppTypography.caption.copyWith(color: AppColors.warningText),
          ),
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final MakeupSlot slot;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = slot.taken
        ? '${DateFormatKo.monthDay(slot.dateTime)}  ${DateFormatKo.time(slot.dateTime)}  (마감됨)'
        : '${DateFormatKo.monthDay(slot.dateTime)}  ${DateFormatKo.time(slot.dateTime)}';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      backgroundColor: selected ? AppColors.primarySurface : AppColors.surface,
      borderColor: selected ? AppColors.primary : AppColors.border,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.bodyStrong.copyWith(
                    color: slot.taken
                        ? AppColors.textTertiary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(slot.coachName, style: AppTypography.caption),
              ],
            ),
          ),
          if (selected)
            const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
        ],
      ),
    );
  }
}
