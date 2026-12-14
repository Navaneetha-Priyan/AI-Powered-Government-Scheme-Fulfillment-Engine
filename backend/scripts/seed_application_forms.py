"""Seed verified application availability for schemes already in the database.

Run after ``alembic upgrade head`` from the backend directory with
``python -m scripts.seed_application_forms``.
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Any

from sqlalchemy.orm import Session

from app.database.connection import SessionLocal
from app.models.application_form import SchemeApplicationForm
from app.models.government_scheme import GovernmentScheme


PMAYG_MANUAL = (
    "https://pmayg.dord.gov.in/netiayHome/Document/"
    "Document-PMAYG-Registratio-Manual.pdf"
)


@dataclass(frozen=True)
class FormConfiguration:
    form_name: str
    description: str
    form_type: str
    source_url: str | None = None
    application_url: str | None = None
    fields: tuple[dict[str, Any], ...] = ()


VERIFIED_CONFIGURATIONS: dict[str, FormConfiguration] = {
    "pm-kisan": FormConfiguration(
        form_name="Official PM-KISAN online registration",
        description=(
            "Apply on the official PM-KISAN portal. This app does not collect "
            "or submit the portal's application."
        ),
        form_type="external_portal",
        source_url="https://agriwelfare.gov.in/offerings/schemes-services/pm-kisan",
        application_url="https://pmkisan.gov.in/",
    ),
    "pmfby": FormConfiguration(
        form_name="Official PMFBY farmer registration",
        description=(
            "Complete farmer registration and crop-insurance enrollment on "
            "the official PMFBY portal."
        ),
        form_type="external_portal",
        source_url="https://pmfby.gov.in/",
        application_url="https://www.pmfby.gov.in/farmerRegistrationForm/",
    ),
    "pm-svanidhi": FormConfiguration(
        form_name="Official PM SVANidhi portal",
        description=(
            "Continue on the Ministry of Housing and Urban Affairs' official "
            "PM SVANidhi portal."
        ),
        form_type="external_portal",
        source_url="https://pmsvanidhi.mohua.gov.in/",
        application_url="https://pmsvanidhi.mohua.gov.in/",
    ),
    "pmay-g": FormConfiguration(
        form_name="PMAY-G beneficiary information worksheet",
        description=(
            "Generated preparation worksheet based on the official PMAY-G "
            "beneficiary-registration manual. It is not an official form and "
            "does not submit a beneficiary registration."
        ),
        form_type="generated_worksheet",
        source_url=PMAYG_MANUAL,
        application_url="https://pmayg.dord.gov.in/netiayHome/home.aspx",
        fields=(
            {
                "key": "beneficiary_name",
                "label": "Beneficiary name",
                "field_type": "text",
                "section": "Applicant information",
                "required": True,
                "source": "citizen.full_name",
            },
            {
                "key": "gender",
                "label": "Gender",
                "field_type": "dropdown",
                "section": "Applicant information",
                "required": True,
                "source": "citizen.gender",
                "options": [
                    {"label": "Female", "value": "female"},
                    {"label": "Male", "value": "male"},
                    {"label": "Other", "value": "other"},
                    {"label": "Prefer not to say", "value": "prefer_not_to_say"},
                ],
            },
            {
                "key": "mobile_number",
                "label": "Mobile number",
                "field_type": "phone",
                "section": "Applicant information",
                "required": True,
                "source": "citizen.phone",
            },
            {
                "key": "aadhaar_number",
                "label": "Aadhaar number",
                "field_type": "text",
                "section": "Applicant information",
                "required": False,
                "source": "citizen.aadhaar_number",
            },
            {
                "key": "ownership_type",
                "label": "Beneficiary ownership type",
                "field_type": "text",
                "section": "Household and eligibility details",
                "required": True,
                "source": "land.ownership_type",
                "help_text": "Use the ownership category applicable to the official registration.",
            },
            {
                "key": "person_with_disability",
                "label": "Person with disability",
                "field_type": "boolean",
                "section": "Household and eligibility details",
                "required": False,
                "source": "profile.is_disabled",
            },
            {
                "key": "disability_type",
                "label": "Disability type",
                "field_type": "text",
                "section": "Household and eligibility details",
                "required": False,
                "source": "profile.disability_type",
            },
            {
                "key": "disability_percentage",
                "label": "Disability percentage",
                "field_type": "number",
                "section": "Household and eligibility details",
                "required": False,
                "source": "profile.disability_percentage",
            },
            {
                "key": "bank_account_name",
                "label": "Beneficiary name as recorded by the bank",
                "field_type": "text",
                "section": "Bank details",
                "required": False,
                "source": "manual",
            },
            {
                "key": "mgnrega_job_card_number",
                "label": "MGNREGA job card number",
                "field_type": "text",
                "section": "Household and eligibility details",
                "required": False,
                "source": "manual",
            },
            {
                "key": "wants_loan",
                "label": "Interested in the optional PMAY-G loan",
                "field_type": "checkbox",
                "section": "Additional details",
                "required": False,
                "source": "manual",
            },
            {
                "key": "loan_amount",
                "label": "Requested loan amount",
                "field_type": "number",
                "section": "Additional details",
                "required": False,
                "source": "manual",
            },
        ),
    ),
}


def seed_application_forms(db: Session) -> tuple[int, int]:
    """Create missing availability records without replacing existing forms."""
    created = 0
    preserved = 0
    schemes = db.query(GovernmentScheme).filter(
        GovernmentScheme.is_deleted.is_(False)
    ).order_by(GovernmentScheme.scheme_name).all()

    for scheme in schemes:
        active = db.query(SchemeApplicationForm.id).filter(
            SchemeApplicationForm.scheme_id == scheme.id,
            SchemeApplicationForm.is_active.is_(True),
        ).first()
        if active:
            preserved += 1
            continue

        configuration = VERIFIED_CONFIGURATIONS.get(
            (scheme.canonical_scheme_id or "").strip().lower()
        )
        if configuration:
            form = SchemeApplicationForm(
                scheme_id=scheme.id,
                form_name=configuration.form_name,
                description=configuration.description,
                version=1,
                fields=list(configuration.fields),
                form_type=configuration.form_type,
                verification_status="verified",
                source_url=configuration.source_url,
                application_url=configuration.application_url,
                is_active=True,
            )
        else:
            form = SchemeApplicationForm(
                scheme_id=scheme.id,
                form_name="Application availability",
                description=(
                    "No verified application form or official portal is "
                    "configured for this scheme."
                ),
                version=1,
                fields=[],
                form_type="unavailable",
                verification_status="unverified",
                is_active=True,
            )
        db.add(form)
        created += 1

    db.commit()
    return created, preserved


def main() -> None:
    db = SessionLocal()
    try:
        created, preserved = seed_application_forms(db)
        print(
            "Application availability seeded for existing schemes "
            f"(created={created}, existing active forms preserved={preserved})."
        )
    finally:
        db.close()


if __name__ == "__main__":
    main()
