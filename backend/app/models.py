"""SQLAlchemy 모델 (Figma 구현 범위: 수강생 + 공통).

business-rules.md 기준:
- Recurring/Actual Lesson 분리 원칙에 따라, MVP에서는 실제 발생 레슨(Lesson)과
  보강 후보 슬롯(MakeupSlot)을 별도 테이블로 둔다.
- 보강 슬롯 선점 동시성은 MakeupSlot.status + booked_by 의 조합과
  확정 시 SELECT ... FOR UPDATE 로 보장한다 (ADR-007).
"""

from __future__ import annotations

import enum
from datetime import datetime

from sqlalchemy import (
    Boolean,
    DateTime,
    Enum,
    ForeignKey,
    Integer,
    String,
    Text,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class UserRole(str, enum.Enum):
    STUDENT = "STUDENT"
    COACH = "COACH"
    OWNER = "OWNER"


class LessonType(str, enum.Enum):
    REGULAR = "REGULAR"
    MAKEUP = "MAKEUP"


class AttendanceStatus(str, enum.Enum):
    SCHEDULED = "SCHEDULED"
    ATTENDED = "ATTENDED"
    LATE = "LATE"
    ABSENT = "ABSENT"
    NO_SHOW = "NO_SHOW"
    CANCELLED = "CANCELLED"


class MakeupSlotStatus(str, enum.Enum):
    OPEN = "OPEN"
    BOOKED = "BOOKED"


class TimestampMixin:
    created_at: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now(), nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime, server_default=func.now(), onupdate=func.now(), nullable=False
    )


class User(Base, TimestampMixin):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    kakao_id: Mapped[str] = mapped_column(String(64), unique=True, nullable=False, index=True)
    nickname: Mapped[str] = mapped_column(String(100), nullable=False)
    profile_image: Mapped[str | None] = mapped_column(String(500), nullable=True)
    phone: Mapped[str | None] = mapped_column(String(20), nullable=True)
    role: Mapped[UserRole] = mapped_column(
        Enum(UserRole), default=UserRole.STUDENT, nullable=False
    )

    enrollments: Mapped[list[Enrollment]] = relationship(
        back_populates="student", cascade="all, delete-orphan"
    )


class Club(Base, TimestampMixin):
    __tablename__ = "clubs"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    region: Mapped[str] = mapped_column(String(50), nullable=False)
    description: Mapped[str] = mapped_column(String(200), default="")
    tagline: Mapped[str] = mapped_column(String(200), default="")
    intro: Mapped[str] = mapped_column(Text, default="")

    coaches: Mapped[list[Coach]] = relationship(
        back_populates="club", cascade="all, delete-orphan"
    )
    plans: Mapped[list[LessonPlan]] = relationship(
        back_populates="club", cascade="all, delete-orphan"
    )


class Coach(Base, TimestampMixin):
    __tablename__ = "coaches"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    club_id: Mapped[int] = mapped_column(ForeignKey("clubs.id"), nullable=False, index=True)
    name: Mapped[str] = mapped_column(String(50), nullable=False)
    career: Mapped[str] = mapped_column(String(200), default="")

    club: Mapped[Club] = relationship(back_populates="coaches")


class LessonPlan(Base, TimestampMixin):
    __tablename__ = "lesson_plans"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    club_id: Mapped[int] = mapped_column(ForeignKey("clubs.id"), nullable=False, index=True)
    title: Mapped[str] = mapped_column(String(100), nullable=False)
    detail: Mapped[str] = mapped_column(String(200), default="")
    monthly_price: Mapped[int] = mapped_column(Integer, nullable=False)

    club: Mapped[Club] = relationship(back_populates="plans")


class Enrollment(Base, TimestampMixin):
    """수강생-탁구장 N:M 연동 (담당강사/플랜 포함)."""

    __tablename__ = "enrollments"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    student_id: Mapped[int] = mapped_column(ForeignKey("users.id"), nullable=False, index=True)
    club_id: Mapped[int] = mapped_column(ForeignKey("clubs.id"), nullable=False, index=True)
    coach_id: Mapped[int] = mapped_column(ForeignKey("coaches.id"), nullable=False)
    plan_detail: Mapped[str] = mapped_column(String(200), default="")
    makeup_used: Mapped[int] = mapped_column(Integer, default=0)
    makeup_total: Mapped[int] = mapped_column(Integer, default=3)

    student: Mapped[User] = relationship(back_populates="enrollments")
    club: Mapped[Club] = relationship()
    coach: Mapped[Coach] = relationship()


class Lesson(Base, TimestampMixin):
    """Actual Lesson — 특정 날짜에 실제 발생/예정된 레슨."""

    __tablename__ = "lessons"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    enrollment_id: Mapped[int] = mapped_column(
        ForeignKey("enrollments.id"), nullable=False, index=True
    )
    scheduled_at: Mapped[datetime] = mapped_column(DateTime, nullable=False, index=True)
    lesson_type: Mapped[LessonType] = mapped_column(
        Enum(LessonType), default=LessonType.REGULAR, nullable=False
    )
    status: Mapped[AttendanceStatus] = mapped_column(
        Enum(AttendanceStatus), default=AttendanceStatus.SCHEDULED, nullable=False
    )

    enrollment: Mapped[Enrollment] = relationship()


class MakeupSlot(Base, TimestampMixin):
    """보강 후보 슬롯 (강사 가능시간 기준).

    동시성: 확정 시 status가 OPEN인 행을 SELECT ... FOR UPDATE로 잠그고
    BOOKED로 전이한다. 이미 BOOKED면 409 (선점됨).
    """

    __tablename__ = "makeup_slots"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    club_id: Mapped[int] = mapped_column(ForeignKey("clubs.id"), nullable=False, index=True)
    coach_id: Mapped[int] = mapped_column(ForeignKey("coaches.id"), nullable=False, index=True)
    slot_at: Mapped[datetime] = mapped_column(DateTime, nullable=False, index=True)
    status: Mapped[MakeupSlotStatus] = mapped_column(
        Enum(MakeupSlotStatus), default=MakeupSlotStatus.OPEN, nullable=False
    )
    booked_by: Mapped[int | None] = mapped_column(
        ForeignKey("users.id"), nullable=True
    )

    coach: Mapped[Coach] = relationship()


class Invite(Base, TimestampMixin):
    """가입/연동용 초대장 (슬롯 미지정)."""

    __tablename__ = "invites"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    code: Mapped[str] = mapped_column(String(64), unique=True, nullable=False, index=True)
    club_id: Mapped[int] = mapped_column(ForeignKey("clubs.id"), nullable=False)
    coach_id: Mapped[int] = mapped_column(ForeignKey("coaches.id"), nullable=False)
    plan_detail: Mapped[str] = mapped_column(String(200), default="")
    start_date: Mapped[str] = mapped_column(String(20), default="")
    accepted: Mapped[bool] = mapped_column(Boolean, default=False)

    club: Mapped[Club] = relationship()
    coach: Mapped[Coach] = relationship()
