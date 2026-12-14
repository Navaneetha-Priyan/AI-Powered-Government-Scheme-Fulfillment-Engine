"""
build_scheme_forms.py
=====================
Generates application-form definitions for the 50 schemes in
government_schemes_dataset.csv and (optionally) a prefilled PDF per scheme.

Outputs
-------
  scheme_forms.json        one form definition per scheme (seed your backend with this)
  sample_pdfs/<slug>.pdf   with --pdf : prefilled "application-assist" PDFs

Usage
-----
  pip install reportlab
  python build_scheme_forms.py                 # writes scheme_forms.json
  python build_scheme_forms.py --pdf           # + PDFs for all 50 using SAMPLE_PROFILE
  python build_scheme_forms.py --pdf --only 1 24 19   # PDFs for selected S.No values

IMPORTANT (be upfront with your examiners)
------------------------------------------
These are *application-assist* forms: the fields are modelled on what each scheme
typically collects, so the app can pre-fill them from the mock DigiLocker profile.
They are NOT pixel-copies of the official forms, and nothing is submitted to a
government portal. Each definition carries `official_url` and `apply_channel`
so the citizen is told where the real application is lodged. Before the final demo,
verify the extra fields / documents of your 5-6 showcase schemes against the
official guideline PDFs.
"""
import argparse
import csv
import json
import os
import re

CSV_PATH = "government_schemes_dataset.csv"

# --------------------------------------------------------------------------
# Field helpers.  profile_key = key in your mock DigiLocker citizen profile.
# --------------------------------------------------------------------------
def F(key, label, ftype="text", options=None, profile_key=None, required=True, label_ta=None):
    d = {"key": key, "label": label, "type": ftype, "required": required}
    if options:
        d["options"] = options
    if profile_key:
        d["profile_key"] = profile_key
    if label_ta:
        d["label_ta"] = label_ta
    return d

YN = ["Yes", "No"]
CATS = ["General", "OBC", "BC", "MBC", "SC", "ST"]

IDENTITY = [
    F("full_name", "Full name (as per Aadhaar)", profile_key="full_name", label_ta="முழு பெயர்"),
    F("father_or_spouse_name", "Father / Spouse name", profile_key="father_or_spouse_name", label_ta="தந்தை / கணவர் பெயர்"),
    F("dob", "Date of birth", "date", profile_key="dob", label_ta="பிறந்த தேதி"),
    F("gender", "Gender", "select", ["Male", "Female", "Transgender"], "gender", label_ta="பாலினம்"),
    F("mobile", "Mobile number", profile_key="mobile", label_ta="கைபேசி எண்"),
    F("aadhaar_number", "Aadhaar number", profile_key="aadhaar_number", label_ta="ஆதார் எண்"),
    F("ration_card_number", "Ration card number", profile_key="ration_card_number", label_ta="குடும்ப அட்டை எண்"),
]
ADDRESS = [
    F("address", "Address / door no., street", "textarea", profile_key="address", label_ta="முகவரி"),
    F("village", "Village / town", profile_key="village", label_ta="கிராமம் / நகரம்"),
    F("block", "Block / taluk", profile_key="block", label_ta="வட்டாரம் / வட்டம்"),
    F("district", "District", profile_key="district", label_ta="மாவட்டம்"),
    F("state", "State", profile_key="state", label_ta="மாநிலம்"),
    F("pincode", "PIN code", profile_key="pincode", label_ta="அஞ்சல் குறியீடு"),
]
CATEGORY = [
    F("social_category", "Social category", "select", CATS, "social_category", label_ta="சமூகப் பிரிவு"),
    F("annual_income", "Annual family income (Rs)", "number", profile_key="annual_income", label_ta="ஆண்டு வருமானம் (ரூ)"),
]
BANK = [
    F("bank_name", "Bank name", profile_key="bank_name", label_ta="வங்கி பெயர்"),
    F("bank_account_number", "Bank account number", profile_key="bank_account_number", label_ta="வங்கிக் கணக்கு எண்"),
    F("ifsc", "IFSC code", profile_key="ifsc", label_ta="IFSC குறியீடு"),
]
LAND = [
    F("land_area_acres", "Land owned / cultivated (acres)", "number", profile_key="land_area_acres", label_ta="நில அளவு (ஏக்கர்)"),
    F("survey_number", "Survey / patta number", profile_key="survey_number", label_ta="சர்வே / பட்டா எண்"),
]
NOMINEE = [
    F("nominee_name", "Nominee name"),
    F("nominee_relation", "Nominee relationship"),
    F("nominee_dob", "Nominee date of birth", "date", required=False),
]
LMP = [
    F("lmp_date", "Last menstrual period (LMP) date", "date"),
    F("edd", "Expected date of delivery", "date", required=False),
    F("pregnancy_registration_id", "Pregnancy registration ID (RCH / PICME / MCTS)", required=False),
]
GROUPS = {"id": IDENTITY, "addr": ADDRESS, "cat": CATEGORY, "bank": BANK, "land": LAND, "nom": NOMINEE, "lmp": LMP}

