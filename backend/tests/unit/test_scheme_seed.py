"""Tests for the reproducible canonical scheme catalogue seed."""
from __future__ import annotations

from app.models.government_scheme import GovernmentScheme, SchemeStatus
from app.repositories.government_scheme_repository import GovernmentSchemeRepository
from app.services.eligibility_catalog_service import load_eligibility_catalogue
from app.services.scheme_presentation_service import get_presentation_by_scheme_id
from scripts.seed_schemes import seed_schemes


def test_seed_creates_all_canonical_schemes(test_db):
    result = seed_schemes(test_db)

    assert result.created == 23
    assert test_db.query(GovernmentScheme).count() == 23
    assert {
        row.canonical_scheme_id for row in test_db.query(GovernmentScheme).all()
    } == {entry.scheme_id for entry in load_eligibility_catalogue()}


def test_seed_is_idempotent_and_activates_existing_canonical_scheme(test_db):
    existing = GovernmentScheme(
        canonical_scheme_id="pm-kisan",
        scheme_name="Old PM Kisan Name",
        description="old",
        category="old",
        department="old",
        government_level="central",
        language="en",
        status=SchemeStatus.DRAFT,
        is_deleted=False,
    )
    test_db.add(existing)
    test_db.commit()

    first = seed_schemes(test_db)
    second = seed_schemes(test_db)

    assert first.created == 22
    assert second.created == 0
    assert test_db.query(GovernmentScheme).count() == 23
    assert test_db.query(GovernmentScheme).filter_by(canonical_scheme_id="pm-kisan").one().status == SchemeStatus.ACTIVE


def test_seed_preserves_unrelated_scheme_and_presentation_mapping(test_db):
    unrelated = GovernmentScheme(
        scheme_name="Farmer Support Scheme",
        description="Development fixture",
        category="General Welfare",
        department="Development",
        government_level="central",
        language="en",
        status=SchemeStatus.DRAFT,
        is_deleted=False,
    )
    test_db.add(unrelated)
    test_db.commit()

    seed_schemes(test_db)

    preserved = test_db.query(GovernmentScheme).filter_by(scheme_name="Farmer Support Scheme").one()
    assert preserved.canonical_scheme_id is None
    assert test_db.query(GovernmentScheme).count() == 24

    for entry in load_eligibility_catalogue():
        scheme = test_db.query(GovernmentScheme).filter_by(canonical_scheme_id=entry.scheme_id).one()
        presentation = get_presentation_by_scheme_id(entry.scheme_id)
        assert presentation is not None
        assert scheme.scheme_name == presentation["display_name"]
        assert GovernmentSchemeRepository(test_db).get(entry.scheme_id).id == scheme.id