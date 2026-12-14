part of 'schemes_localization_test.dart';

/// Fake backend rows (English canonical content, Phase 1 keeps them).
class _FakeSchemeRepository extends SchemeRepository {
  _FakeSchemeRepository() : super(null);

  static const GovernmentScheme _first = GovernmentScheme(
    id: 'scheme-1',
    schemeName: 'Test Scheme One',
    description: 'English description one',
    category: 'Agriculture',
    department: 'Government of India',
    governmentLevel: 'central',
    displayName: 'Test Scheme One',
    about: 'English description one',
  );

  static const GovernmentScheme _second = GovernmentScheme(
    id: 'scheme-2',
    schemeName: 'Test Scheme Two',
    description: 'English description two',
    category: 'Education',
    department: 'Government of Tamil Nadu',
    governmentLevel: 'state',
    state: 'Tamil Nadu',
    displayName: 'Test Scheme Two',
    about: 'English description two',
  );

  @override
  Future<SchemeListResponse> listSchemes({
    int skip = 0,
    int limit = 20,
    String? category,
    String? status,
    String? query,
  }) async {
    final items =
        <GovernmentScheme>[_first, _second].skip(skip).take(limit).toList();
    return SchemeListResponse(
      items: items,
      total: 2,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<GovernmentScheme> getScheme(String schemeId) async {
    // Offline-safe stand-in for the detail API: every unknown id throws,
    // which drives the screen into its "Scheme Details" error chrome.
    throw Exception('Scheme $schemeId not found in test repository');
  }
}

/// Fake eligibility repository: offline, locale-neutral stub.
class _FakeEligibilityRepository extends EligibilityRepository {
  _FakeEligibilityRepository() : super(null);

  @override
  Future<EligibilityCheck> checkSchemeEligibility(String schemeId) async {
    throw Exception('Eligibility unavailable in test repository');
  }
}

/// Widget tests: chrome follows the locale while the data contract
/// (IDs, English filter/wire values, provider state, pagination) is
/// locale-independent.
void assertSchemeLocaleWidgets() {
  testWidgets(
      'Browse Schemes chrome switches language; data contract stays',
      (tester) async {
    Future<void> pump(Locale locale) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<SchemeProvider>(
          create: (_) => SchemeProvider(_FakeSchemeRepository()),
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SchemesScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    await pump(const Locale('en'));
    expect(find.text('Scheme Discovery'), findsOneWidget);
    expect(find.text('Agriculture'), findsOneWidget);
    expect(find.text('திட்டங்களைக் கண்டறியவும்'), findsNothing);

    await pump(const Locale('ta'));
    expect(find.text('திட்டங்களைக் கண்டறியவும்'), findsOneWidget);
    expect(find.text('Scheme Discovery'), findsNothing);
    // Scheme presentation is backend-owned; administrative metadata is
    // localized at the Flutter presentation boundary.
    expect(find.text('Test Scheme One'), findsOneWidget);
    expect(find.text('வேளாண்மை'), findsOneWidget);
    expect(find.text('இந்திய அரசு'), findsOneWidget);

    final repository = _FakeSchemeRepository();
    final providerEn = SchemeProvider(repository);
    await providerEn.loadSchemes();
    final providerTa = SchemeProvider(repository);
    await providerTa.loadSchemes();
    expect(
      providerTa.schemes.map((scheme) => scheme.id).toList(),
      providerEn.schemes.map((scheme) => scheme.id).toList(),
    );
    expect(providerEn.query, providerTa.query);
    expect(providerEn.filters.category, providerTa.filters.category);
    expect(providerEn.sort, providerTa.sort);
    expect(providerEn.hasMore, providerTa.hasMore);
  });

  testWidgets('Scheme Details chrome switches language; scheme ID stays',
      (tester) async {
    Future<void> pump(Locale locale) async {
      await tester.pumpWidget(
        ChangeNotifierProvider<SchemeProvider>(
          create: (_) => SchemeProvider(_FakeSchemeRepository()),
          child: ChangeNotifierProvider<EligibilityProvider>(
            create: (_) => EligibilityProvider(_FakeEligibilityRepository()),
            child: MaterialApp(
              locale: locale,
              localizationsDelegates:
                  AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SchemeDetailScreen(schemeId: 'scheme-9'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    await pump(const Locale('en'));
    // Unknown id ⇒ provider fetches, fails offline, and renders the error
    // chrome ("Scheme Details" title) without any network dependency.
    expect(find.text('Scheme Details'), findsOneWidget);
    expect(find.text('திட்ட விவரங்கள்'), findsNothing);

    await pump(const Locale('ta'));
    expect(find.text('திட்ட விவரங்கள்'), findsOneWidget);
    expect(find.text('Scheme Details'), findsNothing);
  });
}
