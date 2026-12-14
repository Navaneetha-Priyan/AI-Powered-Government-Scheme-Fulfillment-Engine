"""Add versioned scheme application forms and draft form snapshots."""
from alembic import op
import sqlalchemy as sa


revision = "009_application_forms"
down_revision = "008_applications"
branch_labels = None
depends_on = None


def upgrade() -> None:
    inspector = sa.inspect(op.get_bind())
    tables = set(inspector.get_table_names())
    if "scheme_application_forms" not in tables:
        op.create_table(
            "scheme_application_forms",
            sa.Column("id", sa.CHAR(36), primary_key=True),
            sa.Column("scheme_id", sa.CHAR(36), sa.ForeignKey("government_schemes.id", ondelete="CASCADE"), nullable=False),
            sa.Column("form_name", sa.String(255), nullable=False),
            sa.Column("version", sa.Integer(), nullable=False, server_default="1"),
            sa.Column("description", sa.Text(), nullable=True),
            sa.Column("fields", sa.JSON(), nullable=False),
            sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.true()),
            sa.Column("created_at", sa.DateTime(), nullable=False),
            sa.Column("updated_at", sa.DateTime(), nullable=True),
        )
    form_indexes = {item["name"] for item in sa.inspect(op.get_bind()).get_indexes("scheme_application_forms")}
    if "ix_scheme_application_form_active" not in form_indexes:
        op.create_index("ix_scheme_application_form_active", "scheme_application_forms", ["scheme_id", "is_active"])
    if "ix_scheme_application_forms_scheme_id" not in form_indexes:
        op.create_index("ix_scheme_application_forms_scheme_id", "scheme_application_forms", ["scheme_id"])

    columns = {item["name"] for item in sa.inspect(op.get_bind()).get_columns("applications")}
    if "form_id" not in columns:
        op.add_column("applications", sa.Column("form_id", sa.CHAR(36), nullable=True))
    if "form_version" not in columns:
        op.add_column("applications", sa.Column("form_version", sa.Integer(), nullable=True))
    if "field_sources" not in columns:
        op.add_column("applications", sa.Column("field_sources", sa.JSON(), nullable=True))
        op.execute(sa.text("UPDATE applications SET field_sources = JSON_OBJECT() WHERE field_sources IS NULL"))
        op.alter_column("applications", "field_sources", existing_type=sa.JSON(), nullable=False)

    inspector = sa.inspect(op.get_bind())
    fk_names = {item["name"] for item in inspector.get_foreign_keys("applications")}
    if "fk_applications_form_id" not in fk_names:
        op.create_foreign_key("fk_applications_form_id", "applications", "scheme_application_forms", ["form_id"], ["id"], ondelete="SET NULL")
    indexes = {item["name"] for item in sa.inspect(op.get_bind()).get_indexes("applications")}
    if "ix_applications_form_id" not in indexes:
        op.create_index("ix_applications_form_id", "applications", ["form_id"])


def downgrade() -> None:
    op.drop_index("ix_applications_form_id", table_name="applications")
    op.drop_constraint("fk_applications_form_id", "applications", type_="foreignkey")
    op.drop_column("applications", "form_version")
    op.drop_column("applications", "field_sources")
    op.drop_column("applications", "form_id")
    op.drop_index("ix_scheme_application_forms_scheme_id", table_name="scheme_application_forms")
    op.drop_index("ix_scheme_application_form_active", table_name="scheme_application_forms")
    op.drop_table("scheme_application_forms")
