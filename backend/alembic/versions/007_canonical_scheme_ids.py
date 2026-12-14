"""Add stable canonical IDs for the versioned scheme catalogue.

Revision ID: 007_canonical_scheme_ids
Revises: 006_document_status_enum
"""
from alembic import op
import sqlalchemy as sa


revision = "007_canonical_scheme_ids"
down_revision = "006_document_status_enum"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "government_schemes",
        sa.Column("canonical_scheme_id", sa.String(100), nullable=True),
    )
    op.create_index(
        "ix_government_schemes_canonical_scheme_id",
        "government_schemes",
        ["canonical_scheme_id"],
        unique=True,
    )


def downgrade() -> None:
    op.drop_index(
        "ix_government_schemes_canonical_scheme_id",
        table_name="government_schemes",
    )
    op.drop_column("government_schemes", "canonical_scheme_id")