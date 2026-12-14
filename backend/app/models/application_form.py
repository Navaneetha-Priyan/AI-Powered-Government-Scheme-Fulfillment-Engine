"""Versioned, scheme-specific application form definitions."""
from datetime import datetime
from uuid import uuid4

from sqlalchemy import Boolean, CHAR, Column, DateTime, ForeignKey, Index, Integer, JSON, String, Text

from app.database.connection import Base


class SchemeApplicationForm(Base):
    __tablename__ = "scheme_application_forms"

    id = Column(CHAR(36), primary_key=True, default=lambda: str(uuid4()))
    scheme_id = Column(CHAR(36), ForeignKey("government_schemes.id", ondelete="CASCADE"), nullable=False)
    form_name = Column(String(255), nullable=False)
    version = Column(Integer, nullable=False, default=1)
    description = Column(Text, nullable=True)
    fields = Column(JSON, nullable=False, default=list)
    form_type = Column(String(32), nullable=False, default="unavailable")
    verification_status = Column(String(24), nullable=False, default="unverified")
    source_url = Column(String(500), nullable=True)
    application_url = Column(String(500), nullable=True)
    source_scheme_id = Column(String(64), nullable=True)
    application_type = Column(String(32), nullable=False, default="application")
    apply_channel = Column(Text, nullable=True)
    official_url = Column(String(500), nullable=True)
    required_documents = Column(JSON, nullable=True, default=list)
    disclaimer = Column(Text, nullable=True)
    is_active = Column(Boolean, nullable=False, default=True)
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow)
    updated_at = Column(DateTime, nullable=True, default=datetime.utcnow, onupdate=datetime.utcnow)

    __table_args__ = (
        Index("ix_scheme_application_form_active", "scheme_id", "is_active"),
        Index("ix_scheme_application_forms_source_scheme_id", "source_scheme_id"),
    )
