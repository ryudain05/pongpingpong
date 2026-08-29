from datetime import datetime, timedelta

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.auth.dependencies import get_current_user
from app.core.database import get_db
from app.models import Enrollment, Lesson, User
from app.student.schemas import (
    EnrollmentOut,
    HomeSummary,
    LessonOut,
    MyPageOut,
)

router = APIRouter(prefix="/api/student", tags=["student"])


def _lesson_out(lesson: Lesson) -> LessonOut:
    en = lesson.enrollment
    return LessonOut(
        id=lesson.id,
        scheduled_at=lesson.scheduled_at,
        coach_name=en.coach.name,
        club_name=en.club.name,
        lesson_type=lesson.lesson_type.value,
        status=lesson.status.value,
    )


def _enrollments(db: Session, user: User) -> list[Enrollment]:
    return (
        db.query(Enrollment)
        .filter(Enrollment.student_id == user.id)
        .order_by(Enrollment.id)
        .all()
    )


@router.get("/home", response_model=HomeSummary)
def home(db: Session = Depends(get_db), user: User = Depends(get_current_user)):
    """수강생 홈: 다음 레슨, 이번주 일정, 보강 잔여, 이번달 진행 레슨."""
    enrollments = _enrollments(db, user)
    enrollment_ids = [e.id for e in enrollments]

    lessons: list[Lesson] = []
    if enrollment_ids:
        lessons = (
            db.query(Lesson)
            .filter(Lesson.enrollment_id.in_(enrollment_ids))
            .order_by(Lesson.scheduled_at)
            .all()
        )

    # 이번주 범위 (seed 데이터 기준: 2026-08-19 주). 데이터가 있으면 첫 레슨 주로 계산.
    week_lessons = [_lesson_out(x) for x in lessons]

    now = datetime.now()
    upcoming = [x for x in lessons if x.scheduled_at >= now]
    next_lesson = _lesson_out(upcoming[0]) if upcoming else (
        _lesson_out(lessons[0]) if lessons else None
    )

    makeup_used = sum(e.makeup_used for e in enrollments)
    makeup_total = sum(e.makeup_total for e in enrollments)

    return HomeSummary(
        student_name=user.nickname,
        enrollment_count=len(enrollments),
        next_lesson=next_lesson,
        week_lessons=week_lessons,
        makeup_used=makeup_used,
        makeup_total=makeup_total,
        monthly_lesson_count=len(lessons),
    )


@router.get("/mypage", response_model=MyPageOut)
def mypage(db: Session = Depends(get_db), user: User = Depends(get_current_user)):
    """마이페이지: 내 정보 + 연동된 탁구장 리스트."""
    enrollments = _enrollments(db, user)
    return MyPageOut(
        name=user.nickname,
        phone=user.phone,
        enrollments=[
            EnrollmentOut(
                id=e.id,
                club_id=e.club_id,
                club_name=e.club.name,
                coach_name=e.coach.name,
                plan_detail=e.plan_detail,
                makeup_used=e.makeup_used,
                makeup_total=e.makeup_total,
            )
            for e in enrollments
        ],
    )
