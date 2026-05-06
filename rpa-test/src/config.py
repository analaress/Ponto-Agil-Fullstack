import os
from dataclasses import dataclass
from pathlib import Path

from dotenv import load_dotenv


@dataclass(frozen=True)
class Config:
    api_base_url: str
    api_collaborator_id: int
    target_url: str
    request_timeout_seconds: int
    user_agent: str


def load_config() -> Config:
    env_path = Path(__file__).resolve().parents[1] / ".env"
    load_dotenv(dotenv_path=env_path)

    return Config(
        api_base_url=_required("API_BASE_URL").rstrip("/"),
        api_collaborator_id=_required_int("API_COLLABORATOR_ID"),
        target_url=_required("TARGET_URL"),
        request_timeout_seconds=int(os.getenv("REQUEST_TIMEOUT_SECONDS", "20")),
        user_agent=os.getenv("USER_AGENT", "rpa-test/1.0"),
    )


def _required(name: str) -> str:
    value = os.getenv(name)
    if not value:
        raise RuntimeError(f"Variavel de ambiente obrigatoria ausente: {name}")
    return value


def _required_int(name: str) -> int:
    value = _required(name)
    try:
        return int(value)
    except ValueError as exc:
        raise RuntimeError(f"Variavel de ambiente deve ser numerica: {name}") from exc
