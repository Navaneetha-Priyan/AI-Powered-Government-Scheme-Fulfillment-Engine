import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/core/localization/profile_value_localization.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations_en.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations_ta.dart';

void main() {
  final en = AppLocalizationsEn();
  final ta = AppLocalizationsTa();

  group('Profile screen - English', () {
    test('page title, loading/error states and identity actions', () {
      expect(en.myProfile, 'My Profile');
      expect(en.loadingYourProfile, 'Loading your profile...');
      expect(en.couldNotLoadProfile, 'Could not load your profile.');
      expect(en.tryAgain, 'Try Again');
      expect(
        en.lastSignIn('23 Sep 2026, 07:40 AM'),
        'Last sign in: 23 Sep 2026, 07:40 AM',
      );
      expect(en.editProfile, 'Edit Profile');
      expect(en.changePassword, 'Change Password');
    });

    test('document-driven profile card', () {
      expect(en.documentDrivenProfile, 'Document-Driven Profile');
      expect(
        en.documentDrivenProfileDescription,
        'Your income, community, land, and eligibility details are '
        'automatically extracted from your uploaded documents.',
      );
      expect(en.manageDocuments, 'Manage Documents');
    });

    test('personal information labels', () {
      expect(en.personalInformation, 'Personal Information');
      expect(en.phone, 'Phone');
      expect(en.gender, 'Gender');
      expect(en.dateOfBirth, 'Date of Birth');
      expect(en.district, 'District');
      expect(en.districtVirudhunagar, 'Virudhunagar');
      expect(en.state, 'State');
      expect(en.stateTamilNadu, 'Tamil Nadu');
      expect(en.village, 'Village');
      expect(en.pincode, 'Pincode');
    });

    test('extracted information labels', () {
      expect(en.extractedFromDocuments, 'Extracted from Documents');
      expect(en.fatherName, 'Father Name');
      expect(en.motherName, 'Mother Name');
      expect(en.occupation, 'Occupation');
      expect(en.educationLabel, 'Education');
      expect(en.annualIncome, 'Annual Income');
      expect(en.community, 'Community');
      expect(en.farmer, 'Farmer');
      expect(en.yes, 'Yes');
      expect(en.no, 'No');
    });

    test('account status labels', () {
      expect(en.accountStatus, 'Account Status');
      expect(en.account, 'Account');
      expect(en.accountActive, 'Active');
      expect(en.accountInactive, 'Inactive');
      expect(en.preferredLanguage, 'Preferred Language');
      expect(en.languageEnglishName, 'English');
      expect(en.memberSince, 'Member Since');
    });

    test('shared fallback for missing values', () {
      expect(en.notAvailable, 'Not available');
    });
  });
  group('Profile screen - Tamil', () {
    test('page title, loading/error states and identity actions', () {
      expect(ta.myProfile, 'எனது சுயவிவரம்');
      expect(ta.loadingYourProfile, 'உங்கள் சுயவிவரம் ஏற்றப்படுகிறது...');
      expect(ta.couldNotLoadProfile, 'உங்கள் சுயவிவரத்தை ஏற்ற முடியவில்லை.');
      expect(ta.tryAgain, 'மீண்டும் முயற்சிக்கவும்');
      expect(
        ta.lastSignIn('23 Sep 2026, 07:40 AM'),
        'கடைசியாக உள்நுழைந்தது: 23 Sep 2026, 07:40 AM',
      );
      expect(ta.editProfile, 'சுயவிவரம் திருத்து');
      expect(ta.changePassword, 'கடவுச்சொல் மாற்று');
    });

    test('document-driven profile card', () {
      expect(ta.documentDrivenProfile, 'ஆவண அடிப்படையிலான சுயவிவரம்');
      expect(
        ta.documentDrivenProfileDescription,
        'உங்கள் வருமானம், சமூகப் பிரிவு, நிலம் மற்றும் தகுதி தொடர்பான '
        'விவரங்கள் நீங்கள் பதிவேற்றிய ஆவணங்களிலிருந்து தானாகப் '
        'பெறப்படுகின்றன.',
      );
      expect(ta.manageDocuments, 'ஆவணங்களை நிர்வகிக்கவும்');
    });

    test('personal information labels', () {
      expect(ta.personalInformation, 'தனிப்பட்ட தகவல்கள்');
      expect(ta.phone, 'தொலைபேசி');
      expect(ta.gender, 'பாலினம்');
      expect(ta.dateOfBirth, 'பிறந்த தேதி');
      expect(ta.district, 'மாவட்டம்');
      expect(ta.districtVirudhunagar, 'விருதுநகர்');
      expect(ta.state, 'மாநிலம்');
      expect(ta.stateTamilNadu, 'தமிழ்நாடு');
      expect(ta.village, 'கிராமம்');
      expect(ta.pincode, 'அஞ்சல் குறியீடு');
    });

    test('extracted information labels', () {
      expect(ta.extractedFromDocuments, 'ஆவணங்களிலிருந்து பெறப்பட்ட தகவல்கள்');
      expect(ta.fatherName, 'தந்தையின் பெயர்');
      expect(ta.motherName, 'தாயின் பெயர்');
      expect(ta.occupation, 'தொழில்');
      expect(ta.educationLabel, 'கல்வி');
      expect(ta.annualIncome, 'ஆண்டு வருமானம்');
      expect(ta.community, 'சமூகப் பிரிவு');
      expect(ta.farmer, 'விவசாயி');
      expect(ta.yes, 'ஆம்');
      expect(ta.no, 'இல்லை');
    });

    test('account status labels', () {
      expect(ta.accountStatus, 'கணக்கு நிலை');
      expect(ta.account, 'கணக்கு');
      expect(ta.accountActive, 'செயலில் உள்ளது');
      expect(ta.accountInactive, 'செயலற்றது');
      expect(ta.preferredLanguage, 'விருப்பமான மொழி');
      expect(ta.languageEnglishName, 'ஆங்கிலம்');
      expect(ta.memberSince, 'உறுப்பினரான தேதி');
    });

    test('shared fallback for missing values', () {
      expect(ta.notAvailable, 'கிடைக்கவில்லை');
    });
  });
  group('Controlled categorical values', () {
    test('gender enum values localize through AppLocalizations', () {
      expect(en.localizedGender('male'), 'Male');
      expect(ta.localizedGender('male'), 'ஆண்');
      expect(en.localizedGender('female'), 'Female');
      expect(ta.localizedGender('female'), 'பெண்');
      expect(ta.localizedGender('other'), 'மற்றவை');
      expect(ta.localizedGender('prefer_not_to_say'), 'கூற விரும்பவில்லை');
    });

    test('known states, districts and occupations localize', () {
      expect(en.localizedState('Tamil Nadu'), 'Tamil Nadu');
      expect(ta.localizedState('Tamil Nadu'), 'தமிழ்நாடு');
      expect(en.localizedDistrict('Virudhunagar'), 'Virudhunagar');
      expect(ta.localizedDistrict('Virudhunagar'), 'விருதுநகர்');
      expect(en.localizedOccupation('Farmer'), 'Farmer');
      expect(ta.localizedOccupation('Farmer'), 'விவசாயி');
    });

    test('arbitrary backend strings are never translated', () {
      expect(en.localizedGender(null), isNull);
      expect(en.localizedGender('nonbinary-custom'), isNull);
      expect(en.localizedState('Kerala'), isNull);
      expect(en.localizedDistrict('Chennai'), isNull);
      expect(en.localizedOccupation('Agricultural Scientist'), isNull);
      expect(ta.localizedOccupation('Agricultural Scientist'), isNull);
    });

    test('language codes are never exposed raw', () {
      expect(en.localizedLanguageName('en'), 'English');
      expect(ta.localizedLanguageName('en'), 'ஆங்கிலம்');
      expect(en.localizedLanguageName('ta'), 'தமிழ்');
      expect(ta.localizedLanguageName('ta'), 'தமிழ்');
      expect(en.localizedLanguageName('xx'), en.unknown);
      expect(ta.localizedLanguageName(null), ta.unknown);
    });
  });

  group('Bottom navigation labels (unchanged)', () {
    test('English', () {
      expect(en.home, 'Home');
      expect(en.documents, 'Documents');
      expect(en.profile, 'Profile');
      expect(en.settings, 'Settings');
    });

    test('Tamil', () {
      expect(ta.home, 'முகப்பு');
      expect(ta.documents, 'ஆவணங்கள்');
      expect(ta.profile, 'சுயவிவரம்');
      expect(ta.settings, 'அமைப்புகள்');
    });
  });
}