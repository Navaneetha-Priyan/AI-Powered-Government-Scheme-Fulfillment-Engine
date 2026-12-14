from datetime import datetime
import fitz

from app.models.citizen import Citizen, Gender
from app.models.citizen_profile import CitizenProfile, LandRecord
from app.models.government_scheme import GovernmentScheme, SchemeStatus
from app.models.application_form import SchemeApplicationForm
from app.models.citizen_document import UploadedDocument, ExtractedInformation, CitizenDocumentType, DocumentProcessStatus
from app.services.application_service import ApplicationService


def _citizen(db, *, citizen_id="citizen-1"):
    citizen = Citizen(
        id=citizen_id, email=f"{citizen_id}@example.com", phone="9876543210",
        password_hash="hash", full_name="Karthik Kumar", district="Coimbatore",
        state="Tamil Nadu", gender=Gender.MALE, date_of_birth=datetime(2003, 5, 10),
        address_line1="12 Market Road", village="Pollachi", taluk="Pollachi",
        pincode="642001", aadhaar_number="123456789012",
    )
    db.add(citizen)
    return citizen


def _scheme(db):
    scheme = GovernmentScheme(
        id="scheme-1", canonical_scheme_id="pm-kisan", scheme_name="PM Kisan",
        description="Farmer support", category="agriculture", department="Agriculture",
        government_level="central", status=SchemeStatus.ACTIVE,
        required_documents="Aadhaar, land record, bank account",
        application_process="Submit the completed application",
    )
    db.add(scheme)
    return scheme


def _form(db, scheme, fields):
    form = SchemeApplicationForm(
        scheme_id=scheme.id,
        form_name="Configured test application",
        version=1,
        fields=fields,
        form_type="generated_worksheet",
        verification_status="verified",
        source_url="https://example.test/application-form",
    )
    db.add(form)
    return form


def test_unconfigured_scheme_does_not_receive_invented_form_fields(test_db):
    _citizen(test_db)
    _scheme(test_db)
    test_db.commit()

    service = ApplicationService(test_db)
    scheme, form, fields = service.requirements("pm-kisan")
    assert scheme.id == "scheme-1"
    assert form is None
    assert fields == []

    try:
        service.create("citizen-1", "pm-kisan", {})
    except ValueError as exc:
        assert "not configured" in str(exc)
    else:
        raise AssertionError("An application was created without a configured form")


def test_document_upload_field_accepts_only_the_citizens_own_document(test_db):
    _citizen(test_db)
    scheme = _scheme(test_db)
    _form(test_db, scheme, [
        {
            "key": "bank_passbook",
            "label": "Bank passbook",
            "field_type": "document_upload",
            "document_type": "bank_passbook",
            "required": True,
            "source": "manual",
        },
    ])
    document = UploadedDocument(
        id="owned-bank-doc",
        citizen_id="citizen-1",
        document_type=CitizenDocumentType.BANK_PASSBOOK,
        original_file_name="passbook.pdf",
        file_path="private/passbook.pdf",
        file_size=20,
        mime_type="application/pdf",
        upload_status=DocumentProcessStatus.PROCESSED,
    )
    test_db.add(document)
    test_db.commit()

    service = ApplicationService(test_db)
    application = service.create(
        "citizen-1", scheme.id, {"bank_passbook": document.id}
    )
    assert application.status.value == "ready"

    try:
        service.update("another-citizen", application.id, {})
    except ValueError as exc:
        assert str(exc) == "Application not found"
    else:
        raise AssertionError("A different citizen accessed the application")

    try:
        service.update(
            "citizen-1", application.id, {"bank_passbook": "somebody-elses-id"}
        )
    except ValueError as exc:
        assert "not found" in str(exc)
    else:
        raise AssertionError("A document not owned by the citizen was accepted")


