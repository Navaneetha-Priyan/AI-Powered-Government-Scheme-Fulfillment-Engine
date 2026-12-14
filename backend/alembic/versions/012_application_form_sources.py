"""Store scheme application form classification and verified sources."""
from alembic import op
import sqlalchemy as sa


revision = "012_application_form_sources"
down_revision = "011_application_generated_at"
branch_labels = None
depends_on = None


def upgrade() -> None:
    columns = {
        column["name"]
        for column in sa.inspect(op.get_bind()).get_columns("scheme_application_forms")
    }
    additions = (
        ("form_type", sa.String(length=32), "unavailable"),
        ("verification_status", sa.String(length=24), "unverified"),
        ("source_url", sa.String(length=500), None),
        ("application_url", sa.String(length=500), None),
    )
    for name, column_type, default in additions:
        if name in columns:
            continue
        op.add_column(
            "scheme_application_forms",
            sa.Column(
                name,
                column_type,
                nullable=default is None,
                server_default=default,
            ),
        )
        if default is not None:
            op.alter_column(
                "scheme_application_forms",
                name,
                existing_type=column_type,
                nullable=False,
                server_default=None,
            )


def downgrade() -> None:
    columns = {
        column["name"]
        for column in sa.inspect(op.get_bind()).get_columns("scheme_application_forms")
    }
    for name in ("application_url", "source_url", "verification_status", "form_type"):
        if name in columns:
            op.drop_column("scheme_application_forms", name)
