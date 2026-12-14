from datetime import datetime
import fitz

from app.models.citizen import Citizen, Gender
from app.models.application import Application
from app.models.application_form import SchemeApplicationForm
from app.models.citizen_profile import CitizenProfile, LandRecord
from app.models.government_scheme import GovernmentScheme, SchemeStatus
from scripts.seed_application_forms import seed_application_forms
from scripts.seed_scheme_forms import seed_scheme_forms


def _scheme(db):
    scheme = GovernmentScheme(
        id="application-api-scheme",
        canonical_scheme_id="pm-kisan",
        scheme_name="PM Kisan API Test",
        description="Farmer support scheme for API testing",
        category="agriculture",
        department="Agriculture",
        government_level="central",
        status=SchemeStatus.ACTIVE,
        required_documents="Aadhaar, land record, bank account",
        application_process="Submit the completed application",
    )
    db.add(scheme)
    db.commit()
    return scheme


def _configure_form(db, scheme):
    from app.models.application_form import SchemeApplicationForm

    db.add(SchemeApplicationForm(
        scheme_id=scheme.id,
        form_name="Test application preparation form",
        version=1,
        form_type="generated_worksheet",
        verification_status="verified",
        source_url="https://example.test/application-form",
        fields=[
            {"key": "applicant_name", "label": "Applicant name", "source": "citizen.full_name", "required": True},
            {"key": "aadhaar_number", "label": "Aadhaar number", "source": "citizen.aadhaar_number", "required": True},
            {"key": "bank_account_number", "label": "Bank account number", "source": "manual", "required": True},
            {"key": "ifsc_code", "label": "IFSC code", "source": "manual", "required": True},
        ],
    ))
    db.commit()


