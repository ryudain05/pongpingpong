from pydantic import BaseModel


class ClubSummary(BaseModel):
    id: int
    name: str
    region: str
    description: str
    tagline: str

    model_config = {"from_attributes": True}


class CoachOut(BaseModel):
    id: int
    name: str
    career: str

    model_config = {"from_attributes": True}


class LessonPlanOut(BaseModel):
    id: int
    title: str
    detail: str
    monthly_price: int

    model_config = {"from_attributes": True}


class ClubDetail(BaseModel):
    id: int
    name: str
    region: str
    description: str
    tagline: str
    intro: str
    coaches: list[CoachOut]
    plans: list[LessonPlanOut]

    model_config = {"from_attributes": True}
