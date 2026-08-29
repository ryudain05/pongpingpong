/// MVP용 공유 도메인 모델. 백엔드 연동 전 UI 구성을 위한 최소 모델.
/// 복잡한 직렬화/불변성 라이브러리 없이 간단한 값 객체로 유지한다.
library;

/// 레슨 종류 (정규/보강)
enum LessonType { regular, makeup }

/// 출결 상태 (business-rules.md 기준)
enum AttendanceStatus { scheduled, attended, late, absent, noShow, cancelled }

/// 탁구장
class Club {
  const Club({
    required this.id,
    required this.name,
    required this.region,
    required this.description,
    this.tagline = '',
    this.coachCount = 0,
  });

  final String id;
  final String name;
  final String region;

  /// "초중급 전문" 같은 특징
  final String description;

  /// 카드 부제 (지역 · 특징 · 강사N명)
  final String tagline;
  final int coachCount;
}

/// 강사
class Coach {
  const Coach({
    required this.id,
    required this.name,
    required this.career,
  });

  final String id;
  final String name;

  /// "전 국가대표 상비군 · 경력 12년"
  final String career;
}

/// 레슨플랜 (주당횟수 × 레슨시간 × 월요금)
class LessonPlan {
  const LessonPlan({
    required this.title,
    required this.detail,
    required this.monthlyPrice,
  });

  final String title;

  /// "주2회 · 15분 (월 8회)"
  final String detail;
  final int monthlyPrice;
}

/// 실제 발생/예정된 레슨 (Actual Lesson)
class Lesson {
  const Lesson({
    required this.id,
    required this.dateTime,
    required this.coachName,
    required this.clubName,
    this.type = LessonType.regular,
    this.status = AttendanceStatus.scheduled,
  });

  final String id;
  final DateTime dateTime;
  final String coachName;
  final String clubName;
  final LessonType type;
  final AttendanceStatus status;
}

/// 보강 후보 슬롯 (강사 가능시간 기준)
class MakeupSlot {
  const MakeupSlot({
    required this.id,
    required this.dateTime,
    required this.coachName,
    this.taken = false,
  });

  final String id;
  final DateTime dateTime;
  final String coachName;

  /// 이미 선점됨 (낙관적 검증 실패 케이스)
  final bool taken;
}

/// 수강생이 연동한 탁구장 정보 (마이페이지/홈에서 사용)
class Enrollment {
  const Enrollment({
    required this.club,
    required this.coachName,
    required this.planDetail,
  });

  final Club club;
  final String coachName;

  /// "주2회 15분 (월 8회)"
  final String planDetail;
}
