from typing import Optional

from pydantic import BaseModel


# Request schemas
class KakaoLoginRequest(BaseModel):
    access_token: str


class RefreshTokenRequest(BaseModel):
    refresh_token: str


# Response schemas
class UserInfo(BaseModel):
    id: str
    nickname: str
    profile_image: Optional[str] = None


class KakaoLoginResponse(BaseModel):
    access_token: str
    refresh_token: str
    user: UserInfo


class RefreshTokenResponse(BaseModel):
    access_token: str


class MeResponse(BaseModel):
    id: str
    nickname: str
    profile_image: Optional[str] = None