# --------------------------------------------------------------------------
# Per-scheme definitions, keyed by S.No from the CSV.
#   groups  : common field groups to include
#   extra   : scheme-specific fields
#   docs    : documents to carry / upload
#   channel : where the real application is lodged
#   type    : "application" | "automatic_entitlement" (no separate application exists)
# --------------------------------------------------------------------------
PORTAL = "Official portal (self / CSC operator)"
SCHEMES = {
 1: dict(groups=["id","addr","bank","land"], channel="PM-KISAN portal, CSC, or Village/Revenue officer",
   extra=[F("khata_number","Khata / land record number"), F("ownership_type","Land ownership","select",["Sole owner","Joint owner"]),
          F("is_income_tax_payer","Income tax payer in last assessment year?","select",YN),
          F("is_govt_employee_or_pensioner","Govt. employee / pensioner (non Group-D)?","select",YN)],
   docs=["Aadhaar card","Land ownership record (patta / chitta / khata)","Bank passbook (Aadhaar-seeded)","Mobile number"]),
 2: dict(groups=["id","addr","bank","land"], channel="PMFBY portal, bank branch, CSC or insurance company agent",
   extra=[F("crop_name","Crop to be insured"), F("season","Season","select",["Kharif","Rabi"]),
          F("sown_area_acres","Area sown (acres)","number"), F("loanee_farmer","Taking a crop loan?","select",YN),
          F("tenant_farmer","Cultivating as tenant?","select",YN)],
   docs=["Aadhaar card","Land record / tenancy agreement","Bank passbook","Sowing declaration (self / VAO)"]),
 3: dict(groups=["id","addr","bank","land"], channel="Nearest bank branch / cooperative society",
   extra=[F("loan_amount_requested","Credit limit requested (Rs)","number"), F("crop_pattern","Crops grown (comma separated)"),
          F("existing_kcc","Existing KCC?","select",YN)],
   docs=["Aadhaar card","Land record","Passport photo","Bank KYC form"]),
 4: dict(groups=["id","addr","land"], channel="Block agriculture office / Soil Health portal",
   extra=[F("plot_area_acres","Plot area for sampling (acres)","number"), F("irrigation_type","Irrigation","select",["Rainfed","Well/Borewell","Canal","Tank"]),
          F("previous_crop","Previous crop")],
   docs=["Land record","Aadhaar card"]),
 5: dict(groups=["id","addr","land","bank"], channel="District agriculture / horticulture office",
   extra=[F("irrigation_source","Water source","select",["Borewell","Open well","Canal","Farm pond"]),
          F("system_type","System requested","select",["Drip","Sprinkler","Both"]),
          F("area_to_irrigate_acres","Area to be covered (acres)","number")],
   docs=["Land record","Aadhaar card","Bank passbook","Water source proof"]),
 6: dict(groups=["id","addr","bank"], channel="e-NAM portal / local APMC mandi",
   extra=[F("user_type","Registering as","select",["Farmer","Trader","Commission agent"]),
          F("main_commodity","Main commodity"), F("mandi_name","Preferred mandi")],
   docs=["Aadhaar card","Bank passbook","Land record (farmers)","Trade licence (traders)"]),
 7: dict(groups=["id","addr","land","bank"], channel="State agriculture department (via block office)",
   extra=[F("activity","Activity / project proposed"), F("estimated_cost","Estimated cost (Rs)","number")],
   docs=["Aadhaar card","Land record","Bank passbook","Project estimate"]),
 8: dict(groups=["id","addr","bank","land","nom"], channel="CSC (Maandhan portal)",
   extra=[F("monthly_contribution","Monthly contribution (Rs)","number"), F("spouse_name","Spouse name",required=False)],
   docs=["Aadhaar card","Bank passbook / Jan Dhan","Land record"]),
 9: dict(groups=["id","addr","nom"], channel="Any bank branch / Business Correspondent",
   extra=[F("occupation","Occupation"), F("account_type","Account type","select",["Basic savings (zero balance)"]),
          F("existing_bank_account","Already has a bank account?","select",YN)],
   docs=["Aadhaar card (or other OVD)","Passport photo"]),
 10: dict(groups=["id","addr","cat","bank"], channel="Bank / NBFC / MFI branch or Udyamimitra portal",
   extra=[F("business_name","Business name"), F("business_activity","Business activity"),
          F("loan_category","Loan category","select",["Shishu (up to 50k)","Kishor (50k-5L)","Tarun (5L-10L)","TarunPlus"]),
          F("loan_amount","Loan amount requested (Rs)","number"), F("existing_loans","Existing loans (Rs)","number",required=False)],
   docs=["Aadhaar card","PAN (if available)","Business address proof","Quotation for machinery/stock","Bank statement (6 months)"]),
 11: dict(groups=["id","bank","nom"], channel="Your savings bank branch / net banking",
   extra=[F("auto_debit_consent","Consent for annual auto-debit","select",YN)], docs=["Aadhaar card","Bank account"]),
 12: dict(groups=["id","bank","nom"], channel="Your savings bank branch / net banking",
   extra=[F("auto_debit_consent","Consent for annual auto-debit","select",YN), F("health_declaration","Good-health declaration","select",YN)],
   docs=["Aadhaar card","Bank account"]),
 13: dict(groups=["id","bank","nom"], channel="Your bank / post office branch",
   extra=[F("pension_amount","Monthly pension wanted (Rs)","select",["1000","2000","3000","4000","5000"]),
          F("spouse_name","Spouse name",required=False), F("is_income_tax_payer","Income tax payer?","select",YN)],
   docs=["Aadhaar card","Bank / post office account","Mobile number"]),
 14: dict(groups=["addr"], channel="Post office / authorised bank",
   extra=[F("girl_name","Girl child name"), F("girl_dob","Girl child date of birth","date"),
          F("guardian_name","Parent / guardian name",profile_key="full_name"), F("guardian_aadhaar","Guardian Aadhaar",profile_key="aadhaar_number"),
          F("initial_deposit","Initial deposit (Rs, min 250)","number")],
   docs=["Girl child birth certificate","Guardian Aadhaar & address proof","Guardian photo"]),
 15: dict(groups=["id","addr","cat","bank"], channel="PM Vishwakarma portal via CSC",
   extra=[F("trade","Traditional trade","select",["Carpenter","Boat maker","Armourer","Blacksmith","Hammer & toolkit maker","Locksmith","Goldsmith","Potter","Sculptor/Stone carver","Cobbler","Mason","Basket/Mat/Broom maker","Doll & toy maker","Barber","Garland maker","Washerman","Tailor","Fishing net maker"]),
          F("years_in_trade","Years in this trade","number"), F("govt_employee_in_family","Anyone in family in govt. service?","select",YN)],
   docs=["Aadhaar card","Bank passbook","Mobile linked to Aadhaar","Ration card"]),
 16: dict(groups=["id","addr","bank"], channel="PM SVANidhi portal / bank / CSC",
   extra=[F("vending_certificate_no","Certificate of Vending / LoR number"), F("vending_location","Vending location"),
          F("vending_type","What do you sell?"), F("loan_amount","First loan (Rs)","select",["10000","15000","20000"])],
   docs=["Aadhaar card","Vending certificate / LoR from ULB","Bank passbook"]),
 17: dict(groups=["id","addr","cat","bank"], channel="Stand-Up Mitra portal / bank branch",
   extra=[F("enterprise_name","Proposed enterprise name"), F("enterprise_sector","Sector","select",["Manufacturing","Services","Trading"]),
          F("project_cost","Project cost (Rs)","number"), F("loan_amount","Loan requested (Rs)","number"),
          F("first_time_entrepreneur","First-time entrepreneur?","select",YN)],
   docs=["Aadhaar card","Caste certificate (SC/ST)","Project report","Address & business proof","Bank statement"]),
 18: dict(groups=["id","addr","cat","bank"], channel="Village Organisation / Block Mission Management Unit",
   extra=[F("shg_name","SHG name"), F("shg_members","Members in SHG","number"), F("monthly_saving","Monthly saving per member (Rs)","number"),
          F("bpl_household","BPL household?","select",YN)],
   docs=["Aadhaar card","Ration card","SHG bank account details","SHG resolution"]),
 19: dict(groups=["id","addr","bank"], channel="Gram Panchayat (job card) / Block office",
   extra=[F("household_adults","Adult members wanting work","number"), F("job_card_number","Existing job card no.",required=False),
          F("work_days_requested","Days of work requested","number"), F("work_start_date","Work needed from","date")],
   docs=["Aadhaar card (all adults)","Passport photos","Ration card / address proof"]),
 20: dict(groups=["id","addr","cat","bank"], channel="Gram Panchayat / Block Development Office",
   extra=[F("secc_id","SECC / Awaas+ household ID",required=False), F("current_house_type","Current house","select",["Houseless","Kutcha (1-2 rooms)","Dilapidated"]),
          F("own_land_for_house","Own land for house?","select",YN), F("job_card_number","MGNREGA job card no.",required=False),
          F("swachh_bharat_toilet","Has toilet?","select",YN)],
   docs=["Aadhaar card","Bank passbook","Job card","Land / patta document","Ration card"]),
 21: dict(groups=["id","addr","cat","bank"], channel="PMAY-U portal / ULB office / CSC",
   extra=[F("income_group","Income group","select",["EWS (up to 3L)","LIG (3-6L)","MIG-I (6-12L)","MIG-II (12-18L)"]),
          F("owns_pucca_house","Own a pucca house anywhere in India?","select",YN), F("vertical","Component","select",["Beneficiary-led construction","Affordable housing","Interest subsidy (CLSS)"])],
   docs=["Aadhaar card","Income proof","Bank passbook","Land / sale document","Self-declaration of no pucca house"]),
 22: dict(groups=["id","addr"], channel="Gram Panchayat / Village Water & Sanitation Committee",
   extra=[F("has_tap_connection","Existing tap connection?","select",YN), F("household_members","Household members","number")],
   docs=["Aadhaar card","Ration card","Address proof"]),
 23: dict(groups=["id","addr","bank"], channel="Gram Panchayat / Block office",
   extra=[F("has_toilet","Household has toilet?","select",YN), F("household_members","Household members","number"),
          F("beneficiary_group","Eligible group","select",["BPL","SC/ST","Small/marginal farmer","Landless w/ housing","Disabled","Woman-headed"])],
   docs=["Aadhaar card","Bank passbook","Ration card / BPL proof"]),
 24: dict(groups=["id","addr","cat"], channel="Ayushman Mitra at empanelled hospital / CSC / pmjay portal",
   extra=[F("family_members","Family members (count)","number"), F("occupation_category","Occupation","select",["Casual labour","Agricultural labour","Rural artisan","Domestic worker","Street vendor","Other"]),
          F("secc_household_id","SECC / PM-JAY family ID",required=False)],
   docs=["Aadhaar card","Ration card","Mobile number"]),
 25: dict(groups=["id","addr"], channel="Primary Health Centre / Health & Wellness Centre",
   extra=[F("service_needed","Service needed","select",["Maternal care","Child immunisation","Free diagnostics","Free drugs","NCD screening","Other"]),
          F("health_complaint","Short description","textarea",required=False)],
   docs=["Aadhaar card / any ID"]),
 26: dict(groups=["id","addr","bank","lmp"], channel="ANM / ASHA / Government hospital",
   extra=[F("bpl_card_number","BPL card no.",required=False), F("delivery_facility","Planned delivery facility"), F("pregnancy_number","Pregnancy number","number")],
   docs=["Aadhaar card","JSY / MCP card","Bank passbook","BPL / ration card"]),
 27: dict(groups=["id","addr","bank","lmp"], channel="Anganwadi centre / Health facility / PMMVY portal",
   extra=[F("mcts_id","MCTS / RCH ID",required=False), F("is_first_living_child","First living child?","select",YN),
          F("govt_job_with_maternity_benefit","Receiving maternity benefit from govt. job?","select",YN)],
   docs=["Aadhaar card","MCP card","Bank passbook","Husband's Aadhaar"]),
 28: dict(groups=["id","addr"], channel="Local Anganwadi centre",
   extra=[F("beneficiary_type","Beneficiary","select",["Child 6m-3y","Child 3-6y","Pregnant woman","Lactating mother","Adolescent girl"]),
          F("child_name","Child name",required=False), F("child_dob","Child date of birth","date",required=False), F("anganwadi_centre","Anganwadi centre name/no.",required=False)],
   docs=["Birth certificate / MCP card","Aadhaar / ration card"]),
 29: dict(groups=["addr"], channel="School (headmaster) - automatic for enrolled children",
   extra=[F("student_name","Student name"), F("class","Class","select",["1","2","3","4","5","6","7","8"]), F("school_name","School name"),
          F("udise_code","School UDISE code",required=False), F("guardian_name","Parent / guardian",profile_key="full_name")],
   docs=["School enrolment record"], type="automatic_entitlement"),
 30: dict(groups=["addr"], channel="Anganwadi / District Women & Child Development office",
   extra=[F("girl_name","Girl child name"), F("girl_dob","Girl child date of birth","date"), F("guardian_name","Parent / guardian",profile_key="full_name"),
          F("support_needed","Support needed","select",["Birth registration","School enrolment","Sukanya Samriddhi","Awareness programme"])],
   docs=["Birth certificate","Guardian Aadhaar"]),
 31: dict(groups=["id","addr","bank"], channel="LPG distributor / PMUY portal / CSC",
   extra=[F("lpg_distributor","Preferred LPG distributor"), F("family_members","Family members","number"),
          F("existing_lpg","Any LPG connection in household?","select",YN), F("bpl_basis","Eligibility basis","select",["BPL ration card","SECC","SC/ST","PMAY-G","Antyodaya","Forest dweller","Tea garden"])],
   docs=["Aadhaar card","BPL / ration card","Bank passbook","Passport photo","KYC form"]),
 32: dict(groups=["id","addr","cat","bank"], channel="Block / Taluk office, Social Welfare dept.",
   extra=[F("bpl_card_number","BPL card / list no."), F("age_proof_type","Age proof","select",["Aadhaar","School certificate","Voter ID","Medical certificate"]),
          F("receiving_other_pension","Receiving other pension?","select",YN)],
   docs=["Age proof","BPL proof","Bank passbook","Aadhaar card","Passport photo"]),
 33: dict(groups=["id","addr","bank","nom"], channel="LIC branch / online (licindia.in)",
   extra=[F("investment_amount","Purchase price (Rs)","number"), F("pension_mode","Pension mode","select",["Monthly","Quarterly","Half-yearly","Yearly"])],
   docs=["Aadhaar card","PAN card","Bank passbook","Age proof"]),
 34: dict(groups=["id","addr","bank"], channel="PMKVY training centre / Skill India portal",
   extra=[F("education","Highest education"), F("preferred_sector","Preferred sector"), F("prior_experience","Prior work experience",required=False),
          F("employment_status","Current status","select",["Unemployed","School dropout","College dropout","Working"])],
   docs=["Aadhaar card","Education certificate","Bank passbook","Passport photo"]),
 35: dict(groups=["id","addr","cat","bank"], channel="National Scholarship Portal (via institution nodal officer)",
   extra=[F("course","Course name"), F("institution","Institution name"), F("year_of_study","Year of study"),
          F("previous_marks_percent","Previous exam %","number"), F("caste_certificate_no","Community certificate no."), F("hosteller","Hosteller?","select",YN)],
   docs=["Aadhaar card","Community certificate","Income certificate","Marksheet","Fee receipt","Bank passbook"]),
 36: dict(groups=["id","addr","cat","bank"], channel="Taluk Supply Office / State PDS portal",
   extra=[F("family_members","Family members (count)","number"), F("head_of_family_gender","Head of family gender","select",["Male","Female"]),
          F("existing_card","Already have a ration card?","select",YN), F("lpg_connection","Has LPG connection?","select",YN)],
   docs=["Aadhaar of all members","Address proof","Passport photo of head","Gas connection proof (if any)"]),
 37: dict(groups=["id","addr"], channel="Automatic for NFSA card holders - collect at your ration shop",
   extra=[F("card_type","Ration card type","select",["AAY","PHH"]), F("fair_price_shop","Fair price shop name / code")],
   docs=["Ration card","Aadhaar (for e-KYC at shop)"], type="automatic_entitlement"),
 38: dict(groups=["id","addr","cat","bank"], channel="TRIFED / Van Dhan Vikas Kendra / District Collector office",
   extra=[F("shg_name","Van Dhan SHG name"), F("forest_produce","Forest produce collected"), F("monthly_quantity_kg","Monthly quantity (kg)","number")],
   docs=["Aadhaar card","ST certificate","Bank passbook"]),
 39: dict(groups=["id","addr","bank","nom"], channel="CSC (Maandhan portal)",
   extra=[F("business_name","Shop / business name"), F("gst_number","GSTIN",required=False), F("annual_turnover","Annual turnover (Rs)","number"),
          F("other_pension","In EPFO/ESIC/NPS?","select",YN)],
   docs=["Aadhaar card","Bank passbook","Business proof"]),
 40: dict(groups=["id","addr","bank","nom"], channel="CSC (Maandhan portal)",
   extra=[F("occupation","Occupation"), F("monthly_income","Monthly income (Rs)","number"), F("in_epfo_esic_nps","Member of EPFO / ESIC / NPS?","select",YN)],
   docs=["Aadhaar card","Bank passbook / Jan Dhan"]),
 41: dict(groups=["id","addr","cat"], channel="Taluk/hospital CMCHIS kiosk / e-Sevai",
   extra=[F("family_members","Family members (count)","number"), F("ration_card_type","Ration card type","select",["PHH","PHH-AAY","Other"]),
          F("income_certificate_no","Income certificate no.",required=False)],
   docs=["Ration card","Aadhaar","Income certificate (VAO)","Passport photos"]),
 42: dict(groups=["id","addr","cat","bank"], channel="Ration shop camp / e-Sevai (verify with TN Govt. notices - scheme is being revised)",
   extra=[F("is_family_head","Woman is head of the family?","select",YN), F("govt_employee_in_family","Govt. employee / taxpayer in family?","select",YN),
          F("electricity_consumer_no","EB consumer number",required=False)],
   docs=["Smart ration card","Aadhaar","Bank passbook (Aadhaar-seeded)"]),
 43: dict(groups=["id","addr","bank"], channel="College (via Pudhumai Penn portal)",
   extra=[F("college_name","College name"), F("course","Course"), F("year_of_study","Year of study"),
          F("emis_number","EMIS number"), F("school_name","Govt. school studied (class 6-12)")],
   docs=["Aadhaar","Bank passbook","Bonafide certificate","School TC / EMIS record"]),
 44: dict(groups=["id","addr"], channel="Free travel pass - bus depot / TNSTC office (verify current rules)",
   extra=[F("residency_proof","Residency proof type","select",["Aadhaar","Ration card","Voter ID"]), F("preferred_route","Usual route",required=False)],
   docs=["Aadhaar card","Passport photo"]),
 45: dict(groups=["id","addr","bank","lmp"], channel="PHC / Village Health Nurse (PICME registration)",
   extra=[F("picme_id","PICME ID",required=False), F("birth_order","Which child (1 or 2)","select",["1","2"]),
          F("govt_or_private_employee","Govt./private employee?","select",YN)],
   docs=["Aadhaar","Bank passbook","Ration card","Pregnancy registration (RCH)"]),
 46: dict(groups=["id","addr","cat","bank"], channel="District Social Welfare Office / e-Sevai",
   extra=[F("groom_name","Groom name"), F("groom_dob","Groom date of birth","date"), F("bride_qualification","Bride qualification","select",["Below 10th","10th pass","12th pass","Diploma","Degree"]),
          F("marriage_date","Proposed marriage date","date"), F("marriage_invitation_attached","Invitation attached?","select",YN)],
   docs=["Age proof of bride & groom","Income certificate","Community certificate","Marriage invitation","Education certificate"]),
 47: dict(groups=["id","addr","land"], channel="TNAU / District Agriculture Dept. (verify current notification)",
   extra=[F("education","Education"), F("farming_experience_years","Farming experience (years)","number"), F("has_driving_licence","Driving licence?","select",YN)],
   docs=["Aadhaar","Education certificate","Land record","Community certificate"]),
 48: dict(groups=["id","addr","cat","bank"], channel="Block Veterinary / Animal Husbandry office (verify with current TN notice)",
   extra=[F("vulnerable_category","Category","select",["Destitute widow","Deserted woman","Differently abled","Transgender","Other poor woman"]),
          F("shed_space_available","Space for animal shed?","select",YN), F("animals_requested","Animals requested","select",["5 goats","5 sheep"])],
   docs=["Aadhaar","Ration card","Category proof (widow/deserted/disability certificate)","Passport photo"]),
 49: dict(groups=["id","addr"], channel="Government hospital - issued at delivery (verify current notification)",
   extra=[F("baby_name","Baby name",required=False), F("baby_dob","Baby date of birth","date"), F("hospital_name","Government hospital"), F("birth_registration_no","Birth registration no.",required=False)],
   docs=["Mother's Aadhaar","Discharge summary / birth certificate"], type="automatic_entitlement"),
 50: dict(groups=["id","addr","bank","land"], channel="Block office / Revenue Divisional Officer (verify current rules)",
   extra=[F("age_proof_type","Age proof","select",["Aadhaar","School certificate","Voter ID"]),
          F("other_pension_received","Receiving another pension?","select",YN), F("farming_status","Currently farming?","select",YN)],
   docs=["Aadhaar","Patta / chitta","Age proof","Bank passbook","Passport photo"]),
}

