import 'package:dio/dio.dart';

import '../models/dto.dart';
import '../models/models.dart';

/// 백엔드 API를 호출하는 저장소. Dio 인스턴스를 주입받는다.
class ApiRepository {
  ApiRepository(this._dio);

  final Dio _dio;

  Future<List<Club>> fetchClubs() async {
    final res = await _dio.get<List<dynamic>>('/api/clubs');
    return (res.data ?? [])
        .map((e) => clubSummaryFromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ClubDetail> fetchClubDetail(int clubId) async {
    final res = await _dio.get<Map<String, dynamic>>('/api/clubs/$clubId');
    return ClubDetail.fromJson(res.data!);
  }

  Future<HomeSummary> fetchHome() async {
    final res = await _dio.get<Map<String, dynamic>>('/api/student/home');
    return HomeSummary.fromJson(res.data!);
  }

  Future<MyPageData> fetchMyPage() async {
    final res = await _dio.get<Map<String, dynamic>>('/api/student/mypage');
    return MyPageData.fromJson(res.data!);
  }

  Future<List<MakeupSlot>> fetchMakeupSlots({int? clubId}) async {
    final res = await _dio.get<List<dynamic>>(
      '/api/makeup/slots',
      queryParameters: clubId != null ? {'club_id': clubId} : null,
    );
    return (res.data ?? [])
        .map((e) => makeupSlotFromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 보강 확정. 성공 시 확정 슬롯 정보를 담은 Lesson을 반환.
  /// 이미 선점(409)되면 [MakeupConflictException]을 던진다.
  Future<Lesson> confirmMakeup({
    required int slotId,
    required int enrollmentId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/makeup/confirm',
        data: {'slot_id': slotId, 'enrollment_id': enrollmentId},
      );
      final j = res.data!;
      return Lesson(
        id: j['slot_id'].toString(),
        dateTime: DateTime.parse(j['slot_at'] as String),
        coachName: j['coach_name'] as String? ?? '',
        clubName: j['club_name'] as String? ?? '',
        type: LessonType.makeup,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw const MakeupConflictException();
      }
      if (e.response?.statusCode == 400) {
        throw const MakeupNoRemainingException();
      }
      rethrow;
    }
  }

  Future<InviteInfo> fetchInvite(String code) async {
    final res = await _dio.get<Map<String, dynamic>>('/api/invites/$code');
    return InviteInfo.fromJson(res.data!);
  }

  Future<void> acceptInvite(String code) async {
    await _dio.post('/api/invites/$code/accept');
  }
}

/// 보강 슬롯이 이미 선점됨 (낙관적 검증 실패).
class MakeupConflictException implements Exception {
  const MakeupConflictException();
}

/// 보강 잔여 없음.
class MakeupNoRemainingException implements Exception {
  const MakeupNoRemainingException();
}
