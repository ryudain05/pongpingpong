import httpx
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.auth.dependencies import get_current_user
from app.auth.schemas import (
    KakaoLoginRequest,
    KakaoLoginResponse,
    MeResponse,
    RefreshTokenRequest,
    RefreshTokenResponse,
    UserInfo,
)
from app.core.database import get_db
from app.core.security import create_access_token, create_refresh_token, verify_token
from app.models import User

router = APIRouter(prefix="/api/auth", tags=["auth"])

KAKAO_USER_INFO_URL = "https://kapi.kakao.com/v2/user/me"


@router.post("/kakao", response_model=KakaoLoginResponse)
async def kakao_login(request: KakaoLoginRequest, db: Session = Depends(get_db)):
    """카카오 access token을 검증하고 User를 DB에 upsert한 뒤 JWT 발급."""
    async with httpx.AsyncClient() as client:
        response = await client.get(
            KAKAO_USER_INFO_URL,
            headers={"Authorization": f"Bearer {request.access_token}"},
        )

    if response.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Kakao access token",
        )

    kakao_data = response.json()
    kakao_id = str(kakao_data.get("id"))
    kakao_account = kakao_data.get("kakao_account", {})
    profile = kakao_account.get("profile", {})
    nickname = profile.get("nickname", "Unknown")
    profile_image = profile.get("profile_image_url")

    # Upsert user
    user = db.query(User).filter(User.kakao_id == kakao_id).first()
    if user is None:
        user = User(kakao_id=kakao_id, nickname=nickname, profile_image=profile_image)
        db.add(user)
    else:
        user.nickname = nickname
        user.profile_image = profile_image
    db.commit()
    db.refresh(user)

    token_data = {"sub": kakao_id}
    access_token = create_access_token(token_data)
    refresh_token = create_refresh_token(token_data)

    return KakaoLoginResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        user=UserInfo(
            id=user.kakao_id,
            nickname=user.nickname,
            profile_image=user.profile_image,
        ),
    )


@router.post("/refresh", response_model=RefreshTokenResponse)
async def refresh_token(request: RefreshTokenRequest, db: Session = Depends(get_db)):
    """유효한 refresh token으로 새 access token 발급."""
    payload = verify_token(request.refresh_token, token_type="refresh")
    if payload is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired refresh token",
        )

    kakao_id = payload.get("sub")
    user = db.query(User).filter(User.kakao_id == kakao_id).first()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found",
        )

    new_access_token = create_access_token({"sub": kakao_id})
    return RefreshTokenResponse(access_token=new_access_token)


@router.get("/me", response_model=MeResponse)
async def get_me(current_user: User = Depends(get_current_user)):
    """현재 인증된 사용자 정보."""
    return MeResponse(
        id=current_user.kakao_id,
        nickname=current_user.nickname,
        profile_image=current_user.profile_image,
    )
