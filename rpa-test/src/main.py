import logging
import sys

import requests

from src.api_client import ApiClient
from src.config import load_config
from src.scraper import PortalScraper
from src.transformer import build_check_in_payload, build_check_out_payload

logger = logging.getLogger(__name__)


def main() -> int:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s [%(name)s] %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )

    try:
        config = load_config()
    except RuntimeError as exc:
        logger.error("Erro de configuracao: %s", exc)
        return 1

    logger.info("Iniciando RPA do portal de ponto")
    logger.info("Portal alvo: %s", config.target_url)
    logger.info("API destino: %s", config.api_base_url)
    logger.info("Colaborador configurado: %s", config.api_collaborator_id)

    scraper = PortalScraper(
        target_url=config.target_url,
        timeout_seconds=config.request_timeout_seconds,
        user_agent=config.user_agent,
    )

    try:
        records = scraper.collect()
    except requests.RequestException as exc:
        logger.error("Erro ao coletar dados do portal: %s", exc)
        return 1

    if not records:
        logger.warning("Nenhum dado foi coletado no portal")
        return 0

    logger.info("Registros coletados no portal: %s", len(records))
    for index, record in enumerate(records[:5], start=1):
        logger.info(
            "Registro %s: categoria=%s titulo=%s texto=%s",
            index,
            record.category,
            record.title,
            record.text[:120],
        )

    api_client = ApiClient(
        base_url=config.api_base_url,
        timeout_seconds=config.request_timeout_seconds,
    )

    try:
        logger.info("Consultando jornada em andamento do colaborador")
        open_session = api_client.find_open_work_session(config.api_collaborator_id)
        if open_session:
            payload = build_check_out_payload(open_session, records)
            logger.info(
                "Jornada aberta encontrada: id=%s. Enviando check-out com %s planejadas concluidas e %s nao planejadas",
                open_session["id"],
                len(payload.completedPlannedActivityIds),
                len(payload.unplannedActivities),
            )
            result = api_client.check_out(open_session["id"], payload)
            logger.info(
                "Jornada encerrada com dados coletados pelo RPA "
                "(status=%s, jornada=%s)",
                result.status_code,
                open_session["id"],
            )
        else:
            payload = build_check_in_payload(records, config.api_collaborator_id)
            logger.info(
                "Nenhuma jornada aberta encontrada. Enviando check-in com %s atividades planejadas",
                len(payload.plannedActivities),
            )
            result = api_client.check_in(payload)
            logger.info(
                "Jornada iniciada com atividades planejadas coletadas pelo RPA "
                "(status=%s)",
                result.status_code,
            )
    except requests.RequestException as exc:
        logger.error("Erro ao enviar dados para a API: %s", exc)
        return 1

    logger.info("RPA finalizado com sucesso")
    return 0


if __name__ == "__main__":
    sys.exit(main())
