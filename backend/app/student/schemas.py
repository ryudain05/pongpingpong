from datetime import datetime

from pydantic import BaseModel


class EnrollmentOut(BaseModel):
    id: int
    club_id: int
    club_name: str
    coach_name: str
    plan_detail: str
    makeup_used: int
    makeup_total: int


class LessonOut(BaseModel):
    id: int
    scheduled_at: datetime
    coach_name: str
    club_name: str
    lesson_type: str
    status: str


class HomeSummary(BaseModel):
    student_name: str
    enrollment_count: int
    next_lesson: LessonOut | None
    week_lessons: list[LessonOut]
    makeup_used: int
    makeup_total: int
    monthly_lesson_count: int


class MyPageOut(BaseModel):
    name: str
    phone: str | None
    enrollments: list[EnrollmentOut]
