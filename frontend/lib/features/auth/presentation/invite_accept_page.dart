import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/data/api_providers.dart';
import '../../../shared/models/dto.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_value_view.dart';

/// 공통 - 초대 수락 (수강권 확인)
class InviteAcceptPage extends ConsumerStatefulWidget {
  const InviteAcceptPage({super.key, required this.code});

  final String code;

  @override
  ConsumerState<InviteAcceptPage> createState() => _InviteAcceptPageState();
}

class _InviteAcceptPageState extends ConsumerState<InviteAcceptPage> {
  bool _submitting = false;

  Future<void> _accept() async {
    setState(() => _submitting = true);
    try {
      await ref.read(apiRepositoryProvider).acceptInvite(widget.code);
      if (!mounted) return;
      ref.invalidate(homeSummaryProvider);
      ref.invalidate(myPageProvider);
      context.go('/student/home');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('초대 수락에 실패했어요. 이미 연동되었거나 만료된 초대일 수 있어요')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invite = ref.watch(inviteProvider(widget.code));

    return Scaffold(
      appBar: AppBar(title: const Text('초대 확인')),
      body: SafeArea(
        child: AsyncValueView<InviteInfo>(
          value: invite,
          onRetry: () => ref.invalidate(inviteProvider(widget.code)),
          data: (info) => Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenH),
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    Text('${info.clubName}에서', style: AppTypography.body),
                    const SizedBox(height: AppSpacing.xs),
                    const Text('회원으로 초대했어요', style: AppTypography.title),
                    const SizedBox(height: AppSpacing.xl),
                    const Text('확인할 수강권 정보', style: AppTypography.caption),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      child: Column(
                        children: [
                          _InfoRow(label: '레슨플랜', value: info.planDetail),
                          const Divider(height: AppSpacing.xl),
                          _InfoRow(label: '담당 강사', value: info.coachName),
                          const Divider(height: AppSpacing.xl),
                          _InfoRow(label: '시작일', value: info.startDate),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '정보가 실제와 다르면 탁구장에 문의해주세요',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.screenH),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _accept,
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.surface,
                                ),
                              )
                            : const Text('초대 수락하기'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: const Text('수락하지 않기'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppTypography.bodySm
                .copyWith(color: AppColors.textSecondary)),
        Text(value,
            style: AppTypography.bodySm
                .copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
