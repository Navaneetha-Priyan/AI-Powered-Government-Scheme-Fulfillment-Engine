"""Import application-assist forms for schemes already in the catalogue."""
from __future__ import annotations

import argparse
import json
import re
import unicodedata
from pathlib import Path
from typing import Any

from sqlalchemy.orm import Session

from app.database.connection import SessionLocal
from app.models.application_form import SchemeApplicationForm
from app.models.government_scheme import GovernmentScheme


DEFAULT_FORMS_PATH = (
    Path(__file__).resolve().parents[2]
    / "storage"
    / "scheme_forms"
    / "scheme_forms.json"
)
IGNORED_NAME_TOKENS = {
    "and",
    "bharat",
    "for",
    "government",
    "india",
    "mantri",
    "mission",
    "national",
    "of",
    "pm",
    "pradhan",
    "scheme",
    "the",
    "yojana",
}
SAFE_UNIQUE_MATCH_TOKENS = {"anganwadi", "saksham", "svanidhi", "vishwakarma"}
PROFILE_KEY_SOURCES = {
    "full_name": "citizen.full_name",
    "father_or_spouse_name": "profile.father_name",
    "dob": "citizen.date_of_birth",
    "gender": "citizen.gender",
    "mobile": "citizen.phone",
    "aadhaar_number": "citizen.aadhaar_number",
    "ration_card_number": "citizen.smart_ration_card",
    "address": "citizen.address",
    "village": "citizen.village",
    "block": "citizen.taluk",
    "district": "citizen.district",
    "state": "citizen.state",
    "pincode": "citizen.pincode",
    "social_category": "profile.caste",
    "annual_income": "profile.annual_income",
    "bank_name": "document.bank_passbook",
    "bank_account_number": "document.bank_passbook",
    "ifsc": "document.bank_passbook",
    "land_area_acres": "land.land_area",
    "survey_number": "land.survey_number",
}


def _normalize(value: Any) -> str:
    decomposed = unicodedata.normalize("NFKD", str(value))
    ascii_value = decomposed.encode("ascii", "ignore").decode("ascii")
    return re.sub(r"[^a-z0-9]+", "", ascii_value.casefold())


def _tokens(value: Any) -> set[str]:
    decomposed = unicodedata.normalize("NFKD", str(value))
    ascii_value = decomposed.encode("ascii", "ignore").decode("ascii")
    return {
        token
        for token in re.findall(r"[a-z0-9]+", ascii_value.casefold())
        if token not in IGNORED_NAME_TOKENS
    }


def _match_scheme(
    source: dict[str, Any], schemes: list[GovernmentScheme]
) -> GovernmentScheme | None:
    source_id = str(source.get("scheme_id", "")).strip()
    if source_id:
        by_id = [scheme for scheme in schemes if str(scheme.id) == source_id]
        if len(by_id) == 1:
            return by_id[0]

    source_name = str(source.get("scheme_name", ""))
    source_aliases = {
        _normalize(source.get("slug", "")),
        _normalize(source_name),
        *(
            _normalize(alias)
            for alias in re.findall(r"\(([^)]*)\)", source_name)
        ),
    } - {""}
    exact = []
    for scheme in schemes:
        canonical = _normalize(scheme.canonical_scheme_id or "")
        aliases = {
            _normalize(scheme.canonical_scheme_id or ""),
            _normalize(scheme.scheme_name),
        }
        if source_aliases & aliases:
            exact.append(scheme)
    if len(exact) == 1:
        return exact[0]
    if len(exact) > 1:
        return None

    source_tokens = _tokens(source.get("scheme_name", "")) | _tokens(
        source.get("slug", "")
    )
    candidates: list[tuple[int, GovernmentScheme]] = []
    for scheme in schemes:
        candidate_name = " ".join(
            value
            for value in (scheme.canonical_scheme_id, scheme.scheme_name)
            if value
        )
        candidate_tokens = _tokens(candidate_name)
        shared = source_tokens & candidate_tokens
        distinctive = {token for token in shared if len(token) >= 4}
        safe_unique = distinctive & SAFE_UNIQUE_MATCH_TOKENS
        if len(distinctive) >= 3 or safe_unique:
            candidates.append((len(distinctive) + (2 if safe_unique else 0), scheme))

    candidates.sort(key=lambda candidate: candidate[0], reverse=True)
    if not candidates:
        return None
    if len(candidates) > 1 and candidates[0][0] == candidates[1][0]:
        return None
    return candidates[0][1]