def test_application_maps_profile_and_reports_only_missing_user_fields(test_db):
    _citizen(test_db)
    scheme = _scheme(test_db)
    _form(test_db, scheme, [
        {"key": "applicant_name", "label": "Applicant name", "source": "citizen.full_name", "required": True},
        {"key": "annual_income", "label": "Annual income", "field_type": "number", "source": "profile.annual_income", "required": True},
        {"key": "land_area", "label": "Land area", "field_type": "number", "source": "land.land_area", "required": True},
        {"key": "bank_account_number", "label": "Bank account number", "source": "manual", "required": True},
        {"key": "ifsc_code", "label": "IFSC code", "source": "manual", "required": True},
    ])
    test_db.add(CitizenProfile(citizen_id="citizen-1", annual_income=85000, is_farmer=True, farmer_id="F-1"))
    test_db.add(LandRecord(citizen_id="citizen-1", land_area=2.5, survey_number="S-10", patta_number="P-10"))
    test_db.commit()

    application = ApplicationService(test_db).create("citizen-1", "pm-kisan", {})

    assert application.application_data["applicant_name"] == "Karthik Kumar"
    assert application.application_data["land_area"] == 2.5
    assert application.missing_required_fields == ["bank_account_number", "ifsc_code"]
    assert application.status.value == "missing_information"


def test_application_becomes_ready_and_generates_pdf(test_db, tmp_path, monkeypatch):
    _citizen(test_db)
    scheme = _scheme(test_db)
    _form(test_db, scheme, [
        {"key": "applicant_name", "label": "Applicant name", "source": "citizen.full_name", "required": True},
        {"key": "aadhaar_number", "label": "Aadhaar number", "source": "citizen.aadhaar_number", "required": True},
        {"key": "bank_account_number", "label": "Bank account number", "source": "manual", "required": True},
        {"key": "ifsc_code", "label": "IFSC code", "source": "manual", "required": True},
    ])
    test_db.add(CitizenProfile(citizen_id="citizen-1", annual_income=85000, is_farmer=True))
    test_db.add(LandRecord(citizen_id="citizen-1", land_area=2.5, survey_number="S-10"))
    test_db.commit()
    monkeypatch.setattr("app.services.application_service.settings.UPLOAD_DIR", str(tmp_path))

    service = ApplicationService(test_db)
    application = service.create("citizen-1", "pm-kisan", {"bank_account_number": "1234", "ifsc_code": "BANK0001"})
    assert application.status.value == "ready"
    generated = service.generate("citizen-1", application.id)

    assert generated.status.value == "generated"
    assert generated.generated_file_name == f"{application.id}.pdf"
    assert generated.generated_at is not None
    pdf = (tmp_path / "applications" / "citizen-1" / generated.generated_file_name).read_bytes()
    assert pdf.startswith(b"%PDF")
    document = fitz.open(stream=pdf, filetype="pdf")
    assert "XXXX XXXX 9012" in "\n".join(page.get_text() for page in document)

    edited = service.update(
        "citizen-1", application.id, {"bank_account_number": "5678"}
    )
    assert edited.status.value == "ready"
    assert edited.generated_at is None
    assert edited.generated_file_path is None
    assert service.generate("citizen-1", application.id).status.value == "generated"


def test_application_update_is_owner_scoped(test_db):
    _citizen(test_db)
    scheme = _scheme(test_db)
    _form(test_db, scheme, [
        {"key": "name", "label": "Name", "source": "citizen.full_name", "required": True},
    ])
    test_db.commit()
    application = ApplicationService(test_db).create("citizen-1", "pm-kisan", {})

    try:
        ApplicationService(test_db).get_owned("another-citizen", application.id)
    except ValueError as exc:
        assert str(exc) == "Application not found"
    else:
        raise AssertionError("cross-citizen application access was allowed")


