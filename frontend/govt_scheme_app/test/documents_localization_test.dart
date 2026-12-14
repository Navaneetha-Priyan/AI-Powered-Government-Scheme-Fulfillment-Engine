import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations_en.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations_ta.dart';

void main() {
  final en = AppLocalizationsEn();
  final ta = AppLocalizationsTa();

  group('Build My Profile - English', () {
    test('page title, intro and category headings', () {
      expect(en.buildMyProfile, 'Build My Profile');
      expect(en.uploadOnce, 'Upload once. We do the paperwork.');
      expect(
        en.addDocumentsDescription,
        'Add the documents you have. You can safely complete the rest later.',
      );
      expect(en.gettingDocumentChecklist, 'Getting your document checklist...');
      expect(en.identity, 'IDENTITY');
      expect(en.financial, 'FINANCIAL');
      expect(en.social, 'SOCIAL');
      expect(en.agriculture, 'AGRICULTURE');
      expect(en.specialCategory, 'SPECIAL CATEGORY');
      expect(en.banking, 'BANKING');
      expect(en.education, 'EDUCATION');
    });

    test('document names and descriptions', () {
      expect(en.aadhaarCard, 'Aadhaar Card');
      expect(en.smartRationCard, 'Smart Ration Card');
      expect(en.incomeCertificate, 'Income Certificate');
      expect(en.communityCertificate, 'Community Certificate');
      expect(en.landRecord, 'Land Record');
      expect(en.farmerId, 'Farmer ID');
      expect(en.disabilityCertificate, 'Disability Certificate');
      expect(en.bankPassbook, 'Bank Passbook');
      expect(en.educationCertificate, 'Education Certificate');

      expect(en.aadhaarCardDescription, 'Verify your identity and basic details');
      expect(en.smartRationCardDescription, 'Household and family information');
      expect(
        en.incomeCertificateDescription,
        'Used to determine income-based eligibility',
      );
      expect(
        en.communityCertificateDescription,
        'Used for community-specific schemes',
      );
      expect(
        en.landRecordDescription,
        'Used for farmer and agricultural schemes',
      );
      expect(en.farmerIdDescription, 'Used for agricultural benefits');
      expect(
        en.disabilityCertificateDescription,
        'For applicable support schemes',
      );
      expect(en.bankPassbookDescription, 'Saved with masked account details');
      expect(
        en.educationCertificateDescription,
        'For education and employment schemes',
      );
    });

    test('statuses, actions and dynamic counts', () {
      expect(en.required, 'Required');
      expect(en.optional, 'Optional');
      expect(en.upload, 'Upload');
      expect(en.replace, 'Replace');
      expect(en.uploading, 'Uploading...');
      expect(en.statVerified, 'Verified');
      expect(en.processed, 'Processed');
      expect(en.processing, 'Processing');
      expect(en.needsReview, 'Needs Review');
      expect(en.failed, 'Failed');
      expect(en.uploaded, 'Uploaded');
      expect(en.fieldsFound(5), '5 fields found');
      expect(en.fieldsFound(1), '1 fields found');
      expect(
        en.documentUploaded('Aadhaar Card'),
        'Aadhaar Card uploaded successfully.',
      );
      expect(
        en.uploadFailed,
        'Upload failed. Check your connection and try again.',
      );
    });

    test('bottom action, privacy text and upload sheets', () {
      expect(
        en.processDocumentsBuildProfile,
        'Process Documents & Build My Profile',
      );
      expect(
        en.documentsPrivacyDescription,
        'Your documents are used only to build your profile and find relevant government schemes.',
      );
      expect(en.uploadDocumentTitle('Aadhaar Card'), 'Upload Aadhaar Card');
      expect(
        en.chooseUploadSourceDescription,
        'Choose how you want to add this document.',
      );
      expect(en.takePhoto, 'Take Photo');
      expect(en.takePhotoDescription, 'Use your camera to capture this document');
      expect(en.chooseFromGallery, 'Choose from Gallery');
      expect(en.chooseFromGalleryDescription, 'Select a photo from your phone');
      expect(en.chooseDocument, 'Choose Document');
      expect(en.chooseDocumentDescription, 'PDF, JPG, JPEG, or PNG file');
      expect(en.cancel, 'Cancel');
      expect(en.readyToUpload, 'Ready to upload');
      expect(en.file, 'File');
      expect(en.size, 'Size');
      expect(en.type, 'Type');
      expect(en.uploadNow, 'Upload Now');
    });

    test('bottom navigation labels', () {
      expect(en.home, 'Home');
      expect(en.documents, 'Documents');
      expect(en.profile, 'Profile');
      expect(en.settings, 'Settings');
    });
  });

  group('Build My Profile - Tamil', () {
    test('page title, intro and category headings', () {
      expect(ta.buildMyProfile, 'எனது சுயவிவரத்தை உருவாக்குங்கள்');
      expect(
        ta.uploadOnce,
        'ஒருமுறை பதிவேற்றுங்கள். மீதிப் பணிகளை நாங்கள் பார்த்துக்கொள்கிறோம்.',
      );
      expect(
        ta.addDocumentsDescription,
        'உங்களிடம் உள்ள ஆவணங்களைச் சேர்க்கவும். மீதமுள்ள ஆவணங்களைப் பின்னர் சேர்க்கலாம்.',
      );
      expect(
        ta.gettingDocumentChecklist,
        'உங்கள் ஆவணப் பட்டியல் பெறப்படுகிறது...',
      );
      expect(ta.identity, 'அடையாளம்');
      expect(ta.financial, 'நிதி');
      expect(ta.social, 'சமூகம்');
      expect(ta.agriculture, 'வேளாண்மை');
      expect(ta.specialCategory, 'சிறப்புப் பிரிவு');
      expect(ta.banking, 'வங்கி சேவைகள்');
      expect(ta.education, 'கல்வி');
    });

    test('document names and descriptions', () {
      expect(ta.aadhaarCard, 'ஆதார் அட்டை');
      expect(ta.smartRationCard, 'ஸ்மார்ட் குடும்ப அட்டை');
      expect(ta.incomeCertificate, 'வருமானச் சான்றிதழ்');
      expect(ta.communityCertificate, 'சமூகச் சான்றிதழ்');
      expect(ta.landRecord, 'நில ஆவணம்');
      expect(ta.farmerId, 'விவசாயி அடையாள அட்டை');
      expect(ta.disabilityCertificate, 'மாற்றுத்திறனாளி சான்றிதழ்');
      expect(ta.bankPassbook, 'வங்கி கணக்குப் புத்தகம்');
      expect(ta.educationCertificate, 'கல்விச் சான்றிதழ்');

      expect(
        ta.aadhaarCardDescription,
        'உங்கள் அடையாளம் மற்றும் அடிப்படை விவரங்களைச் சரிபார்க்க',
      );
      expect(ta.smartRationCardDescription, 'குடும்பம் மற்றும் வீட்டு விவரங்கள்');
      expect(
        ta.incomeCertificateDescription,
        'வருமான அடிப்படையிலான தகுதியை நிர்ணயிக்கப் பயன்படுகிறது',
      );
      expect(
        ta.communityCertificateDescription,
        'சமூகத்தைச் சேர்ந்த திட்டங்களுக்குப் பயன்படுகிறது',
      );
      expect(
        ta.landRecordDescription,
        'விவசாயிகள் மற்றும் வேளாண்மைத் திட்டங்களுக்குப் பயன்படுகிறது',
      );
      expect(ta.farmerIdDescription, 'வேளாண்மை நலன்களுக்குப் பயன்படுகிறது');
      expect(
        ta.disabilityCertificateDescription,
        'பொருந்தும் உதவித் திட்டங்களுக்காக',
      );
      expect(
        ta.bankPassbookDescription,
        'மறைக்கப்பட்ட கணக்கு விவரங்களுடன் சேமிக்கப்படுகிறது',
      );
      expect(
        ta.educationCertificateDescription,
        'கல்வி மற்றும் வேலைவாய்ப்புத் திட்டங்களுக்காக',
      );
    });

    test('statuses, actions and dynamic counts', () {
      expect(ta.required, 'கட்டாயம்');
      expect(ta.optional, 'விருப்பத்தேர்வு');
      expect(ta.upload, 'பதிவேற்றவும்');
      expect(ta.replace, 'மாற்றவும்');
      expect(ta.uploading, 'பதிவேற்றப்படுகிறது...');
      expect(ta.statVerified, 'சரிபார்க்கப்பட்டது');
      expect(ta.processed, 'செயலாக்கப்பட்டது');
      expect(ta.processing, 'செயலாக்கத்தில் உள்ளது');
      expect(ta.needsReview, 'மதிப்பாய்வு தேவை');
      expect(ta.failed, 'தோல்வி');
      expect(ta.uploaded, 'பதிவேற்றப்பட்டது');
      expect(ta.fieldsFound(5), '5 விவரங்கள் கண்டறியப்பட்டன');
      expect(ta.fieldsFound(2), '2 விவரங்கள் கண்டறியப்பட்டன');
      expect(
        ta.documentUploaded('ஆதார் அட்டை'),
        'ஆதார் அட்டை வெற்றிகரமாகப் பதிவேற்றப்பட்டது.',
      );
      expect(
        ta.uploadFailed,
        'பதிவேற்றம் தோல்வியடைந்தது. உங்கள் இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.',
      );
    });

    test('bottom action, privacy text and upload sheets', () {
      expect(
        ta.processDocumentsBuildProfile,
        'ஆவணங்களைச் செயலாக்கி சுயவிவரத்தை உருவாக்குங்கள்',
      );
      expect(
        ta.documentsPrivacyDescription,
        'உங்கள் சுயவிவரத்தை உருவாக்கவும், உங்களுக்குப் பொருத்தமான அரசு திட்டங்களைக் கண்டறியவும் மட்டுமே உங்கள் ஆவணங்கள் பயன்படுத்தப்படுகின்றன.',
      );
      expect(
        ta.uploadDocumentTitle('ஸ்மார்ட் குடும்ப அட்டை'),
        'ஸ்மார்ட் குடும்ப அட்டைஐ பதிவேற்றவும்',
      );
      expect(
        ta.chooseUploadSourceDescription,
        'இந்த ஆவணத்தை எவ்வாறு சேர்க்க விரும்புகிறீர்கள் என்பதைத் தேர்ந்தெடுக்கவும்.',
      );
      expect(ta.takePhoto, 'புகைப்படம் எடுக்கவும்');
      expect(
        ta.takePhotoDescription,
        'இந்த ஆவணத்தைப் படம்பிடிக்க உங்கள் கேமராவைப் பயன்படுத்தவும்',
      );
      expect(ta.chooseFromGallery, 'படத்தொகுப்பிலிருந்து தேர்வு செய்யவும்');
      expect(
        ta.chooseFromGalleryDescription,
        'உங்கள் தொலைபேசியிலிருந்து புகைப்படத்தைத் தேர்ந்தெடுக்கவும்',
      );
      expect(ta.chooseDocument, 'ஆவணத்தைத் தேர்ந்தெடுக்கவும்');
      expect(ta.chooseDocumentDescription, 'PDF, JPG, JPEG அல்லது PNG கோப்பு');
      expect(ta.cancel, 'ரத்து செய்யவும்');
      expect(ta.readyToUpload, 'பதிவேற்றத் தயார்');
      expect(ta.file, 'கோப்பு');
      expect(ta.size, 'அளவு');
      expect(ta.type, 'வகை');
      expect(ta.uploadNow, 'இப்போது பதிவேற்றவும்');
    });

    test('bottom navigation labels', () {
      expect(ta.home, 'முகப்பு');
      expect(ta.documents, 'ஆவணங்கள்');
      expect(ta.profile, 'சுயவிவரம்');
      expect(ta.settings, 'அமைப்புகள்');
    });
  });
}