from dataclasses import dataclass
import logging

import requests

from src.transformer import CheckInPayload, CheckOutPayload

logger = logging.getLogger(__name__)


@dataclass(frozen=True)
class ApiResult:
    status_code: int
    response_text: str


class ApiClient:
    def __init__(self, base_url: str, timeout_seconds: int) -> None:
        self.base_url = base_url.rstrip("/")
        self.timeout_seconds = timeout_seconds

    def list_work_sessions(self, collaborator_id: int) -> list[dict]:
        logger.info("GET /jornadas collaboratorId=%s", collaborator_id)
        response = requests.get(
            self._url("/jornadas"),
            params={"collaboratorId": collaborator_id},
            timeout=self.timeout_seconds,
        )
        response.raise_for_status()
        data = response.json()
        logger.info("API retornou %s jornadas para o colaborador", len(data))
        return data

    def check_in(self, payload: CheckInPayload) -> ApiResult:
        logger.info(
            "POST /jornadas/check-in colaborador=%s planejadas=%s",
            payload.collaboratorId,
            len(payload.plannedActivities),
        )
        response = requests.post(
            self._url("/jornadas/check-in"),
            json=payload.to_dict(),
            timeout=self.timeout_seconds,
        )
        response.raise_for_status()
        logger.info("Check-in aceito pela API com status=%s", response.status_code)

        return ApiResult(
            status_code=response.status_code,
            response_text=response.text,
        )

    def check_out(self, work_session_id: int, payload: CheckOutPayload) -> ApiResult:
        logger.info(
            "POST /jornadas/%s/check-out concluidas=%s nao_planejadas=%s",
            work_session_id,
            len(payload.completedPlannedActivityIds),
            len(payload.unplannedActivities),
        )
        response = requests.post(
            self._url(f"/jornadas/{work_session_id}/check-out"),
            json=payload.to_dict(),
            timeout=self.timeout_seconds,
        )
        response.raise_for_status()
        logger.info("Check-out aceito pela API com status=%s", response.status_code)

        return ApiResult(
            status_code=response.status_code,
            response_text=response.text,
        )

    def find_open_work_session(self, collaborator_id: int) -> dict | None:
        for work_session in self.list_work_sessions(collaborator_id):
            if work_session.get("status") == "EM_ANDAMENTO":
                return work_session
        return None

    def _url(self, endpoint: str) -> str:
        if not endpoint.startswith("/"):
            endpoint = f"/{endpoint}"
        return f"{self.base_url}{endpoint}"
