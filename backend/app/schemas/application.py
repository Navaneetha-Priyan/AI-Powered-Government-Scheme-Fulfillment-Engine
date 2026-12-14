"""Application fulfillment API contracts."""
from datetime import datetime
import math
import re
from typing import Any
from urllib.parse import urlparse

from pydantic import BaseModel, Field, field_validator, model_validator


def _validate_user_data(value: dict[str, Any]) -> dict[str, Any]:
    if len(value) > 100:
        raise ValueError("Too many application fields")
    for key, item in value.items():
        if not key or len(key) > 100:
            raise ValueError("Invalid application field name")
        if isinstance(item, str) and len(item) > 500:
            raise ValueError(f"Application field '{key}' is too long")
        if isinstance(item, float) and not math.isfinite(item):
            raise ValueError(f"Application field '{key}' must be a finite number")
        if not isinstance(item, (str, int, float, bool)) and item is not None:
            raise ValueError(f"Application field '{key}' has an unsupported value")
    return value


_SOURCE_FIELDS = {
    "citizen": {
        "full_name", "gender", "date_of_birth", "phone", "email",
        "aadhaar_number", "smart_ration_card", "address", "address_line1",
        "address_line2", "village", "taluk", "district", "state", "pincode",
    },
    "profile": {
        "father_name", "mother_name", "occupation", "marital_status",
        "blood_group", "nationality", "annual_income", "income_category",
        "caste", "community", "sub_caste", "religion", "is_disabled",
        "disability_type", "disability_percentage", "is_farmer", "farmer_id",
        "education_level", "education_institution", "family_member_count",
    },
    "land": {
        "survey_number", "land_area", "land_area_unit", "land_type", "village",
        "taluk", "district", "state", "ownership_type", "patta_number",
    },
}


class ApplicationCreateRequest(BaseModel):
    scheme_id: str = Field(min_length=1, max_length=100)
    data: dict[str, Any] = Field(default_factory=dict)

    _validate_data = field_validator("data")(_validate_user_data)


class ApplicationUpdateRequest(BaseModel):
    data: dict[str, Any] = Field(default_factory=dict)

    _validate_data = field_validator("data")(_validate_user_data)


class ApplicationResponse(BaseModel):
    id: str
    citizen_id: str
    scheme_id: str
    form_id: str | None = None
    form_version: int | None = None
    scheme_name: str
    status: str
    application_data: dict[str, Any]
    field_sources: dict[str, str] = Field(default_factory=dict)
    field_conflicts: dict[str, list[dict[str, str]]] = Field(default_factory=dict)
    validation_errors: dict[str, str] = Field(default_factory=dict)
    completion_percentage: int = 0
    requires_review: bool = False
    missing_required_fields: list[str]
    missing_optional_fields: list[str]
    generated_file_name: str | None = None
    generated_at: datetime | None = None
    validation_status: str = "incomplete"
    pdf_download_url: str | None = None
    created_at: datetime
    updated_at: datetime | None = None


class ApplicationRequirementsResponse(BaseModel):
    scheme_id: str
    scheme_name: str
    form_id: str | None = None
    form_name: str | None = None
    form_version: int | None = None
    description: str | None = None
    form_type: str = "unavailable"
    verification_status: str = "unverified"
    source_url: str | None = None
    application_url: str | None = None
    application_type: str = "application"
    apply_channel: str | None = None
    official_url: str | None = None
    disclaimer: str | None = None
    available: bool = False
    availability_message: str
    fields: list[dict[str, Any]]
    required_documents: list[str]
    instructions: list[str]


