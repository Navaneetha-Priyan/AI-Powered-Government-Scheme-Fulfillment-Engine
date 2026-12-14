"""Store imported application-assist form metadata."""
from alembic import op
import sqlalchemy as sa


revision = "013_scheme_form_definitions"
down_revision = "012_application_form_sources"
branch_labels = None
depends_on = None


def upgrade() -> None:
    columns = {
        column["name"]
        for column in sa.inspect(op.get_bind()).get_columns(
            "scheme_application_forms"
        )
    }
    additions = (
        ("source_scheme_id", sa.String(length=64), None),
        ("application_type", sa.String(length=32), "application"),
        ("apply_channel", sa.Text(), None),
        ("official_url", sa.String(length=500), None),
        ("required_documents", sa.JSON(), None),
        ("disclaimer", sa.Text(), None),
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

    indexes = {
        index["name"]
        for index in sa.inspect(op.get_bind()).get_indexes(
            "scheme_application_forms"
        )
    }
    if "ix_scheme_application_forms_source_scheme_id" not in indexes:
        op.create_index(
            "ix_scheme_application_forms_source_scheme_id",
            "scheme_application_forms",
            ["source_scheme_id"],
        )


def downgrade() -> None:
    indexes = {
        index["name"]
        for index in sa.inspect(op.get_bind()).get_indexes(
            "scheme_application_forms"
        )
    }
    if "ix_scheme_application_forms_source_scheme_id" in indexes:
        op.drop_index(
            "ix_scheme_application_forms_source_scheme_id",
            table_name="scheme_application_forms",
        )
    columns = {
        column["name"]
        for column in sa.inspect(op.get_bind()).get_columns(
            "scheme_application_forms"
        )
    }
    for name in (
        "disclaimer",
        "required_documents",
        "official_url",
        "apply_channel",
        "application_type",
        "source_scheme_id",
    ):
        if name in columns:
            op.drop_column("scheme_application_forms", name)
