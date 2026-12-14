"""Authenticated Module 7 application fulfillment APIs."""
import logging
import json
from pathlib import Path
from secrets import compare_digest

from fastapi import APIRouter, Depends, Header, HTTPException
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session

from app.api.dependencies import get_current_user
from app.database.connection import get_db
from app.models.application import Application, ApplicationStatus
from app.schemas.application import ApplicationCreateRequest, ApplicationFormUpsertRequest, ApplicationRequirementsResponse, ApplicationResponse, ApplicationUpdateRequest
from app.schemas.citizen import SuccessResponse
from app.services.application_service import ApplicationService
from app.models.application_form import SchemeApplicationForm
from app.core.config import settings

router = APIRouter(prefix="/api/applications", tags=["Application Fulfillment"])
logger = logging.getLogger(__name__)


def _string_items(value: str | None, *, separator: str = "\n") -> list[str]:
    if not value:
        return []
    try:
        decoded = json.loads(value)
    except (TypeError, json.JSONDecodeError):
        decoded = None
    if isinstance(decoded, list):
        return [str(item).strip() for item in decoded if str(item).strip()]
    return [item.strip() for item in value.split(separator) if item.strip()]


def require_form_admin(key: str | None = Header(default=None, alias="X-Application-Form-Key")) -> None:
    configured = settings.APPLICATION_FORM_ADMIN_KEY
    if not configured:
        raise HTTPException(status_code=503, detail="Application form administration is not configured")
    if not key or not compare_digest(key, configured):
        raise HTTPException(status_code=403, detail="Application form administration is not authorized")


def _response(application: Application, scheme_name: str) -> ApplicationResponse:
    data = application.application_data or {}
    missing_required = application.missing_required_fields or []
    missing_optional = application.missing_optional_fields or []
    validation_errors = application.validation_errors or {}
    conflicts = application.field_conflicts or {}
    all_fields = set(data) | set(missing_required) | set(missing_optional)
    incomplete_fields = (
        set(missing_required)
        | set(missing_optional)
        | set(validation_errors)
        | set(conflicts)
    )
    completed_fields = {
        key for key, value in data.items() if value not in (None, "")
    } - incomplete_fields
    completion = round(100 * len(completed_fields) / max(1, len(all_fields)))
    return ApplicationResponse(
        id=application.id, citizen_id=application.citizen_id, scheme_id=application.scheme_id,
        scheme_name=scheme_name, form_id=application.form_id, form_version=application.form_version,
        status=application.status.value if hasattr(application.status, "value") else str(application.status),
        application_data=data, field_sources=application.field_sources or {},
        missing_required_fields=missing_required,
        field_conflicts=conflicts, validation_errors=validation_errors,
        missing_optional_fields=missing_optional,
        generated_file_name=application.generated_file_name,
        completion_percentage=completion,
        requires_review=bool(conflicts),
        generated_at=application.generated_at,
        validation_status=(
            "valid"
            if not missing_required and not validation_errors and not conflicts
            else "invalid"
        ),
        pdf_download_url=(
            f"/api/applications/{application.id}/download"
            if application.status == ApplicationStatus.GENERATED
            else None
        ),
        created_at=application.created_at, updated_at=application.updated_at,
    )


def _error(exc: ValueError) -> HTTPException:
    message = str(exc)
    lowered = message.lower()
    if (
        "requires applying through" in lowered
        or "complete the official" in lowered
        or "no application is needed" in lowered
    ):
        status = 409
    elif "not found" in lowered or "not configured" in lowered:
        status = 404
    else:
        status = 422
    return HTTPException(status_code=status, detail={"error": "APPLICATION_ERROR", "message": str(exc)})


