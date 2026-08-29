import 'models.dart';

/// API 응답 → 도메인 모델 매핑 헬퍼 및 화면 전용 응답 DTO.

Club clubSummaryFromJson(Map<String, dynamic> j) => Club(
      id: j['id'].toString(),
      name: j['name'] as String,
      region: j['region'] as String,
      description: j['description'] as String? ?? '',
      tagline: j['tagline'] as String? ?? '',
    );

Coach coachFromJson(Map<String, dynamic> j) => Coach(
      id: j['id'].toString(),
      name: j['name'] as String,
      career: j['career'] as String? ?? '',
    );

LessonPlan lessonPlanFromJson(Map<String, dynamic> j) => LessonPlan(
      title: j['title'] as String,
      detail: j['detail'] as String? ?? '',
      monthlyPrice: j['monthly_price'] as int,
    );

Lesson lessonFromJson(Map<String, dynamic> j) => Lesson(
      id: j['id'].toString(),
      dateTime: DateTime.parse(j['scheduled_at'] as String),
      coachName: j['coach_name'] as String? ?? '',
      clubName: j['club_name'] as String? ?? '',
      type: (j['lesson_type'] == 'MAKEUP')
          ? LessonType.makeup
          : LessonType.regular,
    );

MakeupSlot makeupSlotFromJson(Map<String, dynamic> j) => MakeupSlot(
      id: j['id'].toString(),
      dateTime: DateTime.parse(j['slot_at'] as String),
      coachName: j['coach_name'] as String? ?? '',
      taken: j['taken'] as bool? ?? false,
    );

/// 탁구장 상세 (강사/플랜 포함)
class ClubDetail {
  const ClubDetail({
    required this.club,
    required this.intro,
    required this.coaches,
    required this.plans,
  });

  final Club club;
  final String intro;
  final List<Coach> coaches;
  final List<LessonPlan> plans;

  factory ClubDetail.fromJson(Map<String, dynamic> j) => ClubDetail(
        club: clubSummaryFromJson(j),
        intro: j['intro'] as String? ?? '',
        coaches: (j['coaches'] as List)
            .map((e) => coachFromJson(e as Map<String, dynamic>))
            .toList(),
        plans: (j['plans'] as List)
            .map((e) => lessonPlanFromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// 연동 탁구장 (마이페이지/홈)
class EnrollmentInfo {
  const EnrollmentInfo({
    required this.id,
    required this.clubId,
    required this.clubName,
    required this.coachName,
    required this.planDetail,
    required this.makeupUsed,
    required this.makeupTotal,
  });

  final int id;
  final int clubId;
  final String clubName;
  final String coachName;
  final String planDetail;
  final int makeupUsed;
  final int makeupTotal;

  factory EnrollmentInfo.fromJson(Map<String, dynamic> j) => EnrollmentInfo(
        id: j['id'] as int,
        clubId: j['club_id'] as int,
        clubName: j['club_name'] as String,
        coachName: j['coach_name'] as String,
        planDetail: j['plan_detail'] as String? ?? '',
        makeupUsed: j['makeup_used'] as int? ?? 0,
        makeupTotal: j['makeup_total'] as int? ?? 0,
      );
}

/// 수강생 홈 요약
class HomeSummary {
  const HomeSummary({
    required this.studentName,
    required this.enrollmentCount,
    required this.nextLesson,
    required this.weekLessons,
    required this.makeupUsed,
    required this.makeupTotal,
    required this.monthlyLessonCount,
  });

  final String studentName;
  final int enrollmentCount;
  final Lesson? nextLesson;
  final List<Lesson> weekLessons;
  final int makeupUsed;
  final int makeupTotal;
  final int monthlyLessonCount;

  factory HomeSummary.fromJson(Map<String, dynamic> j) => HomeSummary(
        studentName: j['student_name'] as String,
        enrollmentCount: j['enrollment_count'] as int,
        nextLesson: j['next_lesson'] == null
            ? null
            : lessonFromJson(j['next_lesson'] as Map<String, dynamic>),
        weekLessons: (j['week_lessons'] as List)
            .map((e) => lessonFromJson(e as Map<String, dynamic>))
            .toList(),
        makeupUsed: j['makeup_used'] as int,
        makeupTotal: j['makeup_total'] as int,
        monthlyLessonCount: j['monthly_lesson_count'] as int,
      );
}

/// 마이페이지
class MyPageData {
  const MyPageData({
    required this.name,
    required this.phone,
    required this.enrollments,
  });

  final String name;
  final String? phone;
  final List<EnrollmentInfo> enrollments;

  factory MyPageData.fromJson(Map<String, dynamic> j) => MyPageData(
        name: j['name'] as String,
        phone: j['phone'] as String?,
        enrollments: (j['enrollments'] as List)
            .map((e) => EnrollmentInfo.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// 초대장 정보
class InviteInfo {
  const InviteInfo({
    required this.code,
    required this.clubName,
    required this.coachName,
    required this.planDetail,
    required this.startDate,
    required this.accepted,
  });

  final String code;
  final String clubName;
  final String coachName;
  final String planDetail;
  final String startDate;
  final bool accepted;

  factory InviteInfo.fromJson(Map<String, dynamic> j) => InviteInfo(
        code: j['code'] as String,
        clubName: j['club_name'] as String,
        coachName: j['coach_name'] as String,
        planDetail: j['plan_detail'] as String? ?? '',
        startDate: j['start_date'] as String? ?? '',
        accepted: j['accepted'] as bool? ?? false,
      );
}
