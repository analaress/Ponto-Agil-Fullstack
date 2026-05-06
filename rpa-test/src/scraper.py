from dataclasses import dataclass
from datetime import datetime
import logging
from typing import Iterable
from urllib.parse import urlparse

import requests
from bs4 import BeautifulSoup

logger = logging.getLogger(__name__)


@dataclass(frozen=True)
class ScrapedRecord:
    source: str
    category: str
    title: str
    text: str
    collected_at: datetime


class PortalScraper:
    def __init__(self, target_url: str, timeout_seconds: int, user_agent: str) -> None:
        self.target_url = target_url
        self.timeout_seconds = timeout_seconds
        self.user_agent = user_agent

    def collect(self) -> list[ScrapedRecord]:
        logger.info("Coletando HTML do portal: %s", self.target_url)
        response = self._get(self.target_url)
        response.raise_for_status()
        logger.info(
            "Portal respondeu com status=%s e %s bytes",
            response.status_code,
            len(response.text),
        )

        soup = BeautifulSoup(response.text, "html.parser")
        records = self._extract_records(soup)
        logger.info("Extracao concluida: %s registros dinamicos", len(records))
        return records

    def _get(self, url: str) -> requests.Response:
        return requests.get(
            url,
            headers={"User-Agent": self.user_agent},
            timeout=self.timeout_seconds,
        )

    def _extract_records(self, soup: BeautifulSoup) -> list[ScrapedRecord]:
        source = self._source_host()
        collected_at = datetime.now().replace(microsecond=0)
        title = self._page_title(soup)
        candidates = self._content_candidates(soup)

        records = [
            ScrapedRecord(
                source=source,
                category=category,
                title=title,
                text=text,
                collected_at=collected_at,
            )
            for category, text in candidates
        ]

        if records:
            return records

        fallback = soup.get_text(" ", strip=True)
        if not fallback:
            return []

        return [
            ScrapedRecord(
                source=source,
                category="conteudo",
                title=title,
                text=fallback[:500],
                collected_at=collected_at,
            )
        ]

    def _source_host(self) -> str:
        parsed = urlparse(self.target_url)
        return parsed.netloc or self.target_url

    @staticmethod
    def _page_title(soup: BeautifulSoup) -> str:
        if soup.title and soup.title.string:
            return soup.title.string.strip()
        heading = soup.find(["h1", "h2"])
        return heading.get_text(" ", strip=True) if heading else "Portal Ponto Agil"

    @staticmethod
    def _content_candidates(soup: BeautifulSoup) -> list[tuple[str, str]]:
        records: list[tuple[str, str]] = []

        meta_description = soup.find("meta", attrs={"name": "description"})
        if meta_description and meta_description.get("content"):
            records.append(("resumo", str(meta_description["content"]).strip()))

        records.extend(_domain_paragraph_records(soup))
        records.extend(_plan_records(soup))
        records.extend(_heading_records(soup))

        if records:
            return _unique_records(records)[:15]

        return [
            ("conteudo", text)
            for text in _meaningful_texts(soup.body.stripped_strings if soup.body else [])
        ][:10]


def _heading_records(soup: BeautifulSoup) -> list[tuple[str, str]]:
    headings = []
    for heading in soup.find_all(["h1", "h2", "h3", "h4"]):
        text = " ".join(heading.get_text(" ", strip=True).split())
        if len(text) >= 12:
            headings.append(("secao", text))
    return headings


def _domain_paragraph_records(soup: BeautifulSoup) -> list[tuple[str, str]]:
    keywords = {
        "ponto",
        "jornada",
        "rh",
        "reconhecimento facial",
        "geolocalizacao",
        "geolocalização",
        "auditoria",
        "portaria",
        "absenteismo",
        "absenteísmo",
        "turnover",
        "colaboradores",
        "relatorios",
        "relatórios",
    }
    records = []

    for paragraph in soup.find_all(["p", "li"]):
        text = " ".join(paragraph.get_text(" ", strip=True).split())
        normalized = text.lower()
        if len(text) < 30:
            continue
        if any(keyword in normalized for keyword in keywords):
            records.append(("informacao_dominio", text[:500]))

    return records


def _plan_records(soup: BeautifulSoup) -> list[tuple[str, str]]:
    plan_names = {"essencial", "profissional", "completo"}
    records = []

    for heading in soup.find_all(["h3", "h4"]):
        name = " ".join(heading.get_text(" ", strip=True).split())
        if name.lower() not in plan_names:
            continue

        details = [name]
        for sibling in heading.find_all_next(["p", "li"], limit=6):
            text = " ".join(sibling.get_text(" ", strip=True).split())
            if len(text) >= 10:
                details.append(text)

        records.append(("plano", " | ".join(details)[:500]))

    return records


def _meaningful_texts(values: Iterable[str]) -> list[str]:
    ignored = {"entrar", "login", "senha", "usuario", "usuário"}
    texts = []

    for value in values:
        normalized = " ".join(value.split())
        if len(normalized) < 20:
            continue
        if normalized.lower() in ignored:
            continue
        texts.append(normalized[:500])

    return texts


def _unique_records(values: Iterable[tuple[str, str]]) -> list[tuple[str, str]]:
    seen: set[str] = set()
    result: list[tuple[str, str]] = []

    for category, text in values:
        key = text.lower()
        if key in seen:
            continue
        seen.add(key)
        result.append((category, text))

    return result
