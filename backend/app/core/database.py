from collections.abc import Generator

from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

from app.core.config import settings

engine = create_engine(
    settings.database_url,
    pool_pre_ping=True,
    pool_recycle=3600,
    echo=False,
)

SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)


class Base(DeclarativeBase):
    """SQLAlchemy 2.0 declarative base."""


def get_db() -> Generator[Session, None, None]:
    """FastAPI dependency: 요청 단위 DB 세션 제공."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