def test_application_api_completes_authenticated_pdf_flow(client, test_db, auth_headers_with_aadhaar, tmp_path, monkeypatch):
    scheme = _scheme(test_db)
    _configure_form(test_db, scheme)
    citizen = test_db.query(Citizen).filter(Citizen.email == "farmer@example.com").one()
    citizen.date_of_birth = datetime(1991, 6, 15)
    citizen.address_line1 = "12 Farm Road"
    test_db.add(CitizenProfile(citizen_id=citizen.id, annual_income=85000, is_farmer=True, farmer_id="F-1"))
    test_db.add(LandRecord(citizen_id=citizen.id, land_area=2.5, survey_number="S-10"))
    test_db.commit()
    monkeypatch.setattr("app.services.application_service.settings.UPLOAD_DIR", str(tmp_path))

    requirements = client.get("/api/applications/requirements/pm-kisan", headers=auth_headers_with_aadhaar)
    assert requirements.status_code == 200
    assert requirements.json()["data"]["form_id"]
    assert requirements.json()["data"]["form_version"] == 1
    assert any(field["key"] == "bank_account_number" for field in requirements.json()["data"]["fields"])

    created = client.post(
        "/api/applications/drafts",
        headers=auth_headers_with_aadhaar,
        json={"scheme_id": "pm-kisan", "data": {}},
    )
    assert created.status_code == 201
    application = created.json()["data"]
    assert application["status"] == "missing_information"
    assert set(application["missing_required_fields"]) == {"bank_account_number", "ifsc_code"}

    updated = client.put(
        f"/api/applications/{application['id']}",
        headers=auth_headers_with_aadhaar,
        json={"data": {"bank_account_number": "1234567890", "ifsc_code": "BANK0001"}},
    )
    assert updated.status_code == 200
    assert updated.json()["data"]["status"] == "ready"
    restored = client.get("/api/applications/draft/pm-kisan", headers=auth_headers_with_aadhaar)
    assert restored.status_code == 200
    assert restored.json()["data"]["id"] == application["id"]
    assert restored.json()["data"]["application_data"]["bank_account_number"] == "1234567890"
    assert restored.json()["data"]["completion_percentage"] >= 90

    validated = client.post(
        f"/api/applications/{application['id']}/validate",
        headers=auth_headers_with_aadhaar,
    )
    assert validated.status_code == 200
    assert validated.json()["data"]["status"] == "ready"

    generated = client.post(f"/api/applications/{application['id']}/generate-pdf", headers=auth_headers_with_aadhaar)
    assert generated.status_code == 200
    assert generated.json()["data"]["status"] == "generated"
    assert generated.json()["data"]["generated_at"]

    history = client.get(
        "/api/applications/my-applications",
        headers=auth_headers_with_aadhaar,
    )
    assert history.status_code == 200
    assert len(history.json()["data"]) == 1
    assert history.json()["data"][0]["status"] == "generated"

    pdf = client.get(f"/api/applications/{application['id']}/download", headers=auth_headers_with_aadhaar)
    assert pdf.status_code == 200
    assert pdf.headers["content-type"] == "application/pdf"
    assert pdf.content.startswith(b"%PDF")
    generated_pdf = fitz.open(stream=pdf.content, filetype="pdf")
    generated_text = "\n".join(page.get_text() for page in generated_pdf)
    assert "PM Kisan API Test" in generated_text
    assert "XXXX XXXX" in generated_text
    assert citizen.aadhaar_number not in generated_text

    outside_pdf = tmp_path / "outside.pdf"
    outside_pdf.write_bytes(b"%PDF-1.4 private")
    saved_application = test_db.query(Application).filter_by(id=application["id"]).one()
    saved_application.generated_file_path = str(outside_pdf)
    test_db.commit()
    tampered_path = client.get(
        f"/api/applications/{application['id']}/pdf",
        headers=auth_headers_with_aadhaar,
    )
    assert tampered_path.status_code == 404

    other = client.post(
        "/auth/register",
        json={
            "email": "pdf-other@example.com",
            "phone": "9876543213",
            "full_name": "Other PDF User",
            "password": "TestPass123!",
            "confirm_password": "TestPass123!",
            "district": "Chennai",
            "state": "Tamil Nadu",
        },
    )
    other_headers = {"Authorization": f"Bearer {other.json()['data']['access_token']}"}
    assert client.get(f"/api/applications/{application['id']}/pdf", headers=other_headers).status_code == 404


def test_application_api_cannot_read_another_citizens_application(client, test_db, auth_headers_with_aadhaar):
    scheme = _scheme(test_db)
    _configure_form(test_db, scheme)
    created = client.post(
        "/api/applications",
        headers=auth_headers_with_aadhaar,
        json={"scheme_id": "pm-kisan", "data": {}},
    )
    application_id = created.json()["data"]["id"]

    other = client.post(
        "/auth/register",
        json={
            "email": "other@example.com",
            "phone": "9876543212",
            "full_name": "Other User",
            "password": "TestPass123!",
            "confirm_password": "TestPass123!",
            "district": "Chennai",
            "state": "Tamil Nadu",
        },
    )
    other_headers = {"Authorization": f"Bearer {other.json()['data']['access_token']}"}
    response = client.get(f"/api/applications/{application_id}", headers=other_headers)
    assert response.status_code == 404