class ApplicationFormUpsertRequest(BaseModel):
    form_name: str = Field(min_length=1, max_length=255)
    description: str | None = Field(default=None, max_length=2000)
    form_type: str = Field(default="generated_worksheet")
    verification_status: str = Field(default="unverified")
    source_url: str | None = Field(default=None, max_length=500)
    application_url: str | None = Field(default=None, max_length=500)
    source_scheme_id: str | None = Field(default=None, max_length=64)
    application_type: str = "application"
    apply_channel: str | None = Field(default=None, max_length=1000)
    official_url: str | None = Field(default=None, max_length=500)
    required_documents: list[str] = Field(default_factory=list, max_length=100)
    disclaimer: str | None = Field(default=None, max_length=2000)
    fields: list[dict[str, Any]] = Field(default_factory=list, max_length=100)

    @field_validator("application_type")
    @classmethod
    def validate_application_type(cls, value: str) -> str:
        if value not in {"application", "automatic_entitlement"}:
            raise ValueError("Unsupported application type")
        return value

    @field_validator("required_documents")
    @classmethod
    def validate_required_documents(cls, values: list[str]) -> list[str]:
        if any(not isinstance(value, str) or not value.strip() for value in values):
            raise ValueError("Required document labels must be non-empty strings")
        return [value.strip() for value in values]

    @field_validator("fields")
    @classmethod
    def validate_fields(cls, fields: list[dict[str, Any]]) -> list[dict[str, Any]]:
        seen: set[str] = set()
        allowed_types = {
            "text", "number", "integer", "date", "boolean", "email", "phone",
            "textarea", "address", "dropdown", "radio", "checkbox",
            "document_upload", "select",
        }
        for field in fields:
            if not isinstance(field, dict):
                raise ValueError("Every form field must be an object")
            key = field.get("key") or field.get("field_key")
            label = field.get("label")
            source = field.get("source", "manual")
            kind = field.get("field_type", field.get("type", "text"))
            if (
                not isinstance(key, str)
                or not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]{0,99}", key)
                or key in seen
            ):
                raise ValueError("Every form field needs a unique key of at most 100 characters")
            if not isinstance(label, str) or not label.strip() or len(label) > 200:
                raise ValueError(f"Field '{key}' needs a label")
            if not isinstance(source, str) or len(source) > 150:
                raise ValueError(f"Field '{key}' has an invalid source")
            if source not in {"manual", "user"}:
                try:
                    prefix, source_field = source.split(".", 1)
                except ValueError as exc:
                    raise ValueError(f"Field '{key}' has an unsupported source") from exc
                if prefix in _SOURCE_FIELDS:
                    if source_field not in _SOURCE_FIELDS[prefix]:
                        raise ValueError(f"Field '{key}' has an unsupported source")
                elif prefix != "document" or not re.fullmatch(
                    r"[A-Za-z][A-Za-z0-9_]{0,99}", source_field
                ):
                    raise ValueError(f"Field '{key}' has an unsupported source")
            if kind not in allowed_types:
                raise ValueError(f"Field '{key}' has an unsupported type")
            required = field.get("required", False)
            editable = field.get("editable", True)
            if not isinstance(required, bool) or not isinstance(editable, bool):
                raise ValueError(f"Field '{key}' has invalid required/editable flags")
            seen.add(key)
            field["key"] = key
            field["label"] = label.strip()
            field["field_type"] = kind
            field["source"] = source
            field["required"] = required
            field["editable"] = editable
            field["help_text"] = str(field.get("help_text", ""))[:500]
            order = field.get("order", len(seen) - 1)
            if isinstance(order, bool) or not isinstance(order, int) or order < 0:
                raise ValueError(f"Field '{key}' has an invalid order")
            field["order"] = order
            aliases = field.get("aliases", [])
            if (
                not isinstance(aliases, list)
                or len(aliases) > 20
                or any(
                    not isinstance(alias, str)
                    or not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]{0,99}", alias)
                    for alias in aliases
                )
            ):
                raise ValueError(f"Field '{key}' has invalid aliases")
            field["aliases"] = aliases
            options = field.get("options", [])
            if not isinstance(options, list) or len(options) > 100:
                raise ValueError(f"Field '{key}' has invalid options")
            normalized_options = []
            for option in options:
                if isinstance(option, str):
                    label_value = option.strip()
                    option_value = option
                elif isinstance(option, dict):
                    label_value = option.get("label")
                    option_value = option.get("value")
                else:
                    raise ValueError(f"Field '{key}' has an invalid option")
                if (
                    not isinstance(label_value, str)
                    or not label_value.strip()
                    or not isinstance(option_value, str)
                    or not option_value
                    or len(label_value) > 200
                    or len(option_value) > 200
                ):
                    raise ValueError(f"Field '{key}' has an invalid option")
                normalized_options.append(
                    {"label": label_value.strip(), "value": option_value}
                )
            if kind in {"radio", "dropdown", "select"}:
                if not normalized_options:
                    raise ValueError(f"Field '{key}' needs at least one option")
                if len({option["value"] for option in normalized_options}) != len(
                    normalized_options
                ):
                    raise ValueError(f"Field '{key}' has duplicate option values")
            field["options"] = normalized_options
            if "default_value" in field and not isinstance(
                field["default_value"], (str, int, float, bool)
            ):
                raise ValueError(f"Field '{key}' has an invalid default value")
            if field.get("validation") is not None and not isinstance(field["validation"], dict):
                raise ValueError(f"Field '{key}' validation must be an object")
            rules = field.get("validation") or {}
            allowed_rules = {"min", "max", "min_length", "max_length", "pattern"}
            if set(rules) - allowed_rules:
                raise ValueError(f"Field '{key}' has an unsupported validation rule")
            if "pattern" in rules:
                pattern = rules["pattern"]
                if not isinstance(pattern, str) or len(pattern) > 128:
                    raise ValueError(f"Field '{key}' has an invalid validation pattern")
                try:
                    re.compile(pattern)
                except re.error as exc:
                    raise ValueError(f"Field '{key}' has an invalid validation pattern") from exc
            if kind == "document_upload":
                document_type = field.get("document_type")
                if document_type not in {
                    "aadhaar_card",
                    "smart_ration_card",
                    "income_certificate",
                    "community_certificate",
                    "land_document",
                    "farmer_document",
                    "disability_certificate",
                    "bank_passbook",
                    "education_certificate",
                }:
                    raise ValueError(
                        f"Field '{key}' needs a supported document_type"
                    )
        return fields

    @field_validator("form_type")
    @classmethod
    def validate_form_type(cls, value: str) -> str:
        allowed = {
            "official_form", "generated_worksheet", "external_portal", "unavailable"
        }
        if value not in allowed:
            raise ValueError("Unsupported application form type")
        return value

    @field_validator("verification_status")
    @classmethod
    def validate_verification_status(cls, value: str) -> str:
        if value not in {"verified", "unverified"}:
            raise ValueError("Unsupported form verification status")
        return value

    @field_validator("source_url", "application_url", "official_url")
    @classmethod
    def validate_https_url(cls, value: str | None) -> str | None:
        if value is None:
            return None
        parsed = urlparse(value)
        if parsed.scheme != "https" or not parsed.hostname:
            raise ValueError("Application source URLs must use HTTPS")
        return value

    @model_validator(mode="after")
    def validate_form_configuration(self) -> "ApplicationFormUpsertRequest":
        if self.form_type == "unavailable" and self.fields:
            raise ValueError("Unavailable forms cannot define application fields")
        if self.form_type in {"official_form", "generated_worksheet"}:
            if not self.fields:
                raise ValueError("Application forms need at least one field")
            if self.verification_status == "verified" and not self.source_url:
                raise ValueError("Verified forms require an official source URL")
        if self.form_type == "external_portal":
            if self.application_url is None:
                raise ValueError("External portal forms require an application URL")
            if self.fields:
                raise ValueError("External portal forms cannot collect local form fields")
        return self
