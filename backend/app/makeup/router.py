from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.auth.dependencies import get_current_user
from app.core.database import get_db
from app.makeup.schemas import (
    MakeupConfirmRequest,
    MakeupConfirmResponse,
    MakeupSlotOut,
)
from app.models import (
    Coach,
    Enrollment,
    Lesson,
    LessonType,
    MakeupSlot,
    MakeupSlotStatus,
    User,
)

router = APIRouter(prefix="/api/makeup", tags=["makeup"])


@router.get("/slots", response_model=list[MakeupSlotOut])
def list_slots(
    club_id: int | None = None,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    """보강 후보 시간 목록 (강사 가능시간 기준). 마감(BOOKED)도 taken=True로 노출."""
    q = db.query(MakeupSlot)
    if club_id is not None:
        q = q.filter(MakeupSlot.club_id == club_id)
    slots = q.order_by(MakeupSlot.slot_at).all()
    return [
        MakeupSlotOut(
            id=s.id,
            slot_at=s.slot_at,
            coach_name=s.coach.name,
            taken=s.status == MakeupSlotStatus.BOOKED,
        )
        for s in slots
    ]


@router.post("/confirm", response_model=MakeupConfirmResponse)
def confirm(
    request: MakeupConfirmRequest,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    """보강 확정 — 낙관적 검증(서버 재검증).

    동시성: 슬롯 행을 SELECT ... FOR UPDATE로 잠근 뒤 OPEN인지 재확인.
    이미 BOOKED면 409(선점됨). 두 명이 동시에 눌러도 한 명만 성공한다.
    """
    # 본인 enrollment 검증
    enrollment = (
        db.query(Enrollment)
        .filter(
            Enrollment.id == request.enrollment_id,
            Enrollment.student_id == user.id,
        )
        .first()
    )
    if enrollment is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Enrollment not found"
        )

    if enrollment.makeup_used >= enrollment.makeup_total:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail="No makeup remaining"
        )

    # 행 잠금 후 상태 재검증
    slot = (
        db.query(MakeupSlot)
        .filter(MakeupSlot.id == request.slot_id)
        .with_for_update()
        .first()
    )
    if slot is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Slot not found"
        )
    if slot.status == MakeupSlotStatus.BOOKED:
        # 이미 선점됨 → "다른 시간 안내"
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT, detail="Slot already taken"
        )

    # 확정 처리
    slot.status = MakeupSlotStatus.BOOKED
    slot.booked_by = user.id
    enrollment.makeup_used += 1

    # 보강 레슨(Actual) 생성
    makeup_lesson = Lesson(
        enrollment_id=enrollment.id,
        scheduled_at=slot.slot_at,
        lesson_type=LessonType.MAKEUP,
    )
    db.add(makeup_lesson)
    db.commit()

    coach = db.query(Coach).filter(Coach.id == slot.coach_id).first()
    return MakeupConfirmResponse(
        slot_id=slot.id,
        slot_at=slot.slot_at,
        coach_name=coach.name if coach else "",
        club_name=enrollment.club.name,
    )
