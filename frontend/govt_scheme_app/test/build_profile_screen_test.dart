import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/core/constants/document_types.dart';
import 'package:govt_scheme_app/core/network/api_service.dart';
import 'package:govt_scheme_app/core/services/storage_service.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations.dart';
import 'package:govt_scheme_app/models/document_intelligence.dart';
import 'package:govt_scheme_app/providers/document_intelligence_provider.dart';
import 'package:govt_scheme_app/repositories/citizen_repository.dart';
import 'package:govt_scheme_app/repositories/document_intelligence_repository.dart';
import 'package:govt_scheme_app/screens/documents/documents_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<DocumentIntelligenceProvider> createProvider() async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final api = ApiService(storageService: storage);
    final provider = DocumentIntelligenceProvider(
      DocumentIntelligenceRepository(api),
      CitizenRepository(api),
    );
    // Short-circuit the screen's post-frame load() so no request is made.
    provider.loading = true;
    provider.documents = const [
      CitizenDocument(
        id: '1',
        type: DocumentTypes.aadhaar,
        fileName: '01_Aadhaar_Card.pdf',
        fileSize: 1024,
        uploadStatus: 'verified',
        verificationStatus: 'verified',
        extractedFieldCount: 5,
      ),
      CitizenDocument(
        id: '2',
        type: DocumentTypes.bankPassbook,
        fileName: '02_Bank_Passbook.pdf',
        fileSize: 2048,
        uploadStatus: 'uploaded',
        verificationStatus: 'pending',
      ),
    ];
    return provider;
  }

  Widget wrap({
    required Locale locale,
    required DocumentIntelligenceProvider provider,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<DocumentIntelligenceProvider>.value(
          value: provider,
        ),
      ],
      child: MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const DocumentsScreen(),
      ),
    );
  }

  testWidgets('English Build My Profile renders all sections', (tester) async {
    final provider = await createProvider();
    await tester.pumpWidget(
      wrap(locale: const Locale('en'), provider: provider),
    );
    await tester.pump();

    expect(find.text('Build My Profile'), findsOneWidget);
    expect(find.text('Upload once. We do the paperwork.'), findsOneWidget);
    expect(
      find.text(
        'Add the documents you have. You can safely complete the rest later.',
      ),
      findsOneWidget,
    );
    expect(find.text('IDENTITY'), findsOneWidget);
    expect(find.text('Aadhaar Card'), findsOneWidget);
    expect(find.text('01_Aadhaar_Card.pdf'), findsOneWidget);
    expect(find.text('2 / 9'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('5 fields found'), findsOneWidget);
    expect(find.text('Optional'), findsWidgets);
    expect(find.text('Upload'), findsWidgets);
    expect(find.text('Replace'), findsOneWidget);
    expect(find.text('Getting your document checklist...'), findsNothing);
    expect(tester.takeException(), isNull);
  });

    testWidgets('Tamil Build My Profile renders all sections', (tester) async {
    final provider = await createProvider();
    await tester.pumpWidget(wrap(locale: const Locale('ta'), provider: provider));
    await tester.pump();

    expect(find.text('எனது சுயவிவரத்தை உருவாக்குங்கள்'), findsOneWidget);
    expect(
      find.text(
        'ஒருமுறை பதிவேற்றுங்கள். மீதிப் பணிகளை நாங்கள் பார்த்துக்கொள்கிறோம்.',
      ),
      findsOneWidget,
    );
    expect(find.text('அடையாளம்'), findsOneWidget);
    expect(find.text('ஆதார் அட்டை'), findsOneWidget);
    expect(find.text('கட்டாயம்'), findsOneWidget);
    expect(find.text('சரிபார்க்கப்பட்டது'), findsOneWidget);
    expect(find.text('5 விவரங்கள் கண்டறியப்பட்டன'), findsOneWidget);
    expect(find.text('01_Aadhaar_Card.pdf'), findsOneWidget);
    expect(find.text('2 / 9'), findsOneWidget);
    expect(find.text('மாற்றவும்'), findsOneWidget);
    expect(find.text('விருப்பத்தேர்வு'), findsWidgets);
    expect(find.text('பதிவேற்றவும்'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching language updates this screen', (tester) async {
    final provider = await createProvider();
    await tester.pumpWidget(wrap(locale: const Locale('en'), provider: provider));
    await tester.pump();
    expect(find.text('Build My Profile'), findsOneWidget);

    await tester.pumpWidget(wrap(locale: const Locale('ta'), provider: provider));
    await tester.pump();
    expect(find.text('எனது சுயவிவரத்தை உருவாக்குங்கள்'), findsOneWidget);
    expect(find.text('Build My Profile'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Upload action opens the localized source sheet (English)', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(wrap(locale: const Locale('en'), provider: provider));
    await tester.pump();

    await tester.tap(find.text('Upload').first);
    await tester.pumpAndSettle();

    expect(find.text('Upload Smart Ration Card'), findsOneWidget);
    expect(
      find.text('Choose how you want to add this document.'),
      findsOneWidget,
    );
    expect(find.text('Take Photo'), findsOneWidget);
    expect(find.text('Choose from Gallery'), findsOneWidget);
    expect(find.text('Choose Document'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Take Photo'), findsNothing);
  });

  testWidgets('Upload action opens the localized source sheet (Tamil)', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(wrap(locale: const Locale('ta'), provider: provider));
    await tester.pump();

    await tester.tap(find.text('பதிவேற்றவும்').first);
    await tester.pumpAndSettle();

    expect(find.text('ஸ்மார்ட் குடும்ப அட்டைஐ பதிவேற்றவும்'), findsOneWidget);
    expect(find.text('புகைப்படம் எடுக்கவும்'), findsOneWidget);
    expect(find.text('படத்தொகுப்பிலிருந்து தேர்வு செய்யவும்'), findsOneWidget);
    expect(find.text('ஆவணத்தைத் தேர்ந்தெடுக்கவும்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('ரத்து செய்யவும்'));
    await tester.pumpAndSettle();
    expect(find.text('புகைப்படம் எடுக்கவும்'), findsNothing);
  });

  testWidgets('Replace action opens the localized source sheet (English)', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(wrap(locale: const Locale('en'), provider: provider));
    await tester.pump();

    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();

    expect(find.text('Upload Aadhaar Card'), findsOneWidget);
    expect(find.text('Take Photo'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Upload Aadhaar Card'), findsNothing);
  });

  testWidgets('privacy text and process action are localized and enabled', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(wrap(locale: const Locale('en'), provider: provider));
    await tester.pump();

    final privacy = find.text(
      'Your documents are used only to build your profile and find relevant government schemes.',
    );
    await tester.dragUntilVisible(
      privacy,
      find.byType(CustomScrollView),
      const Offset(0, -400),
    );
    expect(privacy, findsOneWidget);

    final process = find.text('Process Documents & Build My Profile');
    await tester.dragUntilVisible(
      process,
      find.byType(CustomScrollView),
      const Offset(0, -400),
    );
    expect(process, findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.ancestor(of: process, matching: find.byType(ElevatedButton)),
    );
    expect(button.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tamil privacy text and process action render', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(wrap(locale: const Locale('ta'), provider: provider));
    await tester.pump();

    final privacy = find.text(
      'உங்கள் சுயவிவரத்தை உருவாக்கவும், உங்களுக்குப் பொருத்தமான அரசு திட்டங்களைக் கண்டறியவும் மட்டுமே உங்கள் ஆவணங்கள் பயன்படுத்தப்படுகின்றன.',
    );
    await tester.dragUntilVisible(
      privacy,
      find.byType(CustomScrollView),
      const Offset(0, -400),
    );
    expect(privacy, findsOneWidget);
    expect(
      find.text('ஆவணங்களைச் செயலாக்கி சுயவிவரத்தை உருவாக்குங்கள்'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}