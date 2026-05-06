from dataclasses import dataclass

from src.scraper import ScrapedRecord


@dataclass(frozen=True)
class CheckInPayload:
    collaboratorId: int
    plannedActivities: list[str]

    def to_dict(self) -> dict[str, int | list[str]]:
        return {
            "collaboratorId": self.collaboratorId,
            "plannedActivities": self.plannedActivities,
        }


@dataclass(frozen=True)
class CheckOutPayload:
    completedPlannedActivityIds: list[int]
    unplannedActivities: list[str]

    def to_dict(self) -> dict[str, list[int] | list[str]]:
        return {
            "completedPlannedActivityIds": self.completedPlannedActivityIds,
            "unplannedActivities": self.unplannedActivities,
        }


def build_check_in_payload(records: list[ScrapedRecord], collaborator_id: int) -> CheckInPayload:
    return CheckInPayload(
        collaboratorId=collaborator_id,
        plannedActivities=_activity_descriptions(records),
    )


def build_check_out_payload(open_session: dict, records: list[ScrapedRecord]) -> CheckOutPayload:
    planned_activity_ids = [
        activity["id"]
        for activity in open_session.get("activities", [])
        if activity.get("type") == "PLANEJADA"
    ]

    return CheckOutPayload(
        completedPlannedActivityIds=planned_activity_ids,
        unplannedActivities=_activity_descriptions(records),
    )


def _activity_descriptions(records: list[ScrapedRecord]) -> list[str]:
    descriptions = []
    seen = set()

    for record in records:
        description = _build_description(record)
        normalized = description.lower()
        if normalized in seen:
            continue
        seen.add(normalized)
        descriptions.append(description[:255])

    return descriptions[:5]


def _build_description(record: ScrapedRecord) -> str:
    category = record.category.replace("_", " ").strip()
    text = record.text.strip()

    if category:
        return f"RPA Portal Ponto Agil - {category}: {text}"

    return f"RPA Portal Ponto Agil: {text}"
