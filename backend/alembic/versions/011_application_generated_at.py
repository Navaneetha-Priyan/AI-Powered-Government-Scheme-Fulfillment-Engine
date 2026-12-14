"""Persist application PDF generation timestamps."""
from alembic import op
import sqlalchemy as sa


revision = "011_application_generated_at"
down_revision = "010_application_review_metadata"
branch_labels = None
depends_on = None


def upgrade() -> None:
    columns = {
        column["name"]
        for column in sa.inspect(op.get_bind()).get_columns("applications")
    }
    if "generated_at" not in columns:
        op.add_column(
            "applications",
            sa.Column("generated_at", sa.DateTime(), nullable=True),
        )


def downgrade() -> None:
    columns = {
        column["name"]
        for column in sa.inspect(op.get_bind()).get_columns("applications")
    }
    if "generated_at" in columns:
        op.drop_column("applications", "generated_at")
