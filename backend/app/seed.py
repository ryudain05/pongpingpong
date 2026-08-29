"""Seed 데이터: Figma PING KING 화면에 등장하는 콘텐츠를 DB에 주입.

실행: cd backend && PYTHONPATH=. ./venv/bin/python -m app.seed
멱등성: 이미 clubs가 있으면 스킵.
"""

from datetime import datetime

from app.core.database import SessionLocal
from app.models import (
    Club,
    Coach,
    Enrollment,
    Lesson,
    LessonPlan,
    LessonType,
    MakeupSlot,
    MakeupSlotStatus,
    User,
    UserRole,
)


def run() -> None:
    db = SessionLocal()
    try:
        if db.query(Club).count() > 0:
            print("Seed skipped: clubs already exist.")
            return

        # --- Clubs ---
        smash = Club(
            name="스매시 탁구클럽",
            region="강남구",
            description="초중급 전문",
            tagline="강남구 · 초중급 전문 · 강사 3명",
            intro="2015년부터 운영해온 탁구클럽입니다. 초보자부터 대회 준비반까지 체계적인 커리큘럼으로 지도합니다.",
        )
        racket = Club(
            name="라켓하우스",
            region="서초구",
            description="성인 취미반",
            tagline="서초구 · 성인 취미반 · 강사 2명",
            intro="성인 취미반 중심의 편안한 탁구장입니다.",
        )
        academy = Club(
            name="핑퐁아카데미",
            region="송파구",
            description="유소년 전문",
            tagline="송파구 · 유소년 전문 · 강사 4명",
            intro="유소년 전문 아카데미입니다.",
        )
        db.add_all([smash, racket, academy])
        db.flush()

        # --- Coaches ---
        kim = Coach(club_id=smash.id, name="김코치", career="전 국가대표 상비군 · 경력 12년")
        lee = Coach(club_id=smash.id, name="이코치", career="유소년 지도 전문 · 경력 6년")
        racket_coach = Coach(club_id=racket.id, name="이코치", career="성인 취미반 전담 · 경력 8년")
        db.add_all([kim, lee, racket_coach])
        db.flush()

        # --- Lesson Plans ---
        db.add_all([
            LessonPlan(club_id=smash.id, title="주2회 · 15분 (월 8회)", detail="주2회 · 15분 (월 8회)", monthly_price=200000),
            LessonPlan(club_id=smash.id, title="오전반 · 15분 (월 8회)", detail="오전반 · 15분 (월 8회)", monthly_price=160000),
            LessonPlan(club_id=smash.id, title="오전반 · 10분 (월 8회)", detail="오전반 · 10분 (월 8회)", monthly_price=120000),
        ])

        # --- Student user (Figma: 최윤선) ---
        student = User(
            kakao_id="seed-choi",
            nickname="최윤선",
            phone="010-1234-5678",
            role=UserRole.STUDENT,
        )
        db.add(student)
        db.flush()

        # --- Enrollments (2곳 연동) ---
        en_smash = Enrollment(
            student_id=student.id, club_id=smash.id, coach_id=kim.id,
            plan_detail="주2회 15분 (월 8회)", makeup_used=2, makeup_total=3,
        )
        en_racket = Enrollment(
            student_id=student.id, club_id=racket.id, coach_id=racket_coach.id,
            plan_detail="오전반 15분 (월 8회)", makeup_used=0, makeup_total=3,
        )
        db.add_all([en_smash, en_racket])
        db.flush()

        # --- Lessons (이번주 일정) ---
        db.add_all([
            Lesson(enrollment_id=en_smash.id, scheduled_at=datetime(2026, 8, 19, 15), lesson_type=LessonType.REGULAR),
            Lesson(enrollment_id=en_racket.id, scheduled_at=datetime(2026, 8, 21, 15), lesson_type=LessonType.REGULAR),
            Lesson(enrollment_id=en_smash.id, scheduled_at=datetime(2026, 8, 23, 15), lesson_type=LessonType.REGULAR),
        ])

        # --- Makeup slots (8월 21일 보강 가능 시간) ---
        db.add_all([
            MakeupSlot(club_id=smash.id, coach_id=kim.id, slot_at=datetime(2026, 8, 21, 11), status=MakeupSlotStatus.OPEN),
            MakeupSlot(club_id=smash.id, coach_id=kim.id, slot_at=datetime(2026, 8, 21, 13), status=MakeupSlotStatus.OPEN),
            MakeupSlot(club_id=smash.id, coach_id=lee.id, slot_at=datetime(2026, 8, 21, 16), status=MakeupSlotStatus.OPEN),
        ])

        db.commit()
        print("Seed completed.")
    finally:
        db.close()


def seed_invite() -> None:
    """초대장 seed (별도 멱등). code=WELCOME2026."""
    db = SessionLocal()
    try:
        from app.models import Invite

        if db.query(Invite).filter(Invite.code == "WELCOME2026").first():
            print("Invite seed skipped.")
            return
        smash = db.query(Club).filter(Club.name == "스매시 탁구클럽").first()
        kim = db.query(Coach).filter(Coach.name == "김코치").first()
        if smash and kim:
            db.add(
                Invite(
                    code="WELCOME2026",
                    club_id=smash.id,
                    coach_id=kim.id,
                    plan_detail="주2회 · 15분 (월 8회)",
                    start_date="2026년 8월 21일",
                )
            )
            db.commit()
            print("Invite seed completed.")
    finally:
        db.close()


if __name__ == "__main__":
    run()
    seed_invite()
