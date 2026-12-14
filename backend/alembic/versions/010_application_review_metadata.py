"""Persist application field conflicts and validation errors."""
from alembic import op
import sqlalchemy as sa


revision = "010_application_review_metadata"
down_revision = "009_application_forms"
branch_labels = None
depends_on = None


def upgrade() -> None:
    inspector = sa.inspect(op.get_bind())
    columns = {item["name"] for item in inspector.get_columns("applications")}
    for name in ("field_conflicts", "validation_errors"):
        if name in columns:
            continue
        op.add_column("applications", sa.Column(name, sa.JSON(), nullable=True))
        op.execute(sa.text(f"UPDATE applications SET {name} = JSON_OBJECT() WHERE {name} IS NULL"))
        op.alter_column("applications", name, existing_type=sa.JSON(), nullable=False)


def downgrade() -> None:
    op.drop_column("applications", "validation_errors")
    op.drop_column("applications", "field_conflicts")
