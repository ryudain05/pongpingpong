import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/auth_providers.dart';
import '../features/auth/presentation/auth_state.dart';
import '../features/auth/presentation/invite_accept_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/student/explore/student_club_detail_page.dart';
import '../features/student/explore/student_explore_page.dart';
import '../features/student/home/student_home_page.dart';
import '../features/student/makeup/student_makeup_done_page.dart';
import '../features/student/makeup/student_makeup_page.dart';
import '../features/student/mypage/student_my_page.dart';
import '../features/student/student_shell.dart';
import '../shared/models/models.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final loc = state.matchedLocation;
      final isPublic = loc == '/login';

      if (!isAuthenticated && !isPublic) return '/login';
      if (isAuthenticated && loc == '/login') return '/student/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/invite/:code',
        builder: (context, state) =>
            InviteAcceptPage(code: state.pathParameters['code'] ?? ''),
      ),
      // 탐색 (연동 전) — 셸 밖에서도 접근 가능
      GoRoute(
        path: '/student/explore',
        builder: (context, state) => const StudentExplorePage(),
      ),
      GoRoute(
        path: '/student/club/:id',
        builder: (context, state) => StudentClubDetailPage(
          clubId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/student/makeup/done',
        builder: (context, state) =>
            StudentMakeupDonePage(lesson: state.extra as Lesson?),
      ),
      // 연동 후 3탭 셸
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            StudentShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/home',
                builder: (context, state) => const StudentHomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/makeup',
                builder: (context, state) => const StudentMakeupPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/student/mypage',
                builder: (context, state) => const StudentMyPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
