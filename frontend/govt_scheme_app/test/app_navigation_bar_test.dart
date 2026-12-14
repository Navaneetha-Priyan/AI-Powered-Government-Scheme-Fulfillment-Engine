import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/core/widgets/app_navigation_bar.dart';
import 'package:govt_scheme_app/l10n/generated/app_localizations.dart';

void main() {
  const taLabels = ['முகப்பு', 'ஆவணங்கள்', 'சுயவிவரம்', 'அமைப்புகள்'];
  const enLabels = ['Home', 'Documents', 'Profile', 'Settings'];

  Widget buildBar({
    required Locale locale,
    required ValueChanged<int> onDestinationSelected,
    int selectedIndex = 0,
  }) {
    return MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        bottomNavigationBar: AppBottomNavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
        ),
        body: const SizedBox.shrink(),
      ),
    );
  }

  group('fitNavigationBarLabelFontSize', () {
    test('keeps the default size when all labels fit', () {
      final size = fitNavigationBarLabelFontSize(
        labels: enLabels,
        availableWidth: 1200,
        textScaler: TextScaler.linear(1.0),
      );
      expect(size, 14.0);
    });

    test('scales down on narrow bars but stays within accessible bounds', () {
      final size = fitNavigationBarLabelFontSize(
        labels: taLabels,
        availableWidth: 360,
        textScaler: TextScaler.linear(1.0),
      );
      expect(size, lessThanOrEqualTo(14.0));
      expect(size, greaterThanOrEqualTo(9.5));
    });

    test('scales down further when system text scaling grows', () {
      final scale1 = fitNavigationBarLabelFontSize(
        labels: taLabels,
        availableWidth: 600,
        textScaler: TextScaler.linear(1.0),
      );
      final scale2 = fitNavigationBarLabelFontSize(
        labels: taLabels,
        availableWidth: 600,
        textScaler: TextScaler.linear(1.3),
      );
      expect(scale2, lessThanOrEqualTo(scale1));
    });

    test('clamps effective text scaling to the NavigationBar limit of 1.3', () {
      // An extreme system scale must not shrink labels further than the
      // clamp NavigationBar itself applies (maxScaleFactor 1.3).
      final size = fitNavigationBarLabelFontSize(
        labels: taLabels,
        availableWidth: 800,
        textScaler: TextScaler.linear(10.0),
      );
      expect(size, 14.0);
    });

    test('a wider bar never selects a smaller size than a narrower bar', () {
      final narrow = fitNavigationBarLabelFontSize(
        labels: taLabels,
        availableWidth: 400,
        textScaler: TextScaler.linear(1.0),
      );
      final wide = fitNavigationBarLabelFontSize(
        labels: taLabels,
        availableWidth: 1000,
        textScaler: TextScaler.linear(1.0),
      );
      expect(wide, greaterThanOrEqualTo(narrow));
    });

    test('chosen size keeps every label on one line when above the floor', () {
      const barWidth = 500.0;
      final size = fitNavigationBarLabelFontSize(
        labels: taLabels,
        availableWidth: barWidth,
        textScaler: TextScaler.linear(1.0),
      );
      if (size > 9.5) {
        final destinationWidth = barWidth / taLabels.length;
        for (final label in taLabels) {
          final painter = TextPainter(
            text: TextSpan(
              text: label,
              style: TextStyle(fontSize: size, fontWeight: FontWeight.w700),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
          )..layout();
          expect(painter.width, lessThanOrEqualTo(destinationWidth - 1));
        }
      }
    });
  });

  group('AppBottomNavigationBar rendering', () {
    testWidgets('renders all four Tamil labels without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildBar(locale: const Locale('ta'), onDestinationSelected: (_) {}),
      );
      await tester.pumpAndSettle();

      for (final label in taLabels) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byType(NavigationDestination), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders all four English labels without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildBar(locale: const Locale('en'), onDestinationSelected: (_) {}),
      );
      await tester.pumpAndSettle();

      for (final label in enLabels) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping a Tamil destination reports its index', (
      tester,
    ) async {
      int? selected;
      await tester.pumpWidget(
        buildBar(
          locale: const Locale('ta'),
          onDestinationSelected: (index) => selected = index,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('சுயவிவரம்'));
      await tester.pumpAndSettle();

      expect(selected, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tamil labels survive a narrow phone width without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildBar(locale: const Locale('ta'), onDestinationSelected: (_) {}),
      );
      await tester.pumpAndSettle();

      for (final label in taLabels) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tamil labels survive larger system text scaling', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(
        buildBar(locale: const Locale('ta'), onDestinationSelected: (_) {}),
      );
      await tester.pumpAndSettle();

      for (final label in taLabels) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  });
}