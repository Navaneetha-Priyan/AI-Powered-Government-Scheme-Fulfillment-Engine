import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/models/application.dart';
import 'package:govt_scheme_app/models/document_intelligence.dart';
import 'package:govt_scheme_app/providers/application_provider.dart';
import 'package:govt_scheme_app/screens/applications/application_screen.dart';
import 'package:provider/provider.dart';

class _FakeApplicationProvider extends ChangeNotifier
    implements ApplicationProvider {
  @override
  ApplicationRequirements? requirementsData = ApplicationRequirements(
    schemeId: 'scheme-1',
    schemeName: 'Farmer Support',
    available: true,
    formType: 'generated_worksheet',
    verificationStatus: 'verified',
    documents: const [],
    instructions: const [],
    fields: const [
      ApplicationField(
        key: 'applicant_name',
        label: 'Applicant name',
        required: true,
        source: 'citizen.full_name',
      ),
      ApplicationField(
        key: 'bank_reference',
        label: 'Bank reference',
        required: true,
        source: 'manual',
      ),
      ApplicationField(
        key: 'land_ownership',
        label: 'Land ownership',
        required: false,
        source: 'manual',
        type: 'select',
        options: [
          ApplicationOption(label: 'Owned', value: 'owned'),
          ApplicationOption(label: 'Leased', value: 'leased'),
        ],
      ),
    ],
  );

  @override
  CitizenApplication? application = const CitizenApplication(
    id: 'application-1',
    schemeName: 'Farmer Support',
    status: 'missing_information',
    data: {'applicant_name': 'Kumar'},
    missingRequired: ['bank_reference'],
    missingOptional: [],
    fieldSources: {'applicant_name': 'citizen.full_name'},
  );

  @override
  bool loading = false;

  @override
  bool historyLoading = false;

  @override
  List<CitizenDocument> documents = const [];

  @override
  List<ApplicationRecord> history = const [];

  @override
  String? errorMessage;

  Map<String, dynamic>? lastSaved;

  @override
  Future<void> begin(String schemeId, {String? applicationId}) async {}

  @override
  Future<void> loadHistory() async {}

  @override
  Future<void> reloadDocuments() async {}

  @override
  Future<void> update(Map<String, dynamic> data) async {
    lastSaved = Map.of(data);
    final current = application!;
    final next = {...current.data, ...data};
    final missing =
        next['bank_reference'] == null ||
            next['bank_reference'].toString().isEmpty
        ? ['bank_reference']
        : <String>[];
    application = CitizenApplication(
      id: current.id,
      schemeName: current.schemeName,
      status: missing.isEmpty ? 'ready' : 'missing_information',
      data: next,
      missingRequired: missing,
      missingOptional: current.missingOptional,
      fieldSources: {
        ...current.fieldSources,
        for (final key in data.keys) key: 'manual',
      },
    );
    notifyListeners();
  }

  @override
  Future<void> generate() async {
    final current = application!;
    application = CitizenApplication(
      id: current.id,
      schemeName: current.schemeName,
      status: 'generated',
      data: current.data,
      missingRequired: const [],
      missingOptional: current.missingOptional,
      fileName: 'application-1.pdf',
      fieldSources: current.fieldSources,
    );
    notifyListeners();
  }

  @override
  Future<void> validate() async {}

  @override
  Future<Uri?> savePdf() async => Uri.parse('file:///application-1.pdf');

  @override
  Future<Uri?> savePdfFor(String applicationId, String fileName) async =>
      Uri.parse('file:///$fileName');

  @override
  Future<Uint8List> pdfBytes() async => Uint8List.fromList([37, 80, 68, 70]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('shows mapped values and explains missing required fields', (
    tester,
  ) async {
    final provider = _FakeApplicationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Save draft'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Farmer Support'), findsOneWidget);
    expect(find.text('Kumar'), findsOneWidget);
    expect(
      find.text('Complete required details: Bank reference'),
      findsOneWidget,
    );
    expect(find.text('Save draft'), findsOneWidget);
  });

  testWidgets('explains why PDF preparation is blocked', (tester) async {
    final provider = _FakeApplicationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    await tester.tap(find.text('Prepare PDF'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Complete the highlighted required details before preparing the PDF.',
      ),
      findsOneWidget,
    );
    expect(provider.application!.status, 'missing_information');
  });

  testWidgets('confirms that an unchanged draft is already saved', (
    tester,
  ) async {
    final provider = _FakeApplicationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();

    expect(find.text('Your draft is already saved.'), findsOneWidget);
  });

  testWidgets('shows an unavailable explanation instead of a retry error', (
    tester,
  ) async {
    final provider = _FakeApplicationProvider()
      ..requirementsData = const ApplicationRequirements(
        schemeId: 'scheme-1',
        schemeName: 'Farmer Support',
        fields: [],
        documents: [],
        instructions: [],
        available: false,
        formType: 'unavailable',
        availabilityMessage:
            'An application form is not currently available for this scheme. '
            'You can view the official application instructions or contact '
            'the relevant department.',
      )
      ..application = null;
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    expect(find.textContaining('not currently available'), findsOneWidget);
    expect(find.text('My applications'), findsOneWidget);
    expect(find.text('Try Again'), findsNothing);
  });

  testWidgets('shows an automatic-entitlement message instead of a form', (
    tester,
  ) async {
    final provider = _FakeApplicationProvider()
      ..requirementsData = const ApplicationRequirements(
        schemeId: 'scheme-1',
        schemeName: 'Automatic benefit',
        fields: [
          ApplicationField(
            key: 'student_name',
            label: 'Student name',
            required: true,
            source: 'manual',
          ),
        ],
        documents: ['School enrolment record'],
        instructions: [],
        applicationType: 'automatic_entitlement',
        applyChannel: 'Automatic for enrolled beneficiaries',
        availabilityMessage:
            'No application is needed. Eligible beneficiaries receive this automatically.',
      )
      ..application = null;
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    expect(find.textContaining('No application is needed'), findsOneWidget);
    expect(
      find.textContaining('Automatic for enrolled beneficiaries'),
      findsOneWidget,
    );
    expect(find.text('Student name'), findsNothing);
  });

  testWidgets('edits populated fields and saves a resumable draft', (
    tester,
  ) async {
    final provider = _FakeApplicationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'Kumar edited');
    await tester.scrollUntilVisible(
      find.text('Save draft'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();

    expect(provider.lastSaved, {'applicant_name': 'Kumar edited'});
    expect(find.text('Application details saved.'), findsOneWidget);
  });

  testWidgets('renders configured choice fields and saves the selection', (
    tester,
  ) async {
    final provider = _FakeApplicationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    await tester.scrollUntilVisible(
      find.byType(DropdownButtonFormField<String>).last,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Owned').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save draft'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save draft'));
    await tester.pumpAndSettle();

    expect(provider.lastSaved, {'land_ownership': 'owned'});
  });

  testWidgets('reviews current values before generating the PDF', (
    tester,
  ) async {
    final provider = _FakeApplicationProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    await tester.enterText(find.byType(TextField).at(1), 'BANK0001');
    await tester.tap(find.text('Prepare PDF'));
    await tester.pumpAndSettle();

    expect(find.text('Review your details'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Kumar'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('BANK0001'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Source:'), findsNothing);
    await tester.tap(find.text('Create PDF'));
    await tester.pumpAndSettle();

    expect(provider.application?.status, 'generated');
  });

  testWidgets(
    'lets a citizen edit a generated application before regeneration',
    (tester) async {
      final provider = _FakeApplicationProvider()
        ..application = const CitizenApplication(
          id: 'application-1',
          schemeName: 'Farmer Support',
          status: 'generated',
          data: {'applicant_name': 'Kumar'},
          missingRequired: [],
          missingOptional: [],
          fileName: 'application-1.pdf',
        );
      await tester.pumpWidget(
        ChangeNotifierProvider<ApplicationProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: ApplicationScreen(schemeId: 'scheme-1'),
          ),
        ),
      );

      await tester.tap(find.text('Edit'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'Kumar corrected');
      await tester.drag(find.byType(ListView), const Offset(0, -1600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(provider.lastSaved, {'applicant_name': 'Kumar corrected'});
      expect(find.text('PDF ready'), findsNothing);
    },
  );

  testWidgets('shows the prepared PDF reference and preview actions', (
    tester,
  ) async {
    final provider = _FakeApplicationProvider()
      ..application = const CitizenApplication(
        id: 'application-1',
        schemeName: 'Farmer Support',
        status: 'generated',
        data: {'applicant_name': 'Kumar'},
        missingRequired: [],
        missingOptional: [],
        fileName: 'application-1.pdf',
      );
    await tester.pumpWidget(
      ChangeNotifierProvider<ApplicationProvider>.value(
        value: provider,
        child: const MaterialApp(home: ApplicationScreen(schemeId: 'scheme-1')),
      ),
    );

    expect(find.text('PDF ready'), findsOneWidget);
    expect(find.textContaining('application-1'), findsOneWidget);
    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
  });
}