@router.get("/requirements/{scheme_id}", response_model=SuccessResponse)
async def requirements(scheme_id: str, current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    try:
        scheme, form, fields = ApplicationService(db).requirements(scheme_id)
        available = ApplicationService._locally_available(form)
        form_type = form.form_type if form else "unavailable"
        verification_status = form.verification_status if form else "unverified"
        application_type = (
            form.application_type if form else "application"
        )
        if application_type == "automatic_entitlement":
            availability_message = (
                "No application is needed. Eligible beneficiaries receive "
                "this entitlement automatically."
            )
        elif available:
            availability_message = (
                "This is an application-assist worksheet, not an official "
                "government form. Review the details and apply through the "
                "channel shown."
            )
        elif form_type == "external_portal" and verification_status == "verified":
            availability_message = "Apply through the verified official portal."
        elif form_type == "official_form" and verification_status == "verified":
            availability_message = (
                "A verified official form is available from the source below. "
                "Download and submit it through the scheme's stated process."
            )
        else:
            availability_message = (
                "An application form is not currently available for this scheme. "
                "You can view the official application instructions or contact "
                "the relevant department."
            )
        return SuccessResponse(success=True, message="Application requirements retrieved", data=ApplicationRequirementsResponse(
            scheme_id=scheme.id, scheme_name=scheme.scheme_name,
            form_id=form.id if form else None,
            form_name=form.form_name if form else None,
            form_version=form.version if form else None,
            description=form.description if form else None,
            form_type=form_type,
            verification_status=verification_status,
            source_url=form.source_url if form and verification_status == "verified" else None,
            application_url=(
                form.application_url
                if form and verification_status == "verified"
                else None
            ),
            available=available,
            availability_message=availability_message,
            fields=(
                fields
                if available or application_type == "automatic_entitlement"
                else []
            ),
            required_documents=(
                form.required_documents
                if form and form.required_documents is not None
                else _string_items(scheme.required_documents, separator=",")
            ),
            instructions=_string_items(scheme.application_process),
            application_type=application_type,
            apply_channel=form.apply_channel if form else None,
            official_url=form.official_url if form else None,
            disclaimer=form.disclaimer if form else None,
        ).model_dump(mode="json"))
    except ValueError as exc:
        raise _error(exc) from exc


@router.put("/forms/{scheme_id}", response_model=SuccessResponse)
async def configure_form(scheme_id: str, payload: ApplicationFormUpsertRequest, current_user_id: str = Depends(get_current_user), _form_admin: None = Depends(require_form_admin), db: Session = Depends(get_db)):
    """Configure the supported citizen application form for a scheme."""
    service = ApplicationService(db)
    try:
        scheme = service.scheme(scheme_id)
    except ValueError as exc:
        raise _error(exc) from exc
    current = service._active_form(scheme.id)
    if current:
        current.is_active = False
    form = SchemeApplicationForm(
        scheme_id=scheme.id,
        form_name=payload.form_name,
        description=payload.description,
        version=(current.version + 1) if current else 1,
        fields=payload.fields,
        form_type=payload.form_type,
        verification_status=payload.verification_status,
        source_url=payload.source_url,
        application_url=payload.application_url,
        source_scheme_id=payload.source_scheme_id,
        application_type=payload.application_type,
        apply_channel=payload.apply_channel,
        official_url=payload.official_url,
        required_documents=payload.required_documents,
        disclaimer=payload.disclaimer,
        is_active=True,
    )
    db.add(form)
    db.commit()
    db.refresh(form)
    return SuccessResponse(success=True, message="Application form configured", data={
        "id": form.id, "scheme_id": form.scheme_id, "form_name": form.form_name,
        "version": form.version, "description": form.description, "fields": form.fields,
        "form_type": form.form_type,
        "verification_status": form.verification_status,
        "source_url": form.source_url,
        "application_url": form.application_url,
        "source_scheme_id": form.source_scheme_id,
        "application_type": form.application_type,
        "apply_channel": form.apply_channel,
        "official_url": form.official_url,
        "required_documents": form.required_documents,
        "disclaimer": form.disclaimer,
    })


@router.get("/schemes/{scheme_id}/form", response_model=SuccessResponse)
async def scheme_form(
    scheme_id: str,
    current_user_id: str = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    return await requirements(scheme_id, current_user_id, db)


@router.post("", response_model=SuccessResponse, status_code=201)
@router.post("/drafts", response_model=SuccessResponse, status_code=201)
async def create(payload: ApplicationCreateRequest, current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    try:
        application = ApplicationService(db).create(current_user_id, payload.scheme_id, payload.data)
        scheme = ApplicationService(db).scheme(application.scheme_id)
        return SuccessResponse(success=True, message="Application created", data=_response(application, scheme.scheme_name).model_dump(mode="json"))
    except ValueError as exc:
        raise _error(exc) from exc


@router.get("", response_model=SuccessResponse)
@router.get("/my-applications", response_model=SuccessResponse)
async def list_applications(current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    service = ApplicationService(db)
    applications = db.query(Application).filter(Application.citizen_id == current_user_id).order_by(Application.created_at.desc()).all()
    return SuccessResponse(success=True, message="Applications retrieved", data=[
        _response(application, service.scheme(application.scheme_id).scheme_name).model_dump(mode="json")
        for application in applications
    ])


@router.get("/draft/{scheme_id}", response_model=SuccessResponse)
async def get_draft(scheme_id: str, current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    """Return the citizen's latest non-generated draft for a scheme, if any."""
    service = ApplicationService(db)
    try:
        scheme = service.scheme(scheme_id)
    except ValueError as exc:
        raise _error(exc) from exc
    application = db.query(Application).filter(
        Application.citizen_id == current_user_id,
        Application.scheme_id == scheme.id,
        Application.status.notin_([ApplicationStatus.GENERATED, ApplicationStatus.GENERATING]),
    ).order_by(Application.updated_at.desc(), Application.created_at.desc()).first()
    data = _response(application, scheme.scheme_name).model_dump(mode="json") if application else None
    return SuccessResponse(success=True, message="Draft retrieved", data=data)


@router.get("/{application_id}", response_model=SuccessResponse)
async def get_application(application_id: str, current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    try:
        service = ApplicationService(db)
        application = service.get_owned(current_user_id, application_id)
        return SuccessResponse(success=True, message="Application retrieved", data=_response(application, service.scheme(application.scheme_id).scheme_name).model_dump(mode="json"))
    except ValueError as exc:
        raise _error(exc) from exc


@router.patch("/{application_id}", response_model=SuccessResponse)
@router.put("/{application_id}", response_model=SuccessResponse)
async def update(application_id: str, payload: ApplicationUpdateRequest, current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    try:
        service = ApplicationService(db)
        application = service.update(current_user_id, application_id, payload.data)
        return SuccessResponse(success=True, message="Application updated", data=_response(application, service.scheme(application.scheme_id).scheme_name).model_dump(mode="json"))
    except ValueError as exc:
        raise _error(exc) from exc


@router.post("/{application_id}/validate", response_model=SuccessResponse)
async def validate(application_id: str, current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    try:
        service = ApplicationService(db)
        application = service.validate(current_user_id, application_id)
        return SuccessResponse(success=True, message="Application validation completed", data=_response(application, service.scheme(application.scheme_id).scheme_name).model_dump(mode="json"))
    except ValueError as exc:
        raise _error(exc) from exc


@router.post("/{application_id}/generate", response_model=SuccessResponse)
@router.post("/{application_id}/generate-pdf", response_model=SuccessResponse)
async def generate(application_id: str, current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    try:
        service = ApplicationService(db)
        application = service.generate(current_user_id, application_id)
        return SuccessResponse(success=True, message="Application PDF generated", data=_response(application, service.scheme(application.scheme_id).scheme_name).model_dump(mode="json"))
    except ValueError as exc:
        raise _error(exc) from exc
    except Exception as exc:
        logger.exception("Application PDF generation failed for application %s", application_id)
        raise HTTPException(status_code=500, detail={"error": "PDF_GENERATION_FAILED", "message": "The application PDF could not be generated."}) from exc


@router.get("/{application_id}/pdf")
@router.get("/{application_id}/download")
async def pdf(application_id: str, current_user_id: str = Depends(get_current_user), db: Session = Depends(get_db)):
    try:
        application = ApplicationService(db).get_owned(current_user_id, application_id)
    except ValueError as exc:
        raise _error(exc) from exc
    expected_directory = (
        Path(settings.UPLOAD_DIR).resolve()
        / "applications"
        / application.citizen_id
    ).resolve()
    expected_path = (expected_directory / f"{application.id}.pdf").resolve()
    stored_path = Path(application.generated_file_path or "").resolve()
    if (
        application.status != ApplicationStatus.GENERATED
        or stored_path != expected_path
        or expected_directory not in stored_path.parents
        or not expected_path.is_file()
    ):
        raise HTTPException(status_code=404, detail={"error": "PDF_NOT_AVAILABLE", "message": "Generate the application PDF first."})
    return FileResponse(
        expected_path,
        media_type="application/pdf",
        filename=f"{application.id}.pdf",
    )
