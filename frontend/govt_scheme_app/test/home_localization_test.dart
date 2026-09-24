import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations_en.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations_ta.dart';

void main() {
  final en = AppLocalizationsEn();
  final ta = AppLocalizationsTa();

  test('English Home strings', () {
    expect(en.home, 'Home');
    expect(en.helloUser('Arun'), 'Hello, Arun');
    expect(en.profileCompletionPercent(50), 'Profile 50% complete');
    expect(en.documentsLinked(3), '3 documents linked');
    expect(en.completeYourProfile, 'Complete Your Profile');
    expect(en.voiceAssistant, 'Voice Assistant');
    expect(en.statTotal, 'Total');
    expect(en.statVerified, 'Verified');
    expect(en.statPending, 'Pending');
  });

  test('Tamil Home strings', () {
    expect(ta.home, 'முகப்பு');
    expect(ta.helloUser('Arun'), 'வணக்கம், Arun');
    expect(ta.profileCompletionPercent(50), 'சுயவிவரம் 50% முடிந்துள்ளது');
    expect(ta.documentsLinked(3), '3 ஆவணங்கள் இணைக்கப்பட்டுள்ளன');
    expect(ta.completeYourProfile, 'உங்கள் சுயவிவரத்தை முழுமைப்படுத்துங்கள்');
    expect(ta.voiceAssistant, 'குரல் உதவியாளர்');
    expect(ta.statTotal, 'மொத்தம்');
    expect(ta.statVerified, 'சரிபார்க்கப்பட்டது');
    expect(ta.statPending, 'நிலுவையில்');
  });
}
