#!/usr/bin/env python3
"""Build Tamil presentation data file from English presentation.json."""
import json
from pathlib import Path

PRES_PATH = Path("backend/data/scheme_presentation.json")
TA_PATH = Path("backend/data/scheme_presentation.ta.json")

with PRES_PATH.open("r", encoding="utf-8") as f:
    pres_data = json.load(f)

print(f"Total English schemes: {len(pres_data['schemes'])}")
print(f"Fields per scheme: {sorted(pres_data['schemes'][0].keys())}")
print()

# Print all 23 schemes with their English content for translation reference
for i, scheme in enumerate(pres_data['schemes'], 1):
    sid = scheme['scheme_id']
    print(f"{i}. {sid}")
    print(f"   display_name: {scheme.get('display_name', 'N/A')}")
    print(f"   short_description: {scheme.get('short_description', 'N/A')[:100]}...")
    print(f"   who_it_is_for: {scheme.get('who_it_is_for', 'N/A')}")
    print(f"   eligibility_summary: {scheme.get('eligibility_summary', 'N/A')[:80]}...")
    print(f"   documents: {scheme.get('documents', [])}")
    print(f"   application: {len(scheme.get('application', []))} steps")
    print(f"   benefits: {len(scheme.get('benefits', []))} items")
    print(f"   needs_review: {scheme.get('needs_review', False)}")
    print()
