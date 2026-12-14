part of 'schemes_localization_test.dart';

/// Tamil string assertions for the Browse Schemes Phase-1 chrome.
void assertSchemeTamilStrings() {
  test('Tamil uses the reviewed natural-Tamil copy', () {
    final ta = AppLocalizationsTa();
    expect(ta.schemeDiscovery, 'திட்டங்களைக் கண்டறியவும்');
    expect(ta.searchSchemes, 'திட்டங்களைத் தேடுங்கள்');
    expect(ta.category, 'வகை');
    expect(ta.departmentLabel, 'துறை');
    expect(ta.status, 'நிலை');
    expect(ta.loadingSchemes, 'திட்டங்கள் ஏற்றப்படுகின்றன...');
    expect(ta.noSchemesFound, 'திட்டங்கள் எதுவும் கிடைக்கவில்லை');
    expect(
      ta.tryDifferentKeywordOrFilter,
      'வேறு சொல் அல்லது வடிப்பான் கொண்டு முயற்சிக்கவும்.',
    );
    expect(ta.loadMore, 'மேலும் காட்டு');
    expect(ta.filters, 'வடிப்பான்கள்');
    expect(ta.eligibilityStatus, 'தகுதி நிலை');
    expect(ta.clear, 'அழி');
    expect(ta.apply, 'பயன்படுத்து');
    expect(ta.schemeDetails, 'திட்ட விவரங்கள்');
    expect(ta.loadingSchemeDetails, 'திட்ட விவரங்கள் ஏற்றப்படுகின்றன...');
    expect(
      ta.schemeAboutFallback,
      'இந்தத் திட்டம் பற்றிய தகவல் தயாராகி வருகிறது.',
    );
    expect(ta.aboutThisScheme, 'இந்தத் திட்டம் பற்றி');
    expect(ta.whoThisIsFor, 'இது யாருக்கானது');
    expect(ta.eligibilityCriteria, 'தகுதி விதிமுறைகள்');
    expect(ta.documentsYouMayNeed, 'உங்களுக்குத் தேவைப்படக்கூடிய ஆவணங்கள்');
    expect(ta.whatYouGet, 'உங்களுக்குக் கிடைக்கும் பயன்கள்');
    expect(ta.howToApply, 'எப்படி விண்ணப்பிப்பது');
    expect(ta.department, 'துறை');
    expect(ta.allIndia, 'அகில இந்தியா');
    expect(ta.lastUpdated, 'கடைசியாகப் புதுப்பிக்கப்பட்டது');
    expect(ta.officialLink, 'அதிகாரப்பூர்வ இணைப்பு');
    expect(ta.sourceDocument, 'மூல ஆவணம்');
    expect(ta.checkingEligibility, 'தகுதி சரிபார்க்கப்படுகிறது...');
    expect(ta.eligibilityNotCheckedYet, 'தகுதி இன்னும் சரிபார்க்கப்படவில்லை');
    expect(
      ta.refreshToEvaluate,
      'உங்கள் தற்போதைய சுயவிவரத்துடன் இந்தத் திட்டத்தை மதிப்பிடப் புதுப்பிக்கவும்.',
    );
    expect(ta.checkEligibility, 'தகுதியைச் சரிபார்க்கவும்');
    expect(ta.noEligibilityRulesFound, 'தகுதி விதிகள் எதுவும் கிடைக்கவில்லை');
    expect(
      ta.refreshAfterUpdatingProfile,
      'உங்கள் சுயவிவரம் அல்லது ஆவணங்களைப் புதுப்பித்துப் புதுப்பிக்கவும்.',
    );
    expect(ta.refreshEligibility, 'தகுதியைப் புதுப்பிக்கவும்');
    expect(ta.yourEligibility, 'உங்கள் தகுதி');
    expect(ta.applicationReady, 'விண்ணப்பம் தயார்');
    expect(ta.actionNeeded, 'நடவடிக்கை தேவை');
    expect(ta.whyThisMayBeUseful, 'இது உங்களுக்கு ஏன் பயனுள்ளதாக இருக்கும்');
    expect(
      ta.checkBackAfterUpdating,
      'உங்கள் சுயவிவரம் அல்லது ஆவணங்களைப் புதுப்பித்த பிறகு மீண்டும் பார்க்கவும்.',
    );
    expect(ta.whatInformationIsMissing, 'என்ன தகவல் இல்லை');
    expect(
      ta.nothingMissingProfileCovers,
      'எதுவும் குறையில்லை — உங்கள் சுயவிவரம் இந்தத் திட்டத்திற்குப் போதுமானது.',
    );
    expect(
      ta.noDocumentsListedForScheme,
      'இந்தத் திட்டத்திற்கு ஆவணங்கள் எதுவும் பட்டியலிடப்படவில்லை.',
    );
  });
}