COMMON_DISCLAIMER = ("Application-assist sheet generated from the citizen profile. This is NOT an official "
                     "government form and has not been submitted anywhere. Carry it with the listed documents "
                     "to the channel shown, or use it to complete the official online application.")

SAMPLE_PROFILE = {
    "full_name": "Muthusamy K", "father_or_spouse_name": "Kandasamy", "dob": "1984-06-12", "gender": "Male",
    "mobile": "9876543210", "aadhaar_number": "XXXX-XXXX-1234", "ration_card_number": "TN-33-0012345",
    "address": "12, Mariamman Kovil Street", "village": "Sulur", "block": "Sulur", "district": "Coimbatore",
    "state": "Tamil Nadu", "pincode": "641402", "social_category": "BC", "annual_income": 85000,
    "bank_name": "Indian Bank", "bank_account_number": "XXXXXXXX5521", "ifsc": "IDIB000S123",
    "land_area_acres": 2.5, "survey_number": "112/3A",
}


def slugify(name):
    s = re.sub(r"\(.*?\)", "", name)
    s = re.sub(r"[^A-Za-z0-9]+", "-", s).strip("-").lower()
    return s[:60]


def build_forms():
    with open(CSV_PATH, newline="", encoding="utf-8") as f:
        rows = {int(r["S.No"]): r for r in csv.DictReader(f)}
    forms = []
    for sno, spec in SCHEMES.items():
        row = rows[sno]
        fields, seen = [], set()
        for g in spec["groups"]:
            for fld in GROUPS[g]:
                if fld["key"] not in seen:
                    fields.append(dict(fld)); seen.add(fld["key"])
        for fld in spec["extra"]:
            if fld["key"] not in seen:
                fields.append(dict(fld)); seen.add(fld["key"])
        forms.append({
            "scheme_id": sno,
            "slug": slugify(row["Scheme Name"]),
            "scheme_name": row["Scheme Name"],
            "level": row["Level"],
            "category": row["Category"],
            "application_type": spec.get("type", "application"),
            "apply_channel": spec["channel"],
            "official_url": row["Official Source (find guideline PDF here)"],
            "eligibility_summary": row["Eligibility Summary"],
            "fields": fields,
            "required_documents": spec["docs"],
            "disclaimer": COMMON_DISCLAIMER,
        })
    return forms


