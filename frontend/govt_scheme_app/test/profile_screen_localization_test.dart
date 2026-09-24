import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/core/network/api_service.dart';
import 'package:govt_scheme_app/core/services/storage_service.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations.dart';
import 'package:govt_scheme_app/models/citizen_models.dart';
import 'package:govt_scheme_app/models/user_profile.dart';
import 'package:govt_scheme_app/providers/auth_provider.dart';
import 'package:govt_scheme_app/providers/citizen_provider.dart';
import 'package:govt_scheme_app/providers/profile_provider.dart';
import 'package:govt_scheme_app/repositories/auth_repository.dart';
import 'package:govt_scheme_app/repositories/citizen_repository.dart';
import 'package:govt_scheme_app/repositories/profile_repository.dart';
import 'package:govt_scheme_app/routes/app_routes.dart';
import 'package:govt_scheme_app/screens/profile/profile_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serves the Profile screen fixture data and guarantees that no network
/// request is ever made while the screen loads.
class _FixtureCitizenProvider extends CitizenProvider {
  _FixtureCitizenProvider(super.repository, {this.details});

  final Map<String, dynamic>? details;

  @override
  Future<void> loadProfileDetails() async {}

  @override
  Map<String, dynamic>? get profileDetails => details;

  @override
  ExtendedProfile? get extendedProfile => details == null
      ? null
      : ExtendedProfile.fromJson(
          details!['extended_profile'] is Map
              ? Map<String, dynamic>.from(details!['extended_profile'] as Map)
              : null,
        );

  @override
  bool get isLoading => false;
}

UserProfile _fixtureProfile() => UserProfile(
      id: 'c1',
      email: 'sample1@gmail.com',
      phone: '7540000341',
      fullName: 'Arun Kumar',
      district: 'Virudhunagar',
      state: 'Tamil Nadu',
      emailVerified: true,
      phoneVerified: true,
      accountActive: true,
      status: 'active',
      preferredLanguage: 'en',
      createdAt: DateTime(2026, 9, 18),
      updatedAt: DateTime(2026, 9, 18),
      gender: 'male',
      dateOfBirth: DateTime(1991, 6, 15),
      village: 'Kariyapatti',
      pincode: '626159',
      lastLogin: DateTime(2026, 9, 23, 7, 40),
    );

