from pydantic import BaseModel


class InviteInfo(BaseModel):
    code: str
    club_name: str
    coach_name: str
    plan_detail: str
    start_date: str
    accepted: bool


class InviteAcceptResponse(BaseModel):
    enrollment_id: int
    club_name: str
