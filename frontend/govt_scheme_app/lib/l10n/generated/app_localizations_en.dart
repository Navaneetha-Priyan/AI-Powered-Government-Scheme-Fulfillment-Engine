// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AI-Powered Government Scheme Fulfillment Engine';

  @override
  String get settings => 'Settings';

  @override
  String get appSettings => 'App Settings';

  @override
  String get appVersion => 'App version';

  @override
  String get serviceVersion => 'Service version';

  @override
  String get serviceStatus => 'Service status';

  @override
  String get environment => 'Environment';

  @override
  String get signedInAs => 'Signed in as';

  @override
  String get darkTheme => 'Dark theme';

  @override
  String get language => 'Language';

  @override
  String get home => 'Home';

  @override
  String get documents => 'Documents';

  @override
  String get profile => 'Profile';

  @override
  String get signOut => 'Sign Out';

  @override
  String get unknown => 'Unknown';

  @override
  String get statusUnavailable => 'Unavailable';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get refresh => 'Refresh';

  @override
  String get loadingInformation => 'Loading your information...';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get voiceAssistant => 'Voice Assistant';

  @override
  String get voiceAssistantTooltip => 'Ask about schemes using your voice';

  @override
  String helloUser(String name) {
    return 'Hello, $name';
  }

  @override
  String profileCompletionPercent(int percent) {
    return 'Profile $percent% complete';
  }

  @override
  String get completeYourProfile => 'Complete Your Profile';

  @override
  String get uploadDocumentsCta =>
      'Upload your documents to unlock scheme recommendations.';

  @override
  String get whatWouldYouLikeToDo => 'What would you like to do?';

  @override
  String get checkMyEligibility => 'Check My Eligibility';

  @override
  String get aiSchemeRecommendations =>
      'AI-powered scheme recommendations for you';

  @override
  String get myDocuments => 'My Documents';

  @override
  String documentsLinked(int count) {
    return '$count documents linked';
  }

  @override
  String get browseSchemes => 'Browse Schemes';

  @override
  String get exploreSchemes => 'Explore all available government schemes';

  @override
  String get documentSummary => 'Document Summary';

  @override
  String get statTotal => 'Total';

  @override
  String get statVerified => 'Verified';

  @override
  String get statPending => 'Pending';

  @override
  String get buildMyProfile => 'Build My Profile';

  @override
  String get uploadOnce => 'Upload once. We do the paperwork.';

  @override
  String get addDocumentsDescription =>
      'Add the documents you have. You can safely complete the rest later.';

  @override
  String get gettingDocumentChecklist => 'Getting your document checklist...';

  @override
  String get identity => 'IDENTITY';

  @override
  String get financial => 'FINANCIAL';

  @override
  String get social => 'SOCIAL';

  @override
  String get agriculture => 'AGRICULTURE';

  @override
  String get specialCategory => 'SPECIAL CATEGORY';

  @override
  String get banking => 'BANKING';

  @override
  String get education => 'EDUCATION';

  @override
  String get aadhaarCard => 'Aadhaar Card';

  @override
  String get smartRationCard => 'Smart Ration Card';

  @override
  String get incomeCertificate => 'Income Certificate';

  @override
  String get communityCertificate => 'Community Certificate';

  @override
  String get landRecord => 'Land Record';

  @override
  String get farmerId => 'Farmer ID';

  @override
  String get disabilityCertificate => 'Disability Certificate';

  @override
  String get bankPassbook => 'Bank Passbook';

  @override
  String get educationCertificate => 'Education Certificate';

  @override
  String get aadhaarCardDescription => 'Verify your identity and basic details';

  @override
  String get smartRationCardDescription => 'Household and family information';

  @override
  String get incomeCertificateDescription =>
      'Used to determine income-based eligibility';

  @override
  String get communityCertificateDescription =>
      'Used for community-specific schemes';

  @override
  String get landRecordDescription =>
      'Used for farmer and agricultural schemes';

  @override
  String get farmerIdDescription => 'Used for agricultural benefits';

  @override
  String get disabilityCertificateDescription =>
      'For applicable support schemes';

  @override
  String get bankPassbookDescription => 'Saved with masked account details';

  @override
  String get educationCertificateDescription =>
      'For education and employment schemes';

  @override
  String get required => 'Required';

  @override
  String get optional => 'Optional';

  @override
  String get upload => 'Upload';

  @override
  String get replace => 'Replace';

  @override
  String get uploading => 'Uploading...';

  @override
  String get processed => 'Processed';

  @override
  String get processing => 'Processing';

  @override
  String get needsReview => 'Needs Review';

  @override
  String get failed => 'Failed';

  @override
  String get uploaded => 'Uploaded';

  @override
  String fieldsFound(int count) {
    return '$count fields found';
  }

  @override
  String documentUploaded(String name) {
    return '$name uploaded successfully.';
  }

  @override
  String get uploadFailed =>
      'Upload failed. Check your connection and try again.';

  @override
  String get processDocumentsBuildProfile =>
      'Process Documents & Build My Profile';

  @override
  String get documentsPrivacyDescription =>
      'Your documents are used only to build your profile and find relevant government schemes.';

  @override
  String uploadDocumentTitle(String name) {
    return 'Upload $name';
  }

  @override
  String get chooseUploadSourceDescription =>
      'Choose how you want to add this document.';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get takePhotoDescription => 'Use your camera to capture this document';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get chooseFromGalleryDescription => 'Select a photo from your phone';

  @override
  String get chooseDocument => 'Choose Document';

  @override
  String get chooseDocumentDescription => 'PDF, JPG, JPEG, or PNG file';

  @override
  String get cancel => 'Cancel';

  @override
  String get readyToUpload => 'Ready to upload';

  @override
  String get file => 'File';

  @override
  String get size => 'Size';

  @override
  String get type => 'Type';

  @override
  String get uploadNow => 'Upload Now';

  @override
  String get myProfile => 'My Profile';

  @override
  String get loadingYourProfile => 'Loading your profile...';

  @override
  String get couldNotLoadProfile => 'Could not load your profile.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String lastSignIn(String time) {
    return 'Last sign in: $time';
  }

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get documentDrivenProfile => 'Document-Driven Profile';

  @override
  String get documentDrivenProfileDescription =>
      'Your income, community, land, and eligibility details are automatically extracted from your uploaded documents.';

  @override
  String get manageDocuments => 'Manage Documents';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get phone => 'Phone';

  @override
  String get gender => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get genderPreferNotToSay => 'Prefer not to say';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get district => 'District';

  @override
  String get state => 'State';

  @override
  String get stateTamilNadu => 'Tamil Nadu';

  @override
  String get districtVirudhunagar => 'Virudhunagar';

  @override
  String get village => 'Village';

  @override
  String get pincode => 'Pincode';

  @override
  String get extractedFromDocuments => 'Extracted from Documents';

  @override
  String get fatherName => 'Father Name';

  @override
  String get motherName => 'Mother Name';

  @override
  String get occupation => 'Occupation';

  @override
  String get educationLabel => 'Education';

  @override
  String get annualIncome => 'Annual Income';

  @override
  String get community => 'Community';

  @override
  String get farmer => 'Farmer';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get accountStatus => 'Account Status';

  @override
  String get account => 'Account';

  @override
  String get accountActive => 'Active';

  @override
  String get accountInactive => 'Inactive';

  @override
  String get preferredLanguage => 'Preferred Language';

  @override
  String get languageEnglishName => 'English';

  @override
  String get memberSince => 'Member Since';

  @override
  String get notAvailable => 'Not available';

  @override
  String get schemeDiscovery => 'Scheme Discovery';

  @override
  String get searchSchemes => 'Search schemes';

  @override
  String get category => 'Category';

  @override
  String get departmentLabel => 'Department';

  @override
  String get status => 'Status';

  @override
  String get eligibilityStatus => 'Eligibility status';

  @override
  String get loadingSchemes => 'Loading schemes...';

  @override
  String get noSchemesFound => 'No schemes found';

  @override
  String get tryDifferentKeywordOrFilter =>
      'Try a different keyword or filter.';

  @override
  String get loadMore => 'Load more';

  @override
  String get filters => 'Filters';

  @override
  String get clear => 'Clear';

  @override
  String get apply => 'Apply';

  @override
  String get schemeDetails => 'Scheme Details';

  @override
  String get loadingSchemeDetails => 'Loading scheme details...';

  @override
  String get schemeAboutFallback =>
      'Information about this scheme is being prepared.';

  @override
  String get aboutThisScheme => 'About this scheme';

  @override
  String get whoThisIsFor => 'Who this is for';

  @override
  String get eligibilityCriteria => 'Eligibility criteria';

  @override
  String get documentsYouMayNeed => 'Documents you may need';

  @override
  String get whatYouGet => 'What you get';

  @override
  String get howToApply => 'How to apply';

  @override
  String get department => 'Department';

  @override
  String get allIndia => 'All India';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get officialLink => 'Official link';

  @override
  String get sourceDocument => 'Source document';

  @override
  String get checkingEligibility => 'Checking eligibility...';

  @override
  String get eligibilityNotCheckedYet => 'Eligibility not checked yet';

  @override
  String get refreshToEvaluate =>
      'Refresh to evaluate this scheme with your current profile.';

  @override
  String get checkEligibility => 'Check eligibility';

  @override
  String get noEligibilityRulesFound => 'No eligibility rules found';

  @override
  String get refreshAfterUpdatingProfile =>
      'Refresh after updating your profile or documents.';

  @override
  String get refreshEligibility => 'Refresh eligibility';

  @override
  String get yourEligibility => 'Your eligibility';

  @override
  String get applicationReady => 'Application ready';

  @override
  String get actionNeeded => 'Action needed';

  @override
  String get whyThisMayBeUseful => 'Why this may be useful for you';

  @override
  String get checkBackAfterUpdating =>
      'Check back after updating your profile or documents.';

  @override
  String get whatInformationIsMissing => 'What information is missing';

  @override
  String get nothingMissingProfileCovers =>
      'Nothing missing — your profile covers this scheme.';

  @override
  String get noDocumentsListedForScheme =>
      'No documents are listed for this scheme.';

  @override
  String get recommendedSchemes => 'Recommended Schemes';

  @override
  String get recommendationHistory => 'History';

  @override
  String get yourRecommendations => 'Your Recommendations';

  @override
  String eligibleCount(int count) {
    return '$count eligible';
  }

  @override
  String generatedOn(String date) {
    return 'Generated $date';
  }

  @override
  String get benefitsLabel => 'Benefits:';

  @override
  String get moreInformationNeededLabel => 'More information needed:';

  @override
  String get viewScheme => 'View Scheme';

  @override
  String get highlyRecommended => 'Highly Recommended';

  @override
  String get noRecommendationsYet => 'No recommendations yet';

  @override
  String get noEligibleSchemes => 'No eligible schemes found';

  @override
  String get generateRecommendations => 'Generate Recommendations';

  @override
  String get findingBestSchemes => 'Finding the best schemes for you...';

  @override
  String get recommendationsRefreshed => 'Recommendations refreshed.';

  @override
  String get uploadMoreDocuments =>
      'Upload more documents or update your profile and try again.';

  @override
  String get generateRecommendationsDescription =>
      'Generate AI-powered scheme recommendations based on your profile.';

  @override
  String get recommendationDetail => 'Recommendation';

  @override
  String get loadingRecommendation => 'Loading recommendation...';

  @override
  String get recommendationHistoryTitle => 'Recommendation History';

  @override
  String get loadingRecommendationHistory => 'Loading history...';

  @override
  String get noRecommendationHistory => 'No recommendation history yet';

  @override
  String get generateRecommendationsHistoryHint =>
      'Generate recommendations to see them here.';

  @override
  String historyEligibilitySummary(int eligible, int total, String status) {
    return '$eligible eligible of $total candidates • $status';
  }

  @override
  String get documentsAndEvidence => 'Documents & evidence';

  @override
  String get stillNeeded => 'Still needed';

  @override
  String get nextSteps => 'Next steps';

  @override
  String get profileReadyForScheme =>
      'Your profile is ready. You can apply for this scheme.';

  @override
  String get completeProfileForScheme =>
      'Complete your profile and add the missing documents to improve eligibility.';

  @override
  String get viewSchemeDetails => 'View scheme details';

  @override
  String get uploadDocument => 'Upload document';
}
