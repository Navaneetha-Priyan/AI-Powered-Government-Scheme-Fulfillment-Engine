"""Persisted citizen application fulfillment records."""
from datetime import datetime
from uuid import uuid4

from sqlalchemy import CHAR, Column, DateTime, Enum, ForeignKey, Index, Integer, JSON, String, Text

from app.database.connection import Base
import enum


class ApplicationStatus(str, enum.Enum):
    DRAFT = "draft"
    MISSING_INFORMATION = "missing_information"
    READY = "ready"
    GENERATING = "generating"
    GENERATED = "generated"
    FAILED = "failed"


class Application(Base):
    __tablename__ = "applications"

    id = Column(CHAR(36), primary_key=True, default=lambda: str(uuid4()))
    citizen_id = Column(CHAR(36), ForeignKey("citizens.id", ondelete="CASCADE"), nullable=False, index=True)
    scheme_id = Column(CHAR(36), ForeignKey("government_schemes.id", ondelete="CASCADE"), nullable=False, index=True)
    form_id = Column(CHAR(36), ForeignKey("scheme_application_forms.id", ondelete="SET NULL"), nullable=True, index=True)
    form_version = Column(Integer, nullable=True)
    status = Column(Enum(ApplicationStatus, values_callable=lambda x: [item.value for item in x]), nullable=False, default=ApplicationStatus.DRAFT)
    application_data = Column(JSON, nullable=False, default=dict)
    field_sources = Column(JSON, nullable=False, default=dict)
    field_conflicts = Column(JSON, nullable=False, default=dict)
    validation_errors = Column(JSON, nullable=False, default=dict)
    missing_required_fields = Column(JSON, nullable=False, default=list)
    missing_optional_fields = Column(JSON, nullable=False, default=list)
    generated_file_name = Column(String(255), nullable=True)
    generated_file_path = Column(String(500), nullable=True)
    generated_at = Column(DateTime, nullable=True)
    generation_error = Column(Text, nullable=True)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)
    updated_at = Column(DateTime, nullable=True, default=datetime.utcnow, onupdate=datetime.utcnow)

    __table_args__ = (
        Index("ix_applications_citizen_scheme", "citizen_id", "scheme_id"),
    )
