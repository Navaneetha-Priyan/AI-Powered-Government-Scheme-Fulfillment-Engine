"""Seed the relational scheme catalogue from the canonical repository data.

Usage from the backend directory::

    python -m scripts.seed_schemes

The command changes only ``government_schemes``. It does not delete rows,
modify eligibility rules, process PDFs, or touch citizen data.
"""
from __future__ import annotations

import json
import re
from dataclasses import dataclass
from typing import Any

from sqlalchemy.orm import Session

from app.database.connection import SessionLocal
from app.models.government_scheme import GovernmentScheme, SchemeStatus
from app.services.eligibility_catalog_service import load_eligibility_catalogue
from app.services.scheme_presentation_service import get_presentation_by_scheme_id
from scripts.sync_scheme_catalog import derive_catalog_fields


@dataclass(frozen=True)
class SeedResult:
    created: int
    updated: int
    total: int


def _normalized_name(value: str) -> str:
    value = re.sub(r"[_\-]+", " ", (value or "").lower())
    value = re.sub(r"[^a-z0-9\s]", " ", value)
    return re.sub(r"\s+", " ", value).strip()


def _candidate_names(entry: Any, presentation: dict[str, Any]) -> set[str]:
    names = {
        entry.scheme_name,
        entry.pdf_filename.rsplit(".", 1)[0],
        presentation.get("display_name", ""),
    }
    names.update(
        filename.rsplit(".", 1)[0] for filename in entry.alternate_pdf_filenames
    )
    return {_normalized_name(name) for name in names if name}


def _find_existing(
    db: Session,
    canonical_id: str,
    candidate_names: set[str],
) -> GovernmentScheme | None:
    existing = (
        db.query(GovernmentScheme)
        .filter(GovernmentScheme.canonical_scheme_id == canonical_id)
        .one_or_none()
    )
    if existing is not None:
        return existing

    for row in db.query(GovernmentScheme).all():
        if _normalized_name(row.scheme_name) in candidate_names:
            return row
    return None


def _scheme_payload(entry: Any, presentation: dict[str, Any]) -> dict[str, Any]:
    scheme_name = presentation.get("display_name") or entry.scheme_name
    source_files = {entry.pdf_filename, *entry.alternate_pdf_filenames}
    category, department, government_level = derive_catalog_fields(
        entry.scheme_name, source_files
    )
    return {
        "canonical_scheme_id": entry.scheme_id,
        "scheme_name": scheme_name,
        "description": presentation.get("short_description") or entry.scheme_name,
        "category": category,
        "department": department,
        "government_level": government_level,
        "state": "Tamil Nadu" if government_level == "state" else None,
        "benefits": json.dumps(presentation.get("benefits", []), ensure_ascii=False),
        "eligibility_summary": presentation.get("eligibility_summary") or None,
        "required_documents": json.dumps(
            presentation.get("documents", []), ensure_ascii=False
        ),
        "application_process": json.dumps(
            presentation.get("application", []), ensure_ascii=False
        ),
        "official_link": None,
        "language": "en",
        "status": SchemeStatus.ACTIVE,
        "is_deleted": False,
    }


def seed_schemes(db: Session) -> SeedResult:
    """Create or update all schemes in the canonical eligibility catalogue."""
    created = 0
    updated = 0

    for entry in load_eligibility_catalogue():
        presentation = get_presentation_by_scheme_id(entry.scheme_id) or {}
        names = _candidate_names(entry, presentation)
        scheme = _find_existing(db, entry.scheme_id, names)
        payload = _scheme_payload(entry, presentation)
        if scheme is None:
            db.add(GovernmentScheme(**payload))
            created += 1
        else:
            for field, value in payload.items():
                setattr(scheme, field, value)
            updated += 1

    db.commit()
    return SeedResult(created=created, updated=updated, total=len(load_eligibility_catalogue()))


def main() -> None:
    db = SessionLocal()
    try:
        result = seed_schemes(db)
        print(
            f"Seeded {result.total} canonical schemes "
            f"(created={result.created}, updated={result.updated})."
        )
    finally:
        db.close()


if __name__ == "__main__":
    main()