def test_application_form_configuration_and_draft_restore(client, test_db, auth_headers_with_aadhaar, monkeypatch):
    scheme = _scheme(test_db)
    payload = {"form_name": "Supported citizen form", "description": "Configured test form", "form_type": "generated_worksheet", "verification_status": "verified", "source_url": "https://example.test/supported-form", "fields": [
        {"key": "applicant_name", "label": "Applicant name", "field_type": "text", "required": True, "source": "citizen.full_name"},
        {"key": "reference", "label": "Reference", "field_type": "text", "required": True, "source": "manual"},
    ]}
    denied = client.put(
        f"/api/applications/forms/{scheme.id}",
        headers=auth_headers_with_aadhaar,
        json=payload,
    )
    assert denied.status_code == 503
    monkeypatch.setattr("app.api.application_routes.settings.APPLICATION_FORM_ADMIN_KEY", "test-form-admin-key")
    headers = {**auth_headers_with_aadhaar, "X-Application-Form-Key": "test-form-admin-key"}
    configured = client.put(f"/api/applications/forms/{scheme.id}", headers=headers, json=payload)
    assert configured.status_code == 200
    assert configured.json()["data"]["version"] == 1
    requirements = client.get(f"/api/applications/requirements/{scheme.id}", headers=auth_headers_with_aadhaar)
    assert [field["key"] for field in requirements.json()["data"]["fields"]] == ["applicant_name", "reference"]

    created = client.post("/api/applications", headers=auth_headers_with_aadhaar, json={"scheme_id": scheme.id, "data": {}})
    application = created.json()["data"]
    assert application["form_version"] == 1
    restored = client.get(f"/api/applications/draft/{scheme.id}", headers=auth_headers_with_aadhaar)
    assert restored.status_code == 200
    assert restored.json()["data"]["id"] == application["id"]


def test_unconfigured_scheme_reports_application_unavailable(
    client, test_db, auth_headers_with_aadhaar
):
    _scheme(test_db)

    response = client.get(
        "/api/applications/schemes/pm-kisan/form",
        headers=auth_headers_with_aadhaar,
    )
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["form_type"] == "unavailable"
    assert data["available"] is False
    assert data["fields"] == []
    assert "not currently available" in data["availability_message"]


def test_external_portal_form_does_not_create_local_application(
    client, test_db, auth_headers_with_aadhaar, monkeypatch
):
    scheme = _scheme(test_db)
    monkeypatch.setattr(
        "app.api.application_routes.settings.APPLICATION_FORM_ADMIN_KEY",
        "form-admin-key",
    )
    configured = client.put(
        f"/api/applications/forms/{scheme.id}",
        headers={
            **auth_headers_with_aadhaar,
            "X-Application-Form-Key": "form-admin-key",
        },
        json={
            "form_name": "Official external portal",
            "form_type": "external_portal",
            "verification_status": "verified",
            "source_url": "https://example.gov/scheme",
            "application_url": "https://example.gov/apply",
        },
    )
    assert configured.status_code == 200

    requirements = client.get(
        f"/api/applications/schemes/{scheme.id}/form",
        headers=auth_headers_with_aadhaar,
    )
    assert requirements.json()["data"]["form_type"] == "external_portal"
    assert requirements.json()["data"]["application_url"] == "https://example.gov/apply"
    draft = client.post(
        "/api/applications/drafts",
        headers=auth_headers_with_aadhaar,
        json={"scheme_id": scheme.id, "data": {}},
    )
    assert draft.status_code == 409


def test_seed_marks_known_schemes_and_preserves_every_existing_scheme(
    test_db,
):
    pmayg = GovernmentScheme(
        id="application-pmayg-seed",
        canonical_scheme_id="pmay-g",
        scheme_name="PMAY-G seed test",
        description="PMAY-G test scheme",
        category="housing",
        department="Rural Development",
        government_level="central",
        status=SchemeStatus.ACTIVE,
    )
    pmkisan = _scheme(test_db)
    test_db.add(pmayg)
    test_db.commit()

    created, preserved = seed_application_forms(test_db)
    assert created == 2
    assert preserved == 0
    created_again, preserved_again = seed_application_forms(test_db)
    assert created_again == 0
    assert preserved_again == 2

    pmay_requirements = test_db.query(SchemeApplicationForm).filter_by(
        scheme_id=pmayg.id
    ).one()
    assert pmay_requirements.form_type == "generated_worksheet"
    assert pmay_requirements.verification_status == "verified"
    assert all(
        "official" not in field["label"].lower()
        for field in pmay_requirements.fields
    )

    pmkisan_form = test_db.query(SchemeApplicationForm).filter_by(
        scheme_id=pmkisan.id
    ).one()
    assert pmkisan_form.form_type == "external_portal"
    assert pmkisan_form.fields == []