Map<String, dynamic> _fixtureDetails() => <String, dynamic>{
      'extended_profile': <String, dynamic>{
        'father_name': 'Murugan Selvam',
        'mother_name': 'Kamala Devi',
        'occupation': 'Farmer',
        'education_level': 'Graduate',
        'annual_income': 72000,
        'community': 'BC',
        'is_farmer': true,
        'profile_completion_percentage': 80,
        'sync_status': 'synced',
      },
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<
    ({AuthProvider auth, ProfileProvider profile, CitizenProvider citizen})
  >
  createProviders() async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final api = ApiService(storageService: storage);
    final auth = AuthProvider(
      AuthRepository(api),
      ProfileRepository(api),
      storage,
    )..updateCurrentUser(_fixtureProfile());
    final profile = ProfileProvider(ProfileRepository(api))
      ..attachAuthProvider(auth);
    final citizen = _FixtureCitizenProvider(
      CitizenRepository(api),
      details: _fixtureDetails(),
    );
    return (auth: auth, profile: profile, citizen: citizen);
  }

  Widget wrap({
    required Locale locale,
    required AuthProvider auth,
    required ProfileProvider profile,
    required CitizenProvider citizen,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<ProfileProvider>.value(value: profile),
        ChangeNotifierProvider<CitizenProvider>.value(value: citizen),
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
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              Scaffold(appBar: AppBar(title: Text(settings.name ?? ''))),
        ),
        home: const ProfileScreen(showBackButton: false),
      ),
    );
  }
  testWidgets('Profile screen renders localized English content', (
    tester,
  ) async {
    final p = await createProviders();
    await tester.pumpWidget(
      wrap(
        locale: const Locale('en'),
        auth: p.auth,
        profile: p.profile,
        citizen: p.citizen,
      ),
    );
    await tester.pumpAndSettle();

    // Identity card.
    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Arun Kumar'), findsOneWidget);
    expect(find.text('sample1@gmail.com'), findsOneWidget);
    expect(find.text('Last sign in: 23 Sep 2026, 07:40 AM'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Change Password'), findsOneWidget);

    // Document-driven card.
    expect(find.text('Document-Driven Profile'), findsOneWidget);
    expect(
      find.text(
        'Your income, community, land, and eligibility details are '
        'automatically extracted from your uploaded documents.',
      ),
      findsOneWidget,
    );
    expect(find.text('Manage Documents'), findsOneWidget);

    // Personal information.
    expect(find.text('Personal Information'), findsOneWidget);
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('7540000341'), findsOneWidget);
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Date of Birth'), findsOneWidget);
    expect(find.text('15 Jun 1991'), findsOneWidget);
    expect(find.text('District'), findsOneWidget);
    expect(find.text('Virudhunagar'), findsOneWidget);
    expect(find.text('State'), findsOneWidget);
    expect(find.text('Tamil Nadu'), findsOneWidget);
    expect(find.text('Village'), findsOneWidget);
    expect(find.text('Kariyapatti'), findsOneWidget);
    expect(find.text('Pincode'), findsOneWidget);
    expect(find.text('626159'), findsOneWidget);

    // Extracted information.
    expect(find.text('Extracted from Documents'), findsOneWidget);
    expect(find.text('Father Name'), findsOneWidget);
    expect(find.text('Murugan Selvam'), findsOneWidget);
    expect(find.text('Mother Name'), findsOneWidget);
    expect(find.text('Kamala Devi'), findsOneWidget);
    expect(find.text('Occupation'), findsOneWidget);
    expect(find.text('Farmer'), findsNWidgets(2)); // value + row label.
    expect(find.text('Education'), findsOneWidget);
    expect(find.text('Graduate'), findsOneWidget);
    expect(find.text('Annual Income'), findsOneWidget);
    expect(find.text('₹72,000'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('BC'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);

    // Account status.
    expect(find.text('Account Status'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Preferred Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Member Since'), findsOneWidget);
    expect(find.text('18 Sep 2026'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Profile screen renders Tamil content with dynamic data untouched',
    (tester) async {
      final p = await createProviders();
      await tester.pumpWidget(
        wrap(
          locale: const Locale('ta'),
          auth: p.auth,
          profile: p.profile,
          citizen: p.citizen,
        ),
      );
      await tester.pumpAndSettle();

      // Identity card.
      expect(find.text('எனது சுயவிவரம்'), findsOneWidget);
      expect(find.text('Arun Kumar'), findsOneWidget);
      expect(find.text('sample1@gmail.com'), findsOneWidget);
      expect(
        find.text('கடைசியாக உள்நுழைந்தது: 23 Sep 2026, 07:40 AM'),
        findsOneWidget,
      );
      expect(find.text('சுயவிவரம் திருத்து'), findsOneWidget);
      expect(find.text('கடவுச்சொல் மாற்று'), findsOneWidget);

      // Document-driven card.
      expect(find.text('ஆவண அடிப்படையிலான சுயவிவரம்'), findsOneWidget);
      expect(
        find.text(
          'உங்கள் வருமானம், சமூகப் பிரிவு, நிலம் மற்றும் தகுதி தொடர்பான '
          'விவரங்கள் நீங்கள் பதிவேற்றிய ஆவணங்களிலிருந்து தானாகப் '
          'பெறப்படுகின்றன.',
        ),
        findsOneWidget,
      );
      expect(find.text('ஆவணங்களை நிர்வகிக்கவும்'), findsOneWidget);

      // Personal information with localized labels and controlled values.
      expect(find.text('தனிப்பட்ட தகவல்கள்'), findsOneWidget);
      expect(find.text('தொலைபேசி'), findsOneWidget);
      expect(find.text('7540000341'), findsOneWidget);
      expect(find.text('பாலினம்'), findsOneWidget);
      expect(find.text('ஆண்'), findsOneWidget);
      expect(find.text('பிறந்த தேதி'), findsOneWidget);
      expect(find.text('15 Jun 1991'), findsOneWidget);
      expect(find.text('மாவட்டம்'), findsOneWidget);
      expect(find.text('விருதுநகர்'), findsOneWidget);
      expect(find.text('மாநிலம்'), findsOneWidget);
      expect(find.text('தமிழ்நாடு'), findsOneWidget);
      expect(find.text('கிராமம்'), findsOneWidget);
      expect(find.text('Kariyapatti'), findsOneWidget);
      expect(find.text('அஞ்சல் குறியீடு'), findsOneWidget);
      expect(find.text('626159'), findsOneWidget);

      // Extracted information.
      expect(find.text('ஆவணங்களிலிருந்து பெறப்பட்ட தகவல்கள்'), findsOneWidget);
      expect(find.text('தந்தையின் பெயர்'), findsOneWidget);
      expect(find.text('Murugan Selvam'), findsOneWidget);
      expect(find.text('தாயின் பெயர்'), findsOneWidget);
      expect(find.text('Kamala Devi'), findsOneWidget);
      expect(find.text('தொழில்'), findsOneWidget);
      expect(find.text('விவசாயி'), findsNWidgets(2)); // value + row label.
      expect(find.text('கல்வி'), findsOneWidget);
      expect(find.text('Graduate'), findsOneWidget);
      expect(find.text('ஆண்டு வருமானம்'), findsOneWidget);
      expect(find.text('₹72,000'), findsOneWidget);
      expect(find.text('சமூகப் பிரிவு'), findsOneWidget);
      expect(find.text('BC'), findsOneWidget);
      expect(find.text('ஆம்'), findsOneWidget);

      // Account status.
      expect(find.text('கணக்கு நிலை'), findsOneWidget);
      expect(find.text('கணக்கு'), findsOneWidget);
      expect(find.text('செயலில் உள்ளது'), findsOneWidget);
      expect(find.text('விருப்பமான மொழி'), findsOneWidget);
      expect(find.text('ஆங்கிலம்'), findsOneWidget);
      expect(find.text('உறுப்பினரான தேதி'), findsOneWidget);
      expect(find.text('18 Sep 2026'), findsOneWidget);

      // The English title is fully replaced.
      expect(find.text('My Profile'), findsNothing);
      expect(find.text('Edit Profile'), findsNothing);

      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('switching language updates the screen both ways', (
    tester,
  ) async {
    final p = await createProviders();
    await tester.pumpWidget(
      wrap(
        locale: const Locale('en'),
        auth: p.auth,
        profile: p.profile,
        citizen: p.citizen,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        locale: const Locale('ta'),
        auth: p.auth,
        profile: p.profile,
        citizen: p.citizen,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('எனது சுயவிவரம்'), findsOneWidget);
    expect(find.text('My Profile'), findsNothing);

    await tester.pumpWidget(
      wrap(
        locale: const Locale('en'),
        auth: p.auth,
        profile: p.profile,
        citizen: p.citizen,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('எனது சுயவிவரம்'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Edit Profile, Change Password and Manage Documents navigate',
    (tester) async {
      final p = await createProviders();
      await tester.pumpWidget(
        wrap(
          locale: const Locale('en'),
          auth: p.auth,
          profile: p.profile,
          citizen: p.citizen,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      expect(find.text(AppRoutes.editProfile), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();
      expect(find.text(AppRoutes.changePassword), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Manage Documents'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manage Documents'));
      await tester.pumpAndSettle();
      expect(find.text(AppRoutes.documents), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Tamil content survives a narrow phone width without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final p = await createProviders();
    await tester.pumpWidget(
      wrap(
        locale: const Locale('ta'),
        auth: p.auth,
        profile: p.profile,
        citizen: p.citizen,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('எனது சுயவிவரம்'), findsOneWidget);
    expect(find.text('சுயவிவரம் திருத்து'), findsOneWidget);
    expect(find.text('கடவுச்சொல் மாற்று'), findsOneWidget);
    expect(find.text('ஆவண அடிப்படையிலான சுயவிவரம்'), findsOneWidget);
    expect(find.text('ஆவணங்களிலிருந்து பெறப்பட்ட தகவல்கள்'), findsOneWidget);
    expect(find.text('விருப்பமான மொழி'), findsOneWidget);
    expect(find.text('ஆவணங்களை நிர்வகிக்கவும்'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tamil content survives larger system text scaling', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final p = await createProviders();
    await tester.pumpWidget(
      wrap(
        locale: const Locale('ta'),
        auth: p.auth,
        profile: p.profile,
        citizen: p.citizen,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('எனது சுயவிவரம்'), findsOneWidget);
    expect(find.text('சுயவிவரம் திருத்து'), findsOneWidget);
    expect(find.text('ஆவண அடிப்படையிலான சுயவிவரம்'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // Lays [label] out again through the same paragraph pipeline the button
  // text uses and counts the rendered lines at its on-screen width.
  int lineCountAt(WidgetTester tester, Finder label) {
    final paragraph = tester.renderObject<RenderParagraph>(label);
    final painter = TextPainter(
      text: TextSpan(
        text: tester.widget<Text>(label).data,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(tester.element(label)),
    )..layout(maxWidth: paragraph.size.width);
    final lines = painter.computeLineMetrics().length;
    painter.dispose();
    return lines;
  }

  testWidgets('action buttons stay within two lines in both locales', (
    tester,
  ) async {
    final p = await createProviders();
    await tester.pumpWidget(
      wrap(
        locale: const Locale('en'),
        auth: p.auth,
        profile: p.profile,
        citizen: p.citizen,
      ),
    );
    await tester.pumpAndSettle();
    expect(lineCountAt(tester, find.text('Edit Profile')), lessThanOrEqualTo(2));
    expect(
      lineCountAt(tester, find.text('Change Password')),
      lessThanOrEqualTo(2),
    );

    await tester.pumpWidget(
      wrap(
        locale: const Locale('ta'),
        auth: p.auth,
        profile: p.profile,
        citizen: p.citizen,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      lineCountAt(tester, find.text('சுயவிவரம் திருத்து')),
      lessThanOrEqualTo(2),
    );
    expect(
      lineCountAt(tester, find.text('கடவுச்சொல் மாற்று')),
      lessThanOrEqualTo(2),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Tamil action buttons stay side-by-side and stack at a narrow width',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final p = await createProviders();
      await tester.pumpWidget(
        wrap(
          locale: const Locale('ta'),
          auth: p.auth,
          profile: p.profile,
          citizen: p.citizen,
        ),
      );
      await tester.pumpAndSettle();

      final editLabel = find.text('சுயவிவரம் திருத்து');
      final changeLabel = find.text('கடவுச்சொல் மாற்று');
      expect(editLabel, findsOneWidget);
      expect(changeLabel, findsOneWidget);

      final editButton = find.ancestor(
        of: editLabel,
        matching: find.byType(ElevatedButton),
      );
      final changeButton = find.ancestor(
        of: changeLabel,
        matching: find.byType(OutlinedButton),
      );
      final editRect = tester.getRect(editButton);
      final changeRect = tester.getRect(changeButton);

      // Side-by-side: no horizontal overlap, equal widths, fully on screen.
      expect(editRect.right, lessThanOrEqualTo(changeRect.left + 0.5));
      expect(editRect.width, moreOrLessEquals(changeRect.width, epsilon: 4));
      final screen = tester.getRect(find.byType(Scaffold));
      expect(screen.contains(editRect.topLeft), isTrue);
      expect(screen.contains(changeRect.bottomRight), isTrue);

      // Narrow width: the icons stack above their labels so the Tamil words
      // get the button's full inner width and wrap at spaces only.
      final editIcon = find.descendant(
        of: editButton,
        matching: find.byIcon(Icons.edit_rounded),
      );
      final changeIcon = find.descendant(
        of: changeButton,
        matching: find.byIcon(Icons.lock_outline),
      );
      expect(editIcon, findsOneWidget);
      expect(changeIcon, findsOneWidget);
      expect(
        tester.getRect(editIcon).center.dy,
        lessThan(tester.getRect(editLabel).center.dy),
      );
      expect(
        tester.getRect(changeIcon).center.dy,
        lessThan(tester.getRect(changeLabel).center.dy),
      );

      expect(tester.takeException(), isNull);
    },
  );
}