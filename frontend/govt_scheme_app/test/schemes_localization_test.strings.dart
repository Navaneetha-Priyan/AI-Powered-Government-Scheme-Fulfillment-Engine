part of 'schemes_localization_test.dart';

/// English/Tamil string assertions for the Browse Schemes Phase-1 chrome.
///
/// English keeps every pre-localization literal byte-identical so the
/// existing hardening tests and user-visible copy stay stable. Tamil uses
/// the reviewed natural-Tamil copy from app_ta.arb.
void assertSchemeChromeStrings() {
  group('Scheme UI-chrome strings', () {
    late AppLocalizationsEn en;

    setUp(() {
      en = AppLocalizationsEn();
    });

    test('English keeps every pre-localization literal byte-identical', () {
      expect(en.schemeDiscovery, 'Scheme Discovery');
      expect(en.searchSchemes, 'Search schemes');
      expect(en.category, 'Category');
      expect(en.departmentLabel, 'Department');
      expect(en.status, 'Status');
      expect(en.loadingSchemes, 'Loading schemes...');
      expect(en.noSchemesFound, 'No schemes found');
      expect(
        en.tryDifferentKeywordOrFilter,
        'Try a different keyword or filter.',
      );
      expect(en.loadMore, 'Load more');
      expect(en.filters, 'Filters');
      expect(en.eligibilityStatus, 'Eligibility status');
      expect(en.clear, 'Clear');
      expect(en.apply, 'Apply');
      expect(en.schemeDetails, 'Scheme Details');
      expect(en.loadingSchemeDetails, 'Loading scheme details...');
      expect(
        en.schemeAboutFallback,
        'Information about this scheme is being prepared.',
      );
      expect(en.aboutThisScheme, 'About this scheme');
      expect(en.whoThisIsFor, 'Who this is for');
      expect(en.eligibilityCriteria, 'Eligibility criteria');
      expect(en.documentsYouMayNeed, 'Documents you may need');
      expect(en.whatYouGet, 'What you get');
      expect(en.howToApply, 'How to apply');
      expect(en.department, 'Department');
      expect(en.allIndia, 'All India');
      expect(en.lastUpdated, 'Last updated');
      expect(en.officialLink, 'Official link');
      expect(en.sourceDocument, 'Source document');
      expect(en.checkingEligibility, 'Checking eligibility...');
      expect(en.eligibilityNotCheckedYet, 'Eligibility not checked yet');
      expect(
        en.refreshToEvaluate,
        'Refresh to evaluate this scheme with your current profile.',
      );
      expect(en.checkEligibility, 'Check eligibility');
      expect(en.noEligibilityRulesFound, 'No eligibility rules found');
      expect(
        en.refreshAfterUpdatingProfile,
        'Refresh after updating your profile or documents.',
      );
      expect(en.refreshEligibility, 'Refresh eligibility');
      expect(en.yourEligibility, 'Your eligibility');
      expect(en.applicationReady, 'Application ready');
      expect(en.actionNeeded, 'Action needed');
      expect(en.whyThisMayBeUseful, 'Why this may be useful for you');
      expect(
        en.checkBackAfterUpdating,
        'Check back after updating your profile or documents.',
      );
      expect(en.whatInformationIsMissing, 'What information is missing');
      expect(
        en.nothingMissingProfileCovers,
        'Nothing missing — your profile covers this scheme.',
      );
      expect(
        en.noDocumentsListedForScheme,
        'No documents are listed for this scheme.',
      );
    });
    test('administrative display values keep English and localize Tamil', () {
      expect(localizedAdministrativeValue('Agriculture', 'en'), 'Agriculture');
      expect(localizedAdministrativeValue('Women & Child', 'en'), 'Women & Child');
      expect(localizedAdministrativeValue('Food & Nutrition', 'en'), 'Food & Nutrition');
      expect(localizedAdministrativeValue('Government of India', 'en'), 'Government of India');
      expect(localizedAdministrativeValue('Government of Tamil Nadu', 'en'), 'Government of Tamil Nadu');
      expect(localizedAdministrativeValue('Tamil Nadu', 'en'), 'Tamil Nadu');
      expect(localizedAdministrativeValue('All India', 'en'), 'All India');
      expect(localizedAdministrativeValue('Agriculture', 'ta'), 'வேளாண்மை');
      expect(localizedAdministrativeValue('Women & Child', 'ta'), 'பெண்கள் மற்றும் குழந்தைகள்');
      expect(localizedAdministrativeValue('Food & Nutrition', 'ta'), 'உணவு மற்றும் ஊட்டச்சத்து');
      expect(localizedAdministrativeValue('Government of India', 'ta'), 'இந்திய அரசு');
      expect(localizedAdministrativeValue('Government of Tamil Nadu', 'ta'), 'தமிழ்நாடு அரசு');
      expect(localizedAdministrativeValue('Tamil Nadu', 'ta'), 'தமிழ்நாடு');
      expect(localizedAdministrativeValue('All India', 'ta'), 'இந்தியா முழுவதும்');
    });
  });
}