def test_imported_form_is_idempotent_and_resolves_numeric_scheme_id(
    client, test_db, auth_headers_with_aadhaar
):
    scheme = _scheme(test_db)
    citizen = test_db.query(Citizen).filter(
        Citizen.email == "farmer@example.com"
    ).one()
    citizen.gender = Gender.MALE
    citizen.date_of_birth = datetime(1990, 4, 12)
    test_db.commit()
    definition = {
        "scheme_id": 1,
        "slug": "pm-kisan",
        "scheme_name": scheme.scheme_name,
        "application_type": "application",
        "apply_channel": "Official scheme office",
        "official_url": "https://example.gov/scheme",
        "required_documents": ["Identity proof"],
        "disclaimer": "Preparation worksheet only; not an official form.",
        "fields": [
            {
                "key": "full_name",
                "label": "Full name",
                "type": "text",
                "required": True,
                "profile_key": "full_name",
            },
            {
                "key": "dob",
                "label": "Date of birth",
                "type": "date",
                "required": True,
                "profile_key": "dob",
            },
            {
                "key": "gender",
                "label": "Gender",
                "type": "select",
                "required": True,
                "options": ["Male", "Female", "Transgender"],
                "profile_key": "gender",
            },
        ],
    }

    first = seed_scheme_forms(test_db, [definition])
    second = seed_scheme_forms(test_db, [definition])
    assert first["created"] == 1
    assert second["unchanged"] == 1
    assert test_db.query(SchemeApplicationForm).filter_by(
        scheme_id=scheme.id,
        is_active=True,
    ).count() == 1

    response = client.get(
        "/api/applications/schemes/1/form",
        headers=auth_headers_with_aadhaar,
    )
    assert response.status_code == 200
    data = response.json()["data"]
    assert data["application_type"] == "application"
    assert data["apply_channel"] == "Official scheme office"
    assert data["required_documents"] == ["Identity proof"]
    assert data["fields"][2]["type"] == "select"
    assert data["fields"][2]["options"] == ["Male", "Female", "Transgender"]

    application = client.post(
        "/api/applications/drafts",
        headers=auth_headers_with_aadhaar,
        json={"scheme_id": "1", "data": {}},
    )
    assert application.status_code == 201
    assert application.json()["data"]["application_data"] == {
        "full_name": "Selvam Murugan",
        "dob": "1990-04-12",
        "gender": "Male",
    }
    missing_catalog_scheme = client.get(
        "/api/applications/schemes/24/form",
        headers=auth_headers_with_aadhaar,
    )
    assert missing_catalog_scheme.status_code == 404


def test_automatic_entitlement_does_not_create_an_application(
    client, test_db, auth_headers_with_aadhaar
):
    scheme = _scheme(test_db)
    seed_scheme_forms(
        test_db,
        [
            {
                "scheme_id": 29,
                "slug": "pm-poshan",
                "scheme_name": scheme.scheme_name,
                "application_type": "automatic_entitlement",
                "apply_channel": "Automatic for enrolled beneficiaries",
                "official_url": "https://example.gov/benefits",
                "required_documents": ["School enrolment record"],
                "disclaimer": "No separate application is required.",
                "fields": [
                    {
                        "key": "student_name",
                        "label": "Student name",
                        "type": "text",
                        "required": True,
                    }
                ],
            }
        ],
    )

    requirements = client.get(
        "/api/applications/schemes/29/form",
        headers=auth_headers_with_aadhaar,
    )
    assert requirements.status_code == 200
    data = requirements.json()["data"]
    assert data["application_type"] == "automatic_entitlement"
    assert data["available"] is False
    assert "No application is needed" in data["availability_message"]

    create = client.post(
        "/api/applications/drafts",
        headers=auth_headers_with_aadhaar,
        json={"scheme_id": "29", "data": {}},
    )
    assert create.status_code == 409
