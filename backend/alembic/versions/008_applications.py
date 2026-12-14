"""Create Module 7 application fulfillment records."""
from alembic import op
import sqlalchemy as sa


revision = "008_applications"
down_revision = "007_canonical_scheme_ids"
branch_labels = None
depends_on = None


def upgrade() -> None:
    inspector = sa.inspect(op.get_bind())
    if "applications" in inspector.get_table_names():
        expected = {
            "id", "citizen_id", "scheme_id", "status", "application_data",
            "missing_required_fields", "missing_optional_fields",
            "generated_file_name", "generated_file_path", "generation_error",
            "created_at", "updated_at",
        }
        actual = {column["name"] for column in inspector.get_columns("applications")}
        if not expected.issubset(actual):
            raise RuntimeError(
                "Existing applications table is not compatible with revision 008; "
                f"missing columns: {sorted(expected - actual)}"
            )
        existing_indexes = {index["name"] for index in inspector.get_indexes("applications")}
        for name, columns in (
            ("ix_applications_citizen_id", ["citizen_id"]),
            ("ix_applications_scheme_id", ["scheme_id"]),
            ("ix_applications_citizen_scheme", ["citizen_id", "scheme_id"]),
        ):
            if name not in existing_indexes:
                op.create_index(name, "applications", columns)
        return

    op.create_table(
        "applications",
        sa.Column("id", sa.CHAR(36), primary_key=True),
        sa.Column("citizen_id", sa.CHAR(36), sa.ForeignKey("citizens.id", ondelete="CASCADE"), nullable=False),
        sa.Column("scheme_id", sa.CHAR(36), sa.ForeignKey("government_schemes.id", ondelete="CASCADE"), nullable=False),
        sa.Column("status", sa.Enum("draft", "missing_information", "ready", "generating", "generated", "failed", name="applicationstatus"), nullable=False),
        sa.Column("application_data", sa.JSON(), nullable=False),
        sa.Column("missing_required_fields", sa.JSON(), nullable=False),
        sa.Column("missing_optional_fields", sa.JSON(), nullable=False),
        sa.Column("generated_file_name", sa.String(255), nullable=True),
        sa.Column("generated_file_path", sa.String(500), nullable=True),
        sa.Column("generation_error", sa.Text(), nullable=True),
        sa.Column("created_at", sa.DateTime(), nullable=False),
        sa.Column("updated_at", sa.DateTime(), nullable=True),
    )
    op.create_index("ix_applications_citizen_id", "applications", ["citizen_id"])
    op.create_index("ix_applications_scheme_id", "applications", ["scheme_id"])
    op.create_index("ix_applications_citizen_scheme", "applications", ["citizen_id", "scheme_id"])


def downgrade() -> None:
    op.drop_index("ix_applications_citizen_scheme", table_name="applications")
    op.drop_index("ix_applications_scheme_id", table_name="applications")
    op.drop_index("ix_applications_citizen_id", table_name="applications")
    op.drop_table("applications")
