from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.clubs.schemas import ClubDetail, ClubSummary
from app.core.database import get_db
from app.models import Club

router = APIRouter(prefix="/api/clubs", tags=["clubs"])


@router.get("", response_model=list[ClubSummary])
def list_clubs(db: Session = Depends(get_db)):
    """탐색 홈: 탁구장 목록."""
    return db.query(Club).order_by(Club.id).all()


@router.get("/{club_id}", response_model=ClubDetail)
def get_club(club_id: int, db: Session = Depends(get_db)):
    """탁구장 상세: 소개/강사/레슨플랜 포함."""
    club = db.query(Club).filter(Club.id == club_id).first()
    if club is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Club not found"
        )
    return club