def _normalized_fields(source_fields: list[dict[str, Any]]) -> list[dict[str, Any]]:
    fields = []
    for index, source_field in enumerate(source_fields):
        field = dict(source_field)
        field_type = str(field.get("type", "text"))
        field["field_type"] = field_type
        field["source"] = PROFILE_KEY_SOURCES.get(
            str(field.get("profile_key", "")), "manual"
        )
        field["editable"] = True
        field["order"] = index
        fields.append(field)
    return fields


def _configuration(source: dict[str, Any]) -> dict[str, Any]:
    application_type = str(source.get("application_type", "application"))
    if application_type not in {"application", "automatic_entitlement"}:
        raise ValueError(f"Unsupported application_type: {application_type}")
    fields = source.get("fields")
    required_documents = source.get("required_documents")
    if not isinstance(fields, list) or not all(
        isinstance(field, dict) for field in fields
    ):
        raise ValueError("Every form definition needs a fields list")
    if not isinstance(required_documents, list) or not all(
        isinstance(document, str) and document.strip()
        for document in required_documents
    ):
        raise ValueError("Every form definition needs required_documents labels")

    return {
        "form_name": f"{source['scheme_name']} application-assist worksheet",
        "description": source.get("disclaimer"),
        "fields": _normalized_fields(fields),
        "form_type": "generated_worksheet",
        "verification_status": "unverified",
        "source_url": None,
        "application_url": None,
        "source_scheme_id": str(source["scheme_id"]),
        "application_type": application_type,
        "apply_channel": str(source.get("apply_channel", "")).strip(),
        "official_url": str(source.get("official_url", "")).strip() or None,
        "required_documents": [item.strip() for item in required_documents],
        "disclaimer": str(source.get("disclaimer", "")).strip() or None,
    }


def _same_configuration(
    form: SchemeApplicationForm, configuration: dict[str, Any]
) -> bool:
    return all(
        getattr(form, name) == value
        for name, value in configuration.items()
    )


def seed_scheme_forms(
    db: Session,
    forms: list[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    if forms is None:
        forms = json.loads(DEFAULT_FORMS_PATH.read_text(encoding="utf-8"))
    if not isinstance(forms, list):
        raise ValueError("scheme_forms.json must contain a list")

    schemes = db.query(GovernmentScheme).filter(
        GovernmentScheme.is_deleted.is_(False)
    ).all()
    result: dict[str, Any] = {
        "created": 0,
        "updated": 0,
        "unchanged": 0,
        "unmatched": [],
    }
    try:
        for source in forms:
            if not isinstance(source, dict) or "scheme_id" not in source:
                raise ValueError("Every form definition needs a scheme_id")
            scheme = _match_scheme(source, schemes)
            if scheme is None:
                result["unmatched"].append(
                    {
                        "scheme_id": source.get("scheme_id"),
                        "scheme_name": source.get("scheme_name"),
                    }
                )
                continue

            configuration = _configuration(source)
            active = db.query(SchemeApplicationForm).filter(
                SchemeApplicationForm.scheme_id == scheme.id,
                SchemeApplicationForm.is_active.is_(True),
            ).order_by(SchemeApplicationForm.version.desc()).first()
            if active is not None and _same_configuration(active, configuration):
                result["unchanged"] += 1
                continue

            version = (
                db.query(SchemeApplicationForm.version)
                .filter(SchemeApplicationForm.scheme_id == scheme.id)
                .order_by(SchemeApplicationForm.version.desc())
                .scalar()
                or 0
            ) + 1
            if active is not None:
                active.is_active = False
                result["updated"] += 1
            else:
                result["created"] += 1
            db.add(
                SchemeApplicationForm(
                    scheme_id=scheme.id,
                    version=version,
                    is_active=True,
                    **configuration,
                )
            )
        db.commit()
    except Exception:
        db.rollback()
        raise
    return result


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", type=Path, default=DEFAULT_FORMS_PATH)
    args = parser.parse_args()
    forms = json.loads(args.input.read_text(encoding="utf-8"))
    db = SessionLocal()
    try:
        result = seed_scheme_forms(db, forms)
        print(
            "Scheme forms imported: "
            f"created={result['created']}, updated={result['updated']}, "
            f"unchanged={result['unchanged']}, "
            f"unmatched={len(result['unmatched'])}"
        )
        for unmatched in result["unmatched"]:
            print(
                f"Unmatched scheme {unmatched['scheme_id']}: "
                f"{unmatched['scheme_name']}"
            )
    finally:
        db.close()


if __name__ == "__main__":
    main()