def test_configured_scheme_form_maps_nested_sources_and_persists_version(test_db):
    _citizen(test_db)
    scheme = _scheme(test_db)
    test_db.add(CitizenProfile(citizen_id="citizen-1", annual_income=85000))
    form = SchemeApplicationForm(
        scheme_id=scheme.id,
        form_name="Income support application",
        version=3,
        form_type="generated_worksheet",
        verification_status="verified",
        source_url="https://example.test/application-form",
        fields=[
            {"key": "applicant_name", "label": "Applicant name", "field_type": "text", "required": True, "source": "citizen.full_name"},
            {"key": "annual_family_income", "label": "Annual income", "field_type": "number", "required": True, "source": "profile.annual_income"},
            {"key": "account_number", "label": "Bank account", "field_type": "text", "required": True, "source": "manual"},
        ],
    )
    test_db.add(form)
    test_db.commit()

    service = ApplicationService(test_db)
    application = service.create("citizen-1", scheme.id, {})

    assert application.form_id == form.id
    assert application.form_version == 3
    assert application.application_data == {
        "applicant_name": "Karthik Kumar",
        "annual_family_income": 85000.0,
        "account_number": None,
    }
    assert application.field_sources == {"applicant_name": "citizen.full_name", "annual_family_income": "profile.annual_income"}
    assert application.missing_required_fields == ["account_number"]
    service.update("citizen-1", application.id, {"account_number": "123456"})
    assert service.get_owned("citizen-1", application.id).application_data["account_number"] == "123456"
    service.update("citizen-1", application.id, {"applicant_name": "Updated Kumar"})
    saved = service.get_owned("citizen-1", application.id)
    assert saved.application_data["applicant_name"] == "Updated Kumar"
    assert saved.field_sources["applicant_name"] == "manual"
    service.update("citizen-1", application.id, {"account_number": "123456"})
    assert service.get_owned("citizen-1", application.id).field_sources["applicant_name"] == "manual"


def test_application_maps_available_extracted_document_values(test_db):
    _citizen(test_db)
    scheme = _scheme(test_db)
    test_db.add(CitizenProfile(citizen_id="citizen-1", annual_income=85000))
    document = UploadedDocument(
        citizen_id="citizen-1", document_type=CitizenDocumentType.INCOME_CERTIFICATE,
        original_file_name="income.pdf", file_path="/tmp/income.pdf", file_size=12,
        mime_type="application/pdf", upload_status=DocumentProcessStatus.PROCESSED,
    )
    test_db.add(document)
    test_db.flush()
    test_db.add(ExtractedInformation(document_id=document.id, field_name="annual_income", field_value="120000", confidence_score=0.95, is_verified=True))
    test_db.commit()
    test_db.add(SchemeApplicationForm(scheme_id=scheme.id, form_name="Income form", version=1, form_type="generated_worksheet", verification_status="verified", source_url="https://example.test/application-form", fields=[
        {"key": "annual_family_income", "label": "Annual income", "field_type": "number", "required": True, "source": "profile.annual_income"},
    ]))
    test_db.commit()

    application = ApplicationService(test_db).create("citizen-1", scheme.id, {})

    assert application.application_data["annual_family_income"] == 85000.0
    assert application.field_sources["annual_family_income"] == "profile.annual_income"
    assert len(application.field_conflicts["annual_family_income"]) == 2
    try:
        ApplicationService(test_db).generate("citizen-1", application.id)
    except ValueError as exc:
        assert "conflicting" in str(exc)
    else:
        raise AssertionError("Conflicting document information was accepted")

    service = ApplicationService(test_db)
    resolved = service.update(
        "citizen-1", application.id, {"annual_family_income": 85000}
    )
    assert resolved.field_conflicts == {}
    assert resolved.field_sources["annual_family_income"] == "manual"


def test_equivalent_date_and_gender_sources_do_not_create_conflicts(test_db):
    _citizen(test_db)
    scheme = _scheme(test_db)
    document = UploadedDocument(
        citizen_id="citizen-1",
        document_type=CitizenDocumentType.AADHAAR_CARD,
        original_file_name="aadhaar.pdf",
        file_path="/tmp/aadhaar.pdf",
        file_size=12,
        mime_type="application/pdf",
        upload_status=DocumentProcessStatus.PROCESSED,
    )
    test_db.add(document)
    test_db.flush()
    test_db.add_all([
        ExtractedInformation(
            document_id=document.id,
            field_name="date_of_birth",
            field_value="2003-05-10",
        ),
        ExtractedInformation(
            document_id=document.id,
            field_name="gender",
            field_value="male",
        ),
        SchemeApplicationForm(
            scheme_id=scheme.id,
            form_name="Identity details",
            version=1,
            form_type="generated_worksheet",
            verification_status="verified",
            source_url="https://example.test/application-form",
            fields=[
                {
                    "key": "date_of_birth",
                    "label": "Date of birth",
                    "field_type": "date",
                    "required": True,
                    "source": "citizen.date_of_birth",
                },
                {
                    "key": "gender",
                    "label": "Gender",
                    "field_type": "select",
                    "required": True,
                    "source": "citizen.gender",
                    "options": ["Male", "Female", "Transgender"],
                },
            ],
        ),
    ])
    test_db.commit()

    application = ApplicationService(test_db).create("citizen-1", scheme.id, {})

    assert application.application_data["date_of_birth"] == "2003-05-10"
    assert application.application_data["gender"] == "Male"
    assert application.field_conflicts == {}
    assert application.status.value == "ready"


def test_application_applies_form_validation_rules(test_db):
    _citizen(test_db)
    scheme = _scheme(test_db)
    test_db.add(SchemeApplicationForm(scheme_id=scheme.id, form_name="Validated form", version=1, form_type="generated_worksheet", verification_status="verified", source_url="https://example.test/application-form", fields=[
        {"key": "annual_income", "label": "Annual income", "field_type": "number", "required": True, "source": "manual", "validation": {"min": 0, "max": 500000}},
        {"key": "ifsc_code", "label": "IFSC code", "field_type": "text", "required": True, "source": "manual", "validation": {"pattern": "[A-Z]{4}0[A-Z0-9]{6}"}},
    ]))
    test_db.commit()

    service = ApplicationService(test_db)
    application = service.create("citizen-1", scheme.id, {"annual_income": -5, "ifsc_code": "invalid"})

    assert set(application.validation_errors) == {"annual_income", "ifsc_code"}
    assert application.missing_required_fields == ["annual_income", "ifsc_code"]
    try:
        service.generate("citizen-1", application.id)
    except ValueError as exc:
        assert "missing" in str(exc).lower()
    else:
        raise AssertionError("Invalid required values were allowed into PDF generation")


def test_application_rejects_unlisted_choice_values(test_db):
    _citizen(test_db)
    scheme = _scheme(test_db)
    _form(test_db, scheme, [
        {
            "key": "residency",
            "label": "Residency",
            "field_type": "dropdown",
            "required": True,
            "source": "manual",
            "options": [
                {"label": "Rural", "value": "rural"},
                {"label": "Urban", "value": "urban"},
            ],
        },
    ])
    test_db.commit()

    application = ApplicationService(test_db).create(
        "citizen-1", scheme.id, {"residency": "coastal"}
    )

    assert application.validation_errors == {
        "residency": "Choose one of the listed options."
    }
    assert application.missing_required_fields == ["residency"]


def test_application_pdf_spans_multiple_pages(test_db, tmp_path, monkeypatch):
    _citizen(test_db)
    scheme = _scheme(test_db)
    fields = [
        {"key": f"supporting_detail_{index}", "label": f"Supporting detail {index}", "field_type": "text", "required": False, "source": "manual"}
        for index in range(70)
    ]
    _form(test_db, scheme, fields)
    test_db.commit()
    monkeypatch.setattr("app.services.application_service.settings.UPLOAD_DIR", str(tmp_path))
    values = {field["key"]: f"Value {index}" for index, field in enumerate(fields)}
    values["supporting_detail_0"] = "Long wrapped value " * 300

    service = ApplicationService(test_db)
    application = service.create("citizen-1", scheme.id, values)
    generated = service.generate("citizen-1", application.id)
    document = fitz.open(generated.generated_file_path)

    assert len(document) >= 2
    text = "\n".join(page.get_text() for page in document)
    assert "Supporting detail 69" in text
    assert "Long wrapped value" in text
    assert "Page 2" in text


def test_invalid_optional_value_does_not_block_pdf_generation(test_db, tmp_path, monkeypatch):
    _citizen(test_db)
    scheme = _scheme(test_db)
    _form(test_db, scheme, [
        {"key": "name", "label": "Name", "source": "citizen.full_name", "required": True},
        {"key": "email", "label": "Email", "field_type": "email", "source": "manual", "required": False},
    ])
    test_db.commit()
    monkeypatch.setattr("app.services.application_service.settings.UPLOAD_DIR", str(tmp_path))

    service = ApplicationService(test_db)
    application = service.create("citizen-1", scheme.id, {"email": "not-an-email"})
    assert application.missing_required_fields == []
    assert application.validation_errors == {"email": "Enter a valid email address."}

    generated = service.generate("citizen-1", application.id)
    assert generated.status.value == "generated"
    text = "\n".join(page.get_text() for page in fitz.open(generated.generated_file_path))
    assert "not-an-email" not in text
