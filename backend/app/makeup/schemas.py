from datetime import datetime

from pydantic import BaseModel


class MakeupSlotOut(BaseModel):
    id: int
    slot_at: datetime
    coach_name: str
    taken: bool


class MakeupConfirmRequest(BaseModel):
    slot_id: int
    enrollment_id: int


class MakeupConfirmResponse(BaseModel):
    slot_id: int
    slot_at: datetime
    coach_name: str
    club_name: str
