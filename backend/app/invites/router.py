from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.auth.dependencies import get_current_user
from app.core.database import get_db
from app.invites.schemas import InviteAcceptResponse, InviteInfo
from app.models import Enrollment, Invite, User

router = APIRouter(prefix="/api/invites", tags=["invites"])


@router.get("/{code}", response_model=InviteInfo)
def get_invite(code: str, db: Session = Depends(get_db)):
    """초대장 정보 확인 (수강권 정보)."""
    invite = db.query(Invite).filter(Invite.code == code).first()
    if invite is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Invite not found"
        )
    return InviteInfo(
        code=invite.code,
        club_name=invite.club.name,
        coach_name=invite.coach.name,
        plan_detail=invite.plan_detail,
        start_date=invite.start_date,
        accepted=invite.accepted,
    )


@router.post("/{code}/accept", response_model=InviteAcceptResponse)
def accept_invite(
    code: str,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    """초대 수락 → 탁구장 연동(Enrollment 생성)."""
    invite = db.query(Invite).filter(Invite.code == code).first()
    if invite is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Invite not found"
        )
    if invite.accepted:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT, detail="Invite already accepted"
        )

    # 이미 같은 탁구장에 연동돼 있으면 중복 방지
    existing = (
        db.query(Enrollment)
        .filter(
            Enrollment.student_id == user.id,
            Enrollment.club_id == invite.club_id,
        )
        .first()
    )
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Already enrolled in this club",
        )

    enrollment = Enrollment(
        student_id=user.id,
        club_id=invite.club_id,
        coach_id=invite.coach_id,
        plan_detail=invite.plan_detail,
    )
    invite.accepted = True
    db.add(enrollment)
    db.commit()
    db.refresh(enrollment)

    return InviteAcceptResponse(
        enrollment_id=enrollment.id,
        club_name=invite.club.name,
    )
