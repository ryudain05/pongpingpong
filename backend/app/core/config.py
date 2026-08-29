from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    KAKAO_REST_API_KEY: str
    JWT_SECRET_KEY: str
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7

    # Database (MariaDB — ADR-007)
    DB_HOST: str = "127.0.0.1"
    DB_PORT: int = 3309
    DB_NAME: str = "pingpong"
    DB_USER: str = "pingpong"
    DB_PASSWORD: str = "pingpong"
    DB_ROOT_PASSWORD: str = "root"

    @property
    def database_url(self) -> str:
        return (
            f"mysql+pymysql://{self.DB_USER}:{self.DB_PASSWORD}"
            f"@{self.DB_HOST}:{self.DB_PORT}/{self.DB_NAME}?charset=utf8mb4"
        )

    model_config = {
        "env_file": ".env",
        "env_file_encoding": "utf-8",
        "extra": "ignore",
    }


settings = Settings()
