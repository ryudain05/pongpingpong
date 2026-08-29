import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dto.dart';
import '../models/models.dart';
import 'api_client.dart';
import 'api_repository.dart';

final apiRepositoryProvider = Provider<ApiRepository>(
  (ref) => ApiRepository(ref.watch(dioProvider)),
);

/// 탐색 탁구장 목록
final clubsProvider = FutureProvider<List<Club>>(
  (ref) => ref.watch(apiRepositoryProvider).fetchClubs(),
);

/// 탁구장 상세 (clubId)
final clubDetailProvider =
    FutureProvider.family<ClubDetail, int>(
  (ref, clubId) => ref.watch(apiRepositoryProvider).fetchClubDetail(clubId),
);

/// 수강생 홈 요약
final homeSummaryProvider = FutureProvider<HomeSummary>(
  (ref) => ref.watch(apiRepositoryProvider).fetchHome(),
);

/// 마이페이지
final myPageProvider = FutureProvider<MyPageData>(
  (ref) => ref.watch(apiRepositoryProvider).fetchMyPage(),
);

/// 보강 후보 슬롯 (clubId 옵션)
final makeupSlotsProvider =
    FutureProvider.family<List<MakeupSlot>, int?>(
  (ref, clubId) =>
      ref.watch(apiRepositoryProvider).fetchMakeupSlots(clubId: clubId),
);

/// 초대장 정보 (code)
final inviteProvider = FutureProvider.family<InviteInfo, String>(
  (ref, code) => ref.watch(apiRepositoryProvider).fetchInvite(code),
);