def prefill(form, profile):
    values = {}
    for fld in form["fields"]:
        pk = fld.get("profile_key")
        values[fld["key"]] = profile.get(pk, "") if pk else ""
    return values


def make_pdf(form, profile, out_path):
    from reportlab.lib.pagesizes import A4
    from reportlab.lib import colors
    from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
    from reportlab.lib.units import mm
    from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle
    from xml.sax.saxutils import escape

    ss = getSampleStyleSheet()
    small = ParagraphStyle("small", parent=ss["Normal"], fontSize=8, textColor=colors.grey)
    cell = ParagraphStyle("cell", parent=ss["Normal"], fontSize=9.5, leading=12)
    doc = SimpleDocTemplate(out_path, pagesize=A4, leftMargin=16*mm, rightMargin=16*mm, topMargin=14*mm, bottomMargin=14*mm)
    vals = prefill(form, profile)
    el = [Paragraph(escape(form["scheme_name"]), ss["Title"]),
          Paragraph(f"Application-assist form &nbsp;|&nbsp; {escape(form['level'])} &nbsp;|&nbsp; {escape(form['category'])}", small),
          Spacer(1, 4*mm)]
    if form["application_type"] == "automatic_entitlement":
        el += [Paragraph("<b>Note:</b> this scheme has no separate application - benefits are automatic for eligible "
                         "beneficiaries. This sheet records details for verification only.", cell), Spacer(1, 3*mm)]
    data = [[Paragraph("<b>Field</b>", cell), Paragraph("<b>Details</b>", cell)]]
    for fld in form["fields"]:
        v = vals.get(fld["key"], "")
        star = " *" if fld["required"] else ""
        data.append([Paragraph(escape(fld["label"] + star), cell),
                     Paragraph(escape(str(v)) if v != "" else "&nbsp;", cell)])
    t = Table(data, colWidths=[75*mm, 95*mm], repeatRows=1)
    t.setStyle(TableStyle([("GRID", (0, 0), (-1, -1), 0.4, colors.grey), ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#E8EEF7")),
                           ("VALIGN", (0, 0), (-1, -1), "TOP"), ("TOPPADDING", (0, 0), (-1, -1), 5), ("BOTTOMPADDING", (0, 0), (-1, -1), 5)]))
    el += [t, Paragraph("* required. Blank rows must be completed by the applicant.", small), Spacer(1, 5*mm),
           Paragraph("<b>Documents to carry</b>", ss["Heading4"])]
    for d in form["required_documents"]:
        el.append(Paragraph("[&nbsp;&nbsp;] " + escape(d), cell))
    el += [Spacer(1, 4*mm), Paragraph("<b>Where to apply:</b> " + escape(form["apply_channel"]), cell),
           Paragraph("<b>Official page:</b> " + escape(form["official_url"]), cell), Spacer(1, 8*mm),
           Paragraph("Declaration: I declare that the information above is true to the best of my knowledge.", cell),
           Spacer(1, 12*mm), Paragraph("Signature / thumb impression of applicant: ______________________ &nbsp;&nbsp; Date: __________", cell),
           Spacer(1, 6*mm), Paragraph(escape(form["disclaimer"]), small)]
    doc.build(el)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pdf", action="store_true", help="also create sample prefilled PDFs")
    ap.add_argument("--only", nargs="*", type=int, help="limit PDFs to these S.No values")
    ap.add_argument("--out", default="scheme_forms.json")
    ap.add_argument("--pdf-dir", default="sample_pdfs")
    a = ap.parse_args()

    forms = build_forms()
    with open(a.out, "w", encoding="utf-8") as f:
        json.dump(forms, f, ensure_ascii=False, indent=2)
    print(f"Wrote {len(forms)} form definitions -> {a.out}")

    if a.pdf:
        os.makedirs(a.pdf_dir, exist_ok=True)
        n = 0
        for form in forms:
            if a.only and form["scheme_id"] not in a.only:
                continue
            make_pdf(form, SAMPLE_PROFILE, os.path.join(a.pdf_dir, f"{form['scheme_id']:02d}_{form['slug']}.pdf"))
            n += 1
        print(f"Wrote {n} PDFs -> {a.pdf_dir}/")


if __name__ == "__main__":
    main()
