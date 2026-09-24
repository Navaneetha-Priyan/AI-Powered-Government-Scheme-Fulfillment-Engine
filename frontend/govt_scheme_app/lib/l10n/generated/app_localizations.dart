import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AI-Powered Government Scheme Fulfillment Engine'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @serviceVersion.
  ///
  /// In en, this message translates to:
  /// **'Service version'**
  String get serviceVersion;

  /// No description provided for @serviceStatus.
  ///
  /// In en, this message translates to:
  /// **'Service status'**
  String get serviceStatus;

  /// No description provided for @environment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get environment;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get signedInAs;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @statusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get statusUnavailable;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get languageTamil;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @loadingInformation.
  ///
  /// In en, this message translates to:
  /// **'Loading your information...'**
  String get loadingInformation;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @voiceAssistant.
  ///
  /// In en, this message translates to:
  /// **'Voice Assistant'**
  String get voiceAssistant;

  /// No description provided for @voiceAssistantTooltip.
  ///
  /// In en, this message translates to:
  /// **'Ask about schemes using your voice'**
  String get voiceAssistantTooltip;

  /// No description provided for @helloUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloUser(String name);

  /// No description provided for @profileCompletionPercent.
  ///
  /// In en, this message translates to:
  /// **'Profile {percent}% complete'**
  String profileCompletionPercent(int percent);

  /// No description provided for @completeYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete Your Profile'**
  String get completeYourProfile;

  /// No description provided for @uploadDocumentsCta.
  ///
  /// In en, this message translates to:
  /// **'Upload your documents to unlock scheme recommendations.'**
  String get uploadDocumentsCta;

  /// No description provided for @whatWouldYouLikeToDo.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do?'**
  String get whatWouldYouLikeToDo;

  /// No description provided for @checkMyEligibility.
  ///
  /// In en, this message translates to:
  /// **'Check My Eligibility'**
  String get checkMyEligibility;

  /// No description provided for @aiSchemeRecommendations.
  ///
  /// In en, this message translates to:
  /// **'AI-powered scheme recommendations for you'**
  String get aiSchemeRecommendations;

  /// No description provided for @myDocuments.
  ///
  /// In en, this message translates to:
  /// **'My Documents'**
  String get myDocuments;

  /// No description provided for @documentsLinked.
  ///
  /// In en, this message translates to:
  /// **'{count} documents linked'**
  String documentsLinked(int count);

  /// No description provided for @browseSchemes.
  ///
  /// In en, this message translates to:
  /// **'Browse Schemes'**
  String get browseSchemes;

  /// No description provided for @exploreSchemes.
  ///
  /// In en, this message translates to:
  /// **'Explore all available government schemes'**
  String get exploreSchemes;

  /// No description provided for @documentSummary.
  ///
  /// In en, this message translates to:
  /// **'Document Summary'**
  String get documentSummary;

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statTotal;

  /// No description provided for @statVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get statVerified;

  /// No description provided for @statPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statPending;

  /// No description provided for @buildMyProfile.
  ///
  /// In en, this message translates to:
  /// **'Build My Profile'**
  String get buildMyProfile;

  /// No description provided for @uploadOnce.
  ///
  /// In en, this message translates to:
  /// **'Upload once. We do the paperwork.'**
  String get uploadOnce;

  /// No description provided for @addDocumentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Add the documents you have. You can safely complete the rest later.'**
  String get addDocumentsDescription;

  /// No description provided for @gettingDocumentChecklist.
  ///
  /// In en, this message translates to:
  /// **'Getting your document checklist...'**
  String get gettingDocumentChecklist;

  /// No description provided for @identity.
  ///
  /// In en, this message translates to:
  /// **'IDENTITY'**
  String get identity;

  /// No description provided for @financial.
  ///
  /// In en, this message translates to:
  /// **'FINANCIAL'**
  String get financial;

  /// No description provided for @social.
  ///
  /// In en, this message translates to:
  /// **'SOCIAL'**
  String get social;

  /// No description provided for @agriculture.
  ///
  /// In en, this message translates to:
  /// **'AGRICULTURE'**
  String get agriculture;

  /// No description provided for @specialCategory.
  ///
  /// In en, this message translates to:
  /// **'SPECIAL CATEGORY'**
  String get specialCategory;

  /// No description provided for @banking.
  ///
  /// In en, this message translates to:
  /// **'BANKING'**
  String get banking;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'EDUCATION'**
  String get education;

  /// No description provided for @aadhaarCard.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Card'**
  String get aadhaarCard;

  /// No description provided for @smartRationCard.
  ///
  /// In en, this message translates to:
  /// **'Smart Ration Card'**
  String get smartRationCard;

  /// No description provided for @incomeCertificate.
  ///
  /// In en, this message translates to:
  /// **'Income Certificate'**
  String get incomeCertificate;

  /// No description provided for @communityCertificate.
  ///
  /// In en, this message translates to:
  /// **'Community Certificate'**
  String get communityCertificate;

  /// No description provided for @landRecord.
  ///
  /// In en, this message translates to:
  /// **'Land Record'**
  String get landRecord;

  /// No description provided for @farmerId.
  ///
  /// In en, this message translates to:
  /// **'Farmer ID'**
  String get farmerId;

  /// No description provided for @disabilityCertificate.
  ///
  /// In en, this message translates to:
  /// **'Disability Certificate'**
  String get disabilityCertificate;

  /// No description provided for @bankPassbook.
  ///
  /// In en, this message translates to:
  /// **'Bank Passbook'**
  String get bankPassbook;

  /// No description provided for @educationCertificate.
  ///
  /// In en, this message translates to:
  /// **'Education Certificate'**
  String get educationCertificate;

  /// No description provided for @aadhaarCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity and basic details'**
  String get aadhaarCardDescription;

  /// No description provided for @smartRationCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Household and family information'**
  String get smartRationCardDescription;

  /// No description provided for @incomeCertificateDescription.
  ///
  /// In en, this message translates to:
  /// **'Used to determine income-based eligibility'**
  String get incomeCertificateDescription;

  /// No description provided for @communityCertificateDescription.
  ///
  /// In en, this message translates to:
  /// **'Used for community-specific schemes'**
  String get communityCertificateDescription;

  /// No description provided for @landRecordDescription.
  ///
  /// In en, this message translates to:
  /// **'Used for farmer and agricultural schemes'**
  String get landRecordDescription;

  /// No description provided for @farmerIdDescription.
  ///
  /// In en, this message translates to:
  /// **'Used for agricultural benefits'**
  String get farmerIdDescription;

  /// No description provided for @disabilityCertificateDescription.
  ///
  /// In en, this message translates to:
  /// **'For applicable support schemes'**
  String get disabilityCertificateDescription;

  /// No description provided for @bankPassbookDescription.
  ///
  /// In en, this message translates to:
  /// **'Saved with masked account details'**
  String get bankPassbookDescription;

  /// No description provided for @educationCertificateDescription.
  ///
  /// In en, this message translates to:
  /// **'For education and employment schemes'**
  String get educationCertificateDescription;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploading;

  /// No description provided for @processed.
  ///
  /// In en, this message translates to:
  /// **'Processed'**
  String get processed;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @needsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs Review'**
  String get needsReview;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @fieldsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} fields found'**
  String fieldsFound(int count);

  /// No description provided for @documentUploaded.
  ///
  /// In en, this message translates to:
  /// **'{name} uploaded successfully.'**
  String documentUploaded(String name);

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Check your connection and try again.'**
  String get uploadFailed;

  /// No description provided for @processDocumentsBuildProfile.
  ///
  /// In en, this message translates to:
  /// **'Process Documents & Build My Profile'**
  String get processDocumentsBuildProfile;

  /// No description provided for @documentsPrivacyDescription.
  ///
  /// In en, this message translates to:
  /// **'Your documents are used only to build your profile and find relevant government schemes.'**
  String get documentsPrivacyDescription;

  /// No description provided for @uploadDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload {name}'**
  String uploadDocumentTitle(String name);

  /// No description provided for @chooseUploadSourceDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to add this document.'**
  String get chooseUploadSourceDescription;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @takePhotoDescription.
  ///
  /// In en, this message translates to:
  /// **'Use your camera to capture this document'**
  String get takePhotoDescription;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @chooseFromGalleryDescription.
  ///
  /// In en, this message translates to:
  /// **'Select a photo from your phone'**
  String get chooseFromGalleryDescription;

  /// No description provided for @chooseDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose Document'**
  String get chooseDocument;

  /// No description provided for @chooseDocumentDescription.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG, JPEG, or PNG file'**
  String get chooseDocumentDescription;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @readyToUpload.
  ///
  /// In en, this message translates to:
  /// **'Ready to upload'**
  String get readyToUpload;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @uploadNow.
  ///
  /// In en, this message translates to:
  /// **'Upload Now'**
  String get uploadNow;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @loadingYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Loading your profile...'**
  String get loadingYourProfile;

  /// No description provided for @couldNotLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile.'**
  String get couldNotLoadProfile;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @lastSignIn.
  ///
  /// In en, this message translates to:
  /// **'Last sign in: {time}'**
  String lastSignIn(String time);

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @documentDrivenProfile.
  ///
  /// In en, this message translates to:
  /// **'Document-Driven Profile'**
  String get documentDrivenProfile;

  /// No description provided for @documentDrivenProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Your income, community, land, and eligibility details are automatically extracted from your uploaded documents.'**
  String get documentDrivenProfileDescription;

  /// No description provided for @manageDocuments.
  ///
  /// In en, this message translates to:
  /// **'Manage Documents'**
  String get manageDocuments;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @genderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get genderPreferNotToSay;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @stateTamilNadu.
  ///
  /// In en, this message translates to:
  /// **'Tamil Nadu'**
  String get stateTamilNadu;

  /// No description provided for @districtVirudhunagar.
  ///
  /// In en, this message translates to:
  /// **'Virudhunagar'**
  String get districtVirudhunagar;

  /// No description provided for @village.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get village;

  /// No description provided for @pincode.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get pincode;

  /// No description provided for @extractedFromDocuments.
  ///
  /// In en, this message translates to:
  /// **'Extracted from Documents'**
  String get extractedFromDocuments;

  /// No description provided for @fatherName.
  ///
  /// In en, this message translates to:
  /// **'Father Name'**
  String get fatherName;

  /// No description provided for @motherName.
  ///
  /// In en, this message translates to:
  /// **'Mother Name'**
  String get motherName;

  /// No description provided for @occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get occupation;

  /// No description provided for @educationLabel.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get educationLabel;

  /// No description provided for @annualIncome.
  ///
  /// In en, this message translates to:
  /// **'Annual Income'**
  String get annualIncome;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @farmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmer;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @accountStatus.
  ///
  /// In en, this message translates to:
  /// **'Account Status'**
  String get accountStatus;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get accountActive;

  /// No description provided for @accountInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get accountInactive;

  /// No description provided for @preferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Preferred Language'**
  String get preferredLanguage;

  /// No description provided for @languageEnglishName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglishName;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member Since'**
  String get memberSince;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @schemeDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Scheme Discovery'**
  String get schemeDiscovery;

  /// No description provided for @searchSchemes.
  ///
  /// In en, this message translates to:
  /// **'Search schemes'**
  String get searchSchemes;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @departmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get departmentLabel;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @eligibilityStatus.
  ///
  /// In en, this message translates to:
  /// **'Eligibility status'**
  String get eligibilityStatus;

  /// No description provided for @loadingSchemes.
  ///
  /// In en, this message translates to:
  /// **'Loading schemes...'**
  String get loadingSchemes;

  /// No description provided for @noSchemesFound.
  ///
  /// In en, this message translates to:
  /// **'No schemes found'**
  String get noSchemesFound;

  /// No description provided for @tryDifferentKeywordOrFilter.
  ///
  /// In en, this message translates to:
  /// **'Try a different keyword or filter.'**
  String get tryDifferentKeywordOrFilter;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @schemeDetails.
  ///
  /// In en, this message translates to:
  /// **'Scheme Details'**
  String get schemeDetails;

  /// No description provided for @loadingSchemeDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading scheme details...'**
  String get loadingSchemeDetails;

  /// No description provided for @schemeAboutFallback.
  ///
  /// In en, this message translates to:
  /// **'Information about this scheme is being prepared.'**
  String get schemeAboutFallback;

  /// No description provided for @aboutThisScheme.
  ///
  /// In en, this message translates to:
  /// **'About this scheme'**
  String get aboutThisScheme;

  /// No description provided for @whoThisIsFor.
  ///
  /// In en, this message translates to:
  /// **'Who this is for'**
  String get whoThisIsFor;

  /// No description provided for @eligibilityCriteria.
  ///
  /// In en, this message translates to:
  /// **'Eligibility criteria'**
  String get eligibilityCriteria;

  /// No description provided for @documentsYouMayNeed.
  ///
  /// In en, this message translates to:
  /// **'Documents you may need'**
  String get documentsYouMayNeed;

  /// No description provided for @whatYouGet.
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get whatYouGet;

  /// No description provided for @howToApply.
  ///
  /// In en, this message translates to:
  /// **'How to apply'**
  String get howToApply;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @allIndia.
  ///
  /// In en, this message translates to:
  /// **'All India'**
  String get allIndia;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @officialLink.
  ///
  /// In en, this message translates to:
  /// **'Official link'**
  String get officialLink;

  /// No description provided for @sourceDocument.
  ///
  /// In en, this message translates to:
  /// **'Source document'**
  String get sourceDocument;

  /// No description provided for @checkingEligibility.
  ///
  /// In en, this message translates to:
  /// **'Checking eligibility...'**
  String get checkingEligibility;

  /// No description provided for @eligibilityNotCheckedYet.
  ///
  /// In en, this message translates to:
  /// **'Eligibility not checked yet'**
  String get eligibilityNotCheckedYet;

  /// No description provided for @refreshToEvaluate.
  ///
  /// In en, this message translates to:
  /// **'Refresh to evaluate this scheme with your current profile.'**
  String get refreshToEvaluate;

  /// No description provided for @checkEligibility.
  ///
  /// In en, this message translates to:
  /// **'Check eligibility'**
  String get checkEligibility;

  /// No description provided for @noEligibilityRulesFound.
  ///
  /// In en, this message translates to:
  /// **'No eligibility rules found'**
  String get noEligibilityRulesFound;

  /// No description provided for @refreshAfterUpdatingProfile.
  ///
  /// In en, this message translates to:
  /// **'Refresh after updating your profile or documents.'**
  String get refreshAfterUpdatingProfile;

  /// No description provided for @refreshEligibility.
  ///
  /// In en, this message translates to:
  /// **'Refresh eligibility'**
  String get refreshEligibility;

  /// No description provided for @yourEligibility.
  ///
  /// In en, this message translates to:
  /// **'Your eligibility'**
  String get yourEligibility;

  /// No description provided for @applicationReady.
  ///
  /// In en, this message translates to:
  /// **'Application ready'**
  String get applicationReady;

  /// No description provided for @actionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get actionNeeded;

  /// No description provided for @whyThisMayBeUseful.
  ///
  /// In en, this message translates to:
  /// **'Why this may be useful for you'**
  String get whyThisMayBeUseful;

  /// No description provided for @checkBackAfterUpdating.
  ///
  /// In en, this message translates to:
  /// **'Check back after updating your profile or documents.'**
  String get checkBackAfterUpdating;

  /// No description provided for @whatInformationIsMissing.
  ///
  /// In en, this message translates to:
  /// **'What information is missing'**
  String get whatInformationIsMissing;

  /// No description provided for @nothingMissingProfileCovers.
  ///
  /// In en, this message translates to:
  /// **'Nothing missing — your profile covers this scheme.'**
  String get nothingMissingProfileCovers;

  /// No description provided for @noDocumentsListedForScheme.
  ///
  /// In en, this message translates to:
  /// **'No documents are listed for this scheme.'**
  String get noDocumentsListedForScheme;

  /// No description provided for @recommendedSchemes.
  ///
  /// In en, this message translates to:
  /// **'Recommended Schemes'**
  String get recommendedSchemes;

  /// No description provided for @recommendationHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get recommendationHistory;

  /// No description provided for @yourRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Your Recommendations'**
  String get yourRecommendations;

  /// No description provided for @eligibleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} eligible'**
  String eligibleCount(int count);

  /// No description provided for @generatedOn.
  ///
  /// In en, this message translates to:
  /// **'Generated {date}'**
  String generatedOn(String date);

  /// No description provided for @benefitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Benefits:'**
  String get benefitsLabel;

  /// No description provided for @moreInformationNeededLabel.
  ///
  /// In en, this message translates to:
  /// **'More information needed:'**
  String get moreInformationNeededLabel;

  /// No description provided for @viewScheme.
  ///
  /// In en, this message translates to:
  /// **'View Scheme'**
  String get viewScheme;

  /// No description provided for @highlyRecommended.
  ///
  /// In en, this message translates to:
  /// **'Highly Recommended'**
  String get highlyRecommended;

  /// No description provided for @noRecommendationsYet.
  ///
  /// In en, this message translates to:
  /// **'No recommendations yet'**
  String get noRecommendationsYet;

  /// No description provided for @noEligibleSchemes.
  ///
  /// In en, this message translates to:
  /// **'No eligible schemes found'**
  String get noEligibleSchemes;

  /// No description provided for @generateRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Generate Recommendations'**
  String get generateRecommendations;

  /// No description provided for @findingBestSchemes.
  ///
  /// In en, this message translates to:
  /// **'Finding the best schemes for you...'**
  String get findingBestSchemes;

  /// No description provided for @recommendationsRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Recommendations refreshed.'**
  String get recommendationsRefreshed;

  /// No description provided for @uploadMoreDocuments.
  ///
  /// In en, this message translates to:
  /// **'Upload more documents or update your profile and try again.'**
  String get uploadMoreDocuments;

  /// No description provided for @generateRecommendationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Generate AI-powered scheme recommendations based on your profile.'**
  String get generateRecommendationsDescription;

  /// No description provided for @recommendationDetail.
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get recommendationDetail;

  /// No description provided for @loadingRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Loading recommendation...'**
  String get loadingRecommendation;

  /// No description provided for @recommendationHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommendation History'**
  String get recommendationHistoryTitle;

  /// No description provided for @loadingRecommendationHistory.
  ///
  /// In en, this message translates to:
  /// **'Loading history...'**
  String get loadingRecommendationHistory;

  /// No description provided for @noRecommendationHistory.
  ///
  /// In en, this message translates to:
  /// **'No recommendation history yet'**
  String get noRecommendationHistory;

  /// No description provided for @generateRecommendationsHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Generate recommendations to see them here.'**
  String get generateRecommendationsHistoryHint;

  /// No description provided for @historyEligibilitySummary.
  ///
  /// In en, this message translates to:
  /// **'{eligible} eligible of {total} candidates • {status}'**
  String historyEligibilitySummary(int eligible, int total, String status);

  /// No description provided for @documentsAndEvidence.
  ///
  /// In en, this message translates to:
  /// **'Documents & evidence'**
  String get documentsAndEvidence;

  /// No description provided for @stillNeeded.
  ///
  /// In en, this message translates to:
  /// **'Still needed'**
  String get stillNeeded;

  /// No description provided for @nextSteps.
  ///
  /// In en, this message translates to:
  /// **'Next steps'**
  String get nextSteps;

  /// No description provided for @profileReadyForScheme.
  ///
  /// In en, this message translates to:
  /// **'Your profile is ready. You can apply for this scheme.'**
  String get profileReadyForScheme;

  /// No description provided for @completeProfileForScheme.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile and add the missing documents to improve eligibility.'**
  String get completeProfileForScheme;

  /// No description provided for @viewSchemeDetails.
  ///
  /// In en, this message translates to:
  /// **'View scheme details'**
  String get viewSchemeDetails;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload document'**
  String get uploadDocument;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
