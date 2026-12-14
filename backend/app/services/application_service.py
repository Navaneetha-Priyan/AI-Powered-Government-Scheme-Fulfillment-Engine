"""Profile-to-form mapping and demo application PDF generation."""
from __future__ import annotations

from datetime import date, datetime
import math
import re
from pathlib import Path
from typing import Any

from sqlalchemy.orm import Session

from app.core.config import settings
from app.models.application import Application, ApplicationStatus
from app.models.citizen import Citizen
from app.models.citizen_profile import CitizenProfile, LandRecord
from app.models.citizen_document import ExtractedInformation, UploadedDocument, DocumentProcessStatus
from app.models.government_scheme import GovernmentScheme
from app.models.application_form import SchemeApplicationForm


def fields_for_scheme(scheme: GovernmentScheme, form: SchemeApplicationForm | None = None) -> list[dict[str, Any]]:
    del scheme
    if form is None:
        return []
    return sorted(
        (dict(field) for field in form.fields),
        key=lambda field: (field.get("order", 0), field.get("key", "")),
    )


class ApplicationService:
    def __init__(self, db: Session):
        self.db = db

    def scheme(self, scheme_id: str) -> GovernmentScheme:
        scheme = self.db.query(GovernmentScheme).filter(
            (GovernmentScheme.id == scheme_id) | (GovernmentScheme.canonical_scheme_id == scheme_id)
        ).first()
        if scheme is None:
            scheme = self.db.query(GovernmentScheme).join(
                SchemeApplicationForm,
                SchemeApplicationForm.scheme_id == GovernmentScheme.id,
            ).filter(
                SchemeApplicationForm.source_scheme_id == scheme_id,
                SchemeApplicationForm.is_active.is_(True),
                GovernmentScheme.is_deleted.is_(False),
            ).order_by(SchemeApplicationForm.version.desc()).first()
        if not scheme:
            raise ValueError("Scheme not found")
        return scheme

    def requirements(
        self, scheme_id: str
    ) -> tuple[
        GovernmentScheme, SchemeApplicationForm | None, list[dict[str, Any]]
    ]:
        scheme = self.scheme(scheme_id)
        form = self._active_form(scheme.id)
        if form is None:
            return scheme, None, []
        return scheme, form, fields_for_scheme(scheme, form)

    @staticmethod
    def _locally_available(form: SchemeApplicationForm | None) -> bool:
        return bool(
            form
            and form.form_type == "generated_worksheet"
            and form.application_type != "automatic_entitlement"
            and bool(form.fields)
        )

    @staticmethod
    def _ensure_local_form(form: SchemeApplicationForm | None) -> None:
        if form and form.verification_status == "verified":
            if form.form_type == "external_portal":
                raise ValueError(
                    "This scheme requires applying through its official portal"
                )
            if form.form_type == "official_form":
                raise ValueError(
                    "Complete the official application form from its source document"
                )
        if form and form.application_type == "automatic_entitlement":
            raise ValueError("No application is needed for this entitlement")
        if not ApplicationService._locally_available(form):
            raise ValueError("Application form not configured for this scheme")

    def _active_form(self, scheme_id: str) -> SchemeApplicationForm | None:
        return self.db.query(SchemeApplicationForm).filter(
            SchemeApplicationForm.scheme_id == scheme_id,
            SchemeApplicationForm.is_active.is_(True),
        ).order_by(SchemeApplicationForm.version.desc()).first()

    @staticmethod
    def _source_value(
        source: str,
        citizen: Citizen,
        profile: CitizenProfile | None,
        lands: list[LandRecord],
    ) -> list[tuple[Any, str]]:
        if source in {"manual", "user"} or "." not in source:
            return []
        namespace, field_name = source.split(".", 1)
        if namespace == "citizen":
            if field_name == "address":
                value = ", ".join(
                    part for part in (citizen.address_line1, citizen.address_line2) if part
                )
            else:
                value = getattr(citizen, field_name, None)
            return [(value, source)] if value not in (None, "") else []
        if namespace == "profile" and profile is not None:
            value = getattr(profile, field_name, None)
            return [(value, source)] if value not in (None, "") else []
        if namespace == "land":
            return [
                (value, source)
                for land in lands
                if (value := getattr(land, field_name, None)) not in (None, "")
            ]
        return []

    @staticmethod
    def _normalize_document_field(name: str) -> str:
        return "_".join(name.lower().strip().split())

    @staticmethod
    def _profile_key_values(
        key: str,
        citizen: Citizen,
        profile: CitizenProfile | None,
        lands: list[LandRecord],
    ) -> list[tuple[Any, str]]:
        aliases: dict[str, tuple[str, str]] = {
            "father_or_spouse_name": ("profile", "father_name"),
            "dob": ("citizen", "date_of_birth"),
            "mobile": ("citizen", "phone"),
            "ration_card_number": ("citizen", "smart_ration_card"),
            "block": ("citizen", "taluk"),
            "social_category": ("profile", "caste"),
            "land_area_acres": ("land", "land_area"),
        }
        namespace, field_name = aliases.get(key, ("", key))
        if (
            namespace == "citizen"
            or field_name == "address"
            or hasattr(citizen, field_name)
        ):
            value = (
                ", ".join(
                    part
                    for part in (citizen.address_line1, citizen.address_line2)
                    if part
                )
                if field_name == "address"
                else getattr(citizen, field_name, None)
            )
            if value not in (None, ""):
                return [(value, f"citizen.{field_name}")]
        if profile is not None and (
            namespace == "profile" or hasattr(profile, field_name)
        ):
            value = getattr(profile, field_name, None)
            if value not in (None, ""):
                return [(value, f"profile.{field_name}")]
        if namespace == "land" or any(
            hasattr(land, field_name) for land in lands
        ):
            return [
                (value, f"land.{field_name}")
                for land in lands
                if (value := getattr(land, field_name, None)) not in (None, "")
            ]
        return []

    @staticmethod
    def _convert_value(value: Any, field: dict[str, Any]) -> Any:
        kind = field.get("field_type", field.get("type", "text"))
        if kind in {"number", "integer"}:
            if isinstance(value, bool):
                raise ValueError("Enter a valid number.")
            value = int(value) if kind == "integer" else float(value)
            if isinstance(value, float) and not math.isfinite(value):
                raise ValueError("Enter a finite number.")
        elif kind == "date":
            if isinstance(value, datetime):
                value = value.date()
            value = value.isoformat() if isinstance(value, date) else date.fromisoformat(str(value)).isoformat()
        elif kind in {"boolean", "checkbox"}:
            if isinstance(value, bool):
                pass
            elif isinstance(value, str) and value.lower() in {"true", "yes", "1"}:
                value = True
            elif isinstance(value, str) and value.lower() in {"false", "no", "0"}:
                value = False
            else:
                raise ValueError("Choose yes or no.")
        elif kind == "email":
            value = str(value).strip()
            if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", value):
                raise ValueError("Enter a valid email address.")
        elif kind == "phone":
            value = str(value).strip()
            digits = re.sub(r"\D", "", value)
            if (
                len(digits) < 7
                or len(digits) > 15
                or not re.fullmatch(r"[+0-9(). -]+", value)
            ):
                raise ValueError("Enter a valid phone number.")
        elif kind in {"dropdown", "radio", "select"}:
            if hasattr(value, "value"):
                value = value.value
            value = str(value)
            choices = field.get("options", [])
            matched = None
            for choice in choices:
                if isinstance(choice, str):
                    label, option_value = choice, choice
                else:
                    label = choice.get("label", "")
                    option_value = choice.get("value", "")
                if value.casefold() in {
                    str(label).casefold(),
                    str(option_value).casefold(),
                }:
                    matched = str(option_value)
                    break
            if matched is None:
                raise ValueError("Choose one of the listed options.")
            value = matched
        else:
            value = str(value)

        rules = field.get("validation") or {}
        if "min" in rules and value < rules["min"]:
            raise ValueError("Value is below the allowed minimum.")
        if "max" in rules and value > rules["max"]:
            raise ValueError("Value is above the allowed maximum.")
        if "min_length" in rules and len(str(value)) < int(rules["min_length"]):
            raise ValueError("This value is too short.")
        if "max_length" in rules and len(str(value)) > int(rules["max_length"]):
            raise ValueError("This value is too long.")
        if "pattern" in rules and not re.fullmatch(str(rules["pattern"]), str(value)):
            raise ValueError("Enter a value in the required format.")
        return value

    @classmethod
    def _candidate_identity(cls, value: Any, field: dict[str, Any]) -> str:
        try:
            normalized = cls._convert_value(value, field)
        except (TypeError, ValueError, OverflowError):
            normalized = value
        return str(normalized).strip().casefold()

    @staticmethod
    def _validate_edit_values(fields: list[dict[str, Any]], supplied: dict[str, Any]) -> None:
        fields_by_key = {field["key"]: field for field in fields}
        unknown = set(supplied) - set(fields_by_key)
        if unknown:
            raise ValueError(f"Unknown application field: {sorted(unknown)[0]}")
        locked = [
            key for key in supplied
            if fields_by_key[key].get("editable", True) is not True
        ]
        if locked:
            raise ValueError(f"Application field is read-only: {sorted(locked)[0]}")

    def _validate_document_values(
        self, citizen_id: str, fields: list[dict[str, Any]], supplied: dict[str, Any]
    ) -> None:
        fields_by_key = {field["key"]: field for field in fields}
        for key, value in supplied.items():
            field = fields_by_key[key]
            if field.get("field_type") != "document_upload" or value in (None, ""):
                continue
            document = self.db.query(UploadedDocument).filter(
                UploadedDocument.id == str(value),
                UploadedDocument.citizen_id == citizen_id,
            ).first()
            if document is None:
                raise ValueError(f"Selected document for '{key}' was not found")
            document_type = (
                document.document_type.value
                if hasattr(document.document_type, "value")
                else str(document.document_type)
            )
            if document_type != field["document_type"]:
                raise ValueError(f"Selected document for '{key}' has the wrong type")
            if document.upload_status == DocumentProcessStatus.FAILED:
                raise ValueError(f"Selected document for '{key}' could not be processed")

    def _mapped(
        self,
        citizen_id: str,
        scheme: GovernmentScheme,
        supplied: dict[str, Any],
        fields: list[dict[str, Any]],
    ) -> tuple[
        dict[str, Any], list[str], list[str], dict[str, str],
        dict[str, list[dict[str, str]]], dict[str, str],
    ]:
        del scheme
        citizen = self.db.query(Citizen).filter(
            Citizen.id == citizen_id, Citizen.is_deleted == False
        ).first()  # noqa: E712
        if not citizen:
            raise ValueError("Citizen not found")
        profile = self.db.query(CitizenProfile).filter(
            CitizenProfile.citizen_id == citizen_id
        ).first()
        lands = self.db.query(LandRecord).filter(
            LandRecord.citizen_id == citizen_id
        ).order_by(LandRecord.updated_at.desc(), LandRecord.created_at.desc()).all()
        extracted_all: dict[str, list[tuple[str, str]]] = {}
        rows = self.db.query(ExtractedInformation, UploadedDocument).join(
            UploadedDocument, ExtractedInformation.document_id == UploadedDocument.id
        ).filter(
            UploadedDocument.citizen_id == citizen_id,
            UploadedDocument.upload_status.in_([
                DocumentProcessStatus.PROCESSED,
                DocumentProcessStatus.NEEDS_REVIEW,
                DocumentProcessStatus.VERIFIED,
            ]),
        ).order_by(
            ExtractedInformation.is_verified.desc(),
            ExtractedInformation.confidence_score.desc(),
            ExtractedInformation.created_at.desc(),
        ).all()
        for info, document in rows:
            name = self._normalize_document_field(info.field_name)
            dtype = (
                document.document_type.value
                if hasattr(document.document_type, "value")
                else str(document.document_type)
            )
            extracted_all.setdefault(name, []).append(
                (info.field_value, f"document.{dtype}")
            )

        data: dict[str, Any] = {}
        sources: dict[str, str] = {}
        conflicts: dict[str, list[dict[str, str]]] = {}
        validation_errors: dict[str, str] = {}
        missing_required: list[str] = []
        missing_optional: list[str] = []
        for field in fields:
            key = field["key"]
            source = field.get("source", "manual")
            is_manual = key in supplied
            candidates = [] if is_manual else self._source_value(
                source, citizen, profile, lands
            )
            if not is_manual and not candidates and field.get("profile_key"):
                candidates = self._profile_key_values(
                    str(field["profile_key"]), citizen, profile, lands
                )
            document_fields = {
                self._normalize_document_field(key),
                *(
                    self._normalize_document_field(alias)
                    for alias in field.get("aliases", [])
                ),
                self._normalize_document_field(source.split(".", 1)[1])
                if "." in source else "",
            }
            document_fields.discard("")
            if not is_manual:
                candidates.extend(
                    (value, value_source)
                    for document_field in document_fields
                    for value, value_source in extracted_all.get(document_field, [])
                )

            if is_manual:
                value = supplied[key]
                origin = "manual"
            elif candidates:
                value, origin = candidates[0]
                unique_candidates: dict[str, tuple[Any, str]] = {}
                for candidate, candidate_source in candidates:
                    identity = self._candidate_identity(candidate, field)
                    unique_candidates.setdefault(
                        identity, (candidate, candidate_source)
                    )
                if len(unique_candidates) > 1:
                    conflicts[key] = [
                        {"value": str(candidate), "source": candidate_source}
                        for candidate, candidate_source in unique_candidates.values()
                    ]
            else:
                value = field.get("default_value")
                origin = "default" if "default_value" in field else None

            if value in (None, ""):
                data[key] = value if is_manual else None
                if is_manual:
                    sources[key] = "manual"
                if field.get("required", False):
                    missing_required.append(key)
                else:
                    missing_optional.append(key)
                continue

            raw_value = value
            try:
                value = self._convert_value(value, field)
            except (TypeError, ValueError, OverflowError) as exc:
                value = raw_value
                validation_errors[key] = str(exc) or "Enter a valid value."
                if field.get("required", False):
                    missing_required.append(key)
                else:
                    missing_optional.append(key)

            data[key] = value
            if origin:
                sources[key] = origin
        return (
            data, missing_required, missing_optional, sources, conflicts,
            validation_errors,
        )

    def create(self, citizen_id: str, scheme_id: str, supplied: dict[str, Any]) -> Application:
        scheme = self.scheme(scheme_id)
        form = self._active_form(scheme.id)
        self._ensure_local_form(form)
        fields = fields_for_scheme(scheme, form)
        self._validate_edit_values(fields, supplied)
        self._validate_document_values(citizen_id, fields, supplied)
        data, missing, optional, sources, conflicts, errors = self._mapped(
            citizen_id, scheme, supplied, fields
        )
        application = Application(
            citizen_id=citizen_id,
            scheme_id=scheme.id,
            application_data=data,
            form_id=form.id,
            form_version=form.version,
            field_sources=sources,
            field_conflicts=conflicts,
            validation_errors=errors,
            missing_required_fields=missing,
            missing_optional_fields=optional,
            status=(
                ApplicationStatus.MISSING_INFORMATION
                if missing or conflicts
                else ApplicationStatus.READY
            ),
        )
        self.db.add(application)
        self.db.commit()
        self.db.refresh(application)
        return application

    def get_owned(self, citizen_id: str, application_id: str) -> Application:
        application = self.db.query(Application).filter(Application.id == application_id, Application.citizen_id == citizen_id).first()
        if not application:
            raise ValueError("Application not found")
        return application

    def update(self, citizen_id: str, application_id: str, supplied: dict[str, Any]) -> Application:
        application = self.get_owned(citizen_id, application_id)
        scheme = self.scheme(application.scheme_id)
        form = self.db.query(SchemeApplicationForm).filter_by(id=application.form_id).first() if application.form_id else self._active_form(scheme.id)
        self._ensure_local_form(form)
        fields = fields_for_scheme(scheme, form)
        self._validate_edit_values(fields, supplied)
        manual_values = {
            key: value
            for key, value in (application.application_data or {}).items()
            if (application.field_sources or {}).get(key) == "manual"
        }
        manual_values.update(supplied)
        self._validate_document_values(citizen_id, fields, manual_values)
        data, missing, optional, sources, conflicts, errors = self._mapped(
            citizen_id, scheme, manual_values, fields
        )
        application.application_data = data
        application.field_sources = sources
        application.field_conflicts = conflicts
        application.validation_errors = errors
        if application.form_id is None and form:
            application.form_id, application.form_version = form.id, form.version
        application.missing_required_fields = missing
        application.missing_optional_fields = optional
        application.status = (
            ApplicationStatus.MISSING_INFORMATION
            if missing or conflicts
            else ApplicationStatus.READY
        )
        application.generated_file_name = None
        application.generated_file_path = None
        application.generated_at = None
        application.generation_error = None
        self.db.commit()
        self.db.refresh(application)
        return application

    def validate(self, citizen_id: str, application_id: str) -> Application:
        application = self.get_owned(citizen_id, application_id)
        if application.status == ApplicationStatus.GENERATED:
            return application
        return self.update(citizen_id, application_id, {})

    def generate(self, citizen_id: str, application_id: str) -> Application:
        application = self.get_owned(citizen_id, application_id)
        scheme = self.scheme(application.scheme_id)
        form = (
            self.db.query(SchemeApplicationForm).filter_by(id=application.form_id).first()
            if application.form_id
            else self._active_form(scheme.id)
        )
        self._ensure_local_form(form)
        fields = fields_for_scheme(scheme, form)
        required_fields = {
            field["key"]
            for field in fields
            if field.get("required", False)
        }
        blocking_errors = required_fields.intersection(
            (application.validation_errors or {}).keys()
        )
        if application.missing_required_fields or blocking_errors:
            raise ValueError("Required application information is missing")
        if application.field_conflicts:
            raise ValueError("Review conflicting information before generating the PDF")
        application.status = ApplicationStatus.GENERATING
        self.db.commit()
        try:
            target_dir = Path(settings.UPLOAD_DIR) / "applications" / citizen_id
            target_dir.mkdir(parents=True, exist_ok=True)
            target = target_dir / f"{application.id}.pdf"
            self._write_pdf(target, scheme, form, application, fields)
            application.status = ApplicationStatus.GENERATED
            application.generated_file_name = target.name
            application.generated_file_path = str(target)
            application.generated_at = datetime.utcnow()
            application.generation_error = None
        except Exception as exc:
            application.status = ApplicationStatus.FAILED
            application.generation_error = str(exc)[:1000]
            application.generated_at = None
            self.db.commit()
            raise
        self.db.commit()
        self.db.refresh(application)
        return application

    @staticmethod
    def _pdf_font() -> str:
        from reportlab.pdfbase import pdfmetrics
        from reportlab.pdfbase.ttfonts import TTFont

        configured = settings.APPLICATION_PDF_FONT_PATH
        candidates = [
            Path(configured) if configured else None,
            Path(r"C:\Windows\Fonts\Nirmala.ttf"),
            Path(r"C:\Windows\Fonts\Latha.ttf"),
            Path("/usr/share/fonts/truetype/noto/NotoSansTamil-Regular.ttf"),
            Path("/usr/share/fonts/truetype/lohit-tamil/Lohit-Tamil.ttf"),
        ]
        if configured and not Path(configured).is_file():
            raise RuntimeError("Configured application PDF font file was not found")
        for font_path in candidates:
            if font_path is None or not font_path.is_file():
                continue
            font_name = "ApplicationUnicode"
            if font_name not in pdfmetrics.getRegisteredFontNames():
                pdfmetrics.registerFont(TTFont(font_name, str(font_path)))
            return font_name
        return "Helvetica"

    @staticmethod
    def _write_pdf(
        target: Path,
        scheme: GovernmentScheme,
        form: SchemeApplicationForm,
        application: Application,
        fields: list[dict[str, Any]],
    ) -> None:
        from html import escape

        from reportlab.lib import colors
        from reportlab.lib.enums import TA_LEFT
        from reportlab.lib.pagesizes import A4
        from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
        from reportlab.lib.units import mm
        from reportlab.pdfbase.pdfmetrics import getRegisteredFontNames
        from reportlab.platypus import LongTable, Paragraph, SimpleDocTemplate, Spacer, TableStyle

        font_name = ApplicationService._pdf_font()
        values = application.application_data or {}
        errors = application.validation_errors or {}
        strings = [scheme.scheme_name, form.form_name]
        strings.extend(str(values.get(field["key"], "")) for field in fields)
        has_tamil = any(
            0x0B80 <= ord(character) <= 0x0BFF
            for text in strings
            for character in text
        )
        if has_tamil and font_name == "Helvetica":
            raise RuntimeError(
                "Tamil text requires a Tamil-capable font. Configure APPLICATION_PDF_FONT_PATH."
            )

        if font_name not in getRegisteredFontNames():
            font_name = "Helvetica"
        styles = getSampleStyleSheet()
        title_style = ParagraphStyle(
            "ApplicationTitle",
            parent=styles["Title"],
            fontName=font_name,
            fontSize=16,
            leading=20,
            alignment=TA_LEFT,
            textColor=colors.HexColor("#183B56"),
            spaceAfter=8,
        )
        body_style = ParagraphStyle(
            "ApplicationBody",
            parent=styles["BodyText"],
            fontName=font_name,
            fontSize=9,
            leading=13,
            splitLongWords=True,
        )
        header_style = ParagraphStyle(
            "ApplicationTableHeader",
            parent=body_style,
            fontName=font_name,
            textColor=colors.white,
            leading=12,
        )
        note_style = ParagraphStyle(
            "ApplicationNotice",
            parent=body_style,
            fontSize=8,
            textColor=colors.HexColor("#555555"),
            spaceAfter=10,
        )

        def paragraph(value: Any, style: ParagraphStyle = body_style) -> Paragraph:
            text = "".join(
                character
                for character in str(value)
                if character in "\t\n\r" or ord(character) >= 32
            )
            return Paragraph(escape(text).replace("\n", "<br/>"), style)

        def display_value(field: dict[str, Any]) -> str:
            key = field["key"]
            value = "" if key in errors else values.get(key, "")
            identity_label = (
                f"{key} {field.get('label', '')} {field.get('source', '')}"
            ).lower()
            if value and any(
                term in identity_label
                for term in ("aadhaar", "aadhar", "uid number")
            ):
                digits = "".join(
                    character for character in str(value) if character.isdigit()
                )
                return f"XXXX XXXX {digits[-4:]}" if len(digits) >= 4 else "Provided"
            if value and field.get("field_type") == "document_upload":
                return "Supporting document selected"
            return str(value) if value not in (None, "") else "Not provided"

        def value_chunks(value: str, max_length: int = 1000) -> list[str]:
            chunks = []
            start = 0
            while start < len(value):
                end = min(start + max_length, len(value))
                if end < len(value):
                    boundary = value.rfind(" ", start, end)
                    if boundary > start + max_length // 2:
                        end = boundary
                chunks.append(value[start:end])
                start = end
            return chunks or [""]

        generated_on = datetime.utcnow().strftime("%Y-%m-%d %H:%M UTC")
        story = [
            Paragraph("APPLICATION PREPARATION DOCUMENT", title_style),
            paragraph(
                "Prepared for citizen review and submission through the official "
                "scheme channel. This is not an official government form and "
                "does not submit an application.",
                note_style,
            ),
            Paragraph(escape(scheme.scheme_name), styles["Heading2"]),
            paragraph(f"Form: {form.form_name}"),
            paragraph(
                "Form classification: "
                + (
                    "Official government form"
                    if form.form_type == "official_form"
                    else "Generated preparation worksheet (not an official form)"
                )
            ),
            paragraph(f"Reference: {application.id}"),
            paragraph(f"Form version: {application.form_version or form.version}"),
            *(
                [paragraph(f"Official source: {form.source_url}")]
                if form.source_url
                else []
            ),
            paragraph(f"Generated: {generated_on}"),
            Spacer(1, 8),
        ]
        table_data = [[
            Paragraph("Application field", header_style),
            Paragraph("Provided information", header_style),
        ]]
        for field in fields:
            chunks = value_chunks(display_value(field))
            for index, chunk in enumerate(chunks):
                table_data.append([
                    paragraph(field.get("label", field["key"])) if index == 0 else "",
                    paragraph(chunk),
                ])
        table = LongTable(
            table_data,
            colWidths=[62 * mm, 110 * mm],
            repeatRows=1,
            hAlign="LEFT",
        )
        table.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#183B56")),
            ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
            ("GRID", (0, 0), (-1, -1), 0.35, colors.HexColor("#C7D2D9")),
            ("VALIGN", (0, 0), (-1, -1), "TOP"),
            ("LEFTPADDING", (0, 0), (-1, -1), 8),
            ("RIGHTPADDING", (0, 0), (-1, -1), 8),
            ("TOPPADDING", (0, 0), (-1, -1), 7),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 7),
            ("ROWBACKGROUNDS", (0, 1), (-1, -1), [
                colors.white,
                colors.HexColor("#F3F7F9"),
            ]),
        ]))
        story.extend([
            Paragraph("Application details", styles["Heading3"]),
            table,
            Spacer(1, 18),
            paragraph("Applicant signature: ______________________________"),
            paragraph("Date: ____________________"),
        ])

        def draw_footer(canvas, document) -> None:
            canvas.saveState()
            canvas.setFont(font_name, 8)
            canvas.setFillColor(colors.HexColor("#555555"))
            canvas.drawString(18 * mm, 10 * mm, "Preparation document - not submitted")
            canvas.drawRightString(
                A4[0] - 18 * mm, 10 * mm, f"Page {document.page}"
            )
            canvas.restoreState()

        document = SimpleDocTemplate(
            str(target),
            pagesize=A4,
            rightMargin=18 * mm,
            leftMargin=18 * mm,
            topMargin=18 * mm,
            bottomMargin=18 * mm,
            title=f"Application preparation - {scheme.scheme_name}",
            author="Government Scheme Fulfillment Engine",
        )
        document.build(story, onFirstPage=draw_footer, onLaterPages=draw_footer)
        if not target.is_file() or target.stat().st_size == 0:
            raise RuntimeError("PDF generation returned an empty document")
