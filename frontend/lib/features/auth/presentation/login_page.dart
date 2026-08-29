import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import 'auth_providers.dart';
import 'auth_state.dart';

/// 공통 - 카카오 로그인/가입 화면.
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.status == AuthStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
      }
    });

    final isLoading = authState.status == AuthStatus.loading;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
          child: Column(
            children: [
              const Spacer(flex: 3),
              _Logo(),
              const SizedBox(height: AppSpacing.xl),
              const Text('퐁핑퐁', style: AppTypography.title),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                '탁구장 레슨 일정을 한번에',
                style: AppTypography.bodySm,
              ),
              const Spacer(flex: 4),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () => ref.read(authNotifierProvider.notifier).login(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.kakao,
                    foregroundColor: AppColors.kakaoText,
                    disabledBackgroundColor: AppColors.kakao,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.kakaoText,
                          ),
                        )
                      : const Text(
                          '카카오로 시작하기',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text(
                '계속 진행하면 이용약관 및 개인정보처리방침에 동의하게 됩니다',
                textAlign: TextAlign.center,
                style: AppTypography.captionSm,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      alignment: Alignment.center,
      child: const Text(
        'P',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: AppColors.surface,
        ),
      ),
    );
  }
}
