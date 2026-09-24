import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

/// Theme font size for bottom navigation labels (see AppTheme).
const double kNavigationBarLabelFontSize = 14;

/// Readable floor for the auto-shrunk navigation label font size.
///
/// Labels shrink only as far as needed to fit the available slot width;
/// the application's global typography is never changed.
const double kNavigationBarLabelMinFontSize = 9.5;

/// Mirrors NavigationBar's internal `_kMaxLabelTextScaleFactor`.
const double kNavigationBarLabelMaxTextScale = 1.3;

/// Measures [label] laid out on a single line at [fontSize].
///
/// Replicates how `NavigationDestination` renders its label: the label's
/// `Text` runs under `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)`,
/// so the effective scale factor is clamped to 1.3 before measuring.
double navigationBarLabelWidth(
  String label,
  double fontSize,
  TextScaler textScaler,
) {
  final double factor =
      (textScaler.scale(fontSize) / fontSize)
          .clamp(0.0, kNavigationBarLabelMaxTextScale)
          .toDouble();
  final painter = TextPainter(
    text: TextSpan(
      text: label,
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
    ),
    textScaler: TextScaler.linear(factor),
    maxLines: 1,
    textDirection: TextDirection.ltr,
  )..layout();
  final double width = painter.width;
  painter.dispose();
  return width;
}

/// Returns the largest font size at which every label in [labels] fits on a
/// single line inside its equal-width destination slot of a navigation bar
/// that is [availableWidth] wide.
///
/// [NavigationBar] gives each destination `width / destinations.length` via
/// `Expanded`, and renders the label with plain `Text` (no `maxLines` /
/// overflow control), so longer localized labels — e.g. Tamil
/// "அமைப்புகள்" — wrap mid-word and visually break. This measures the
/// labels with the same text scaling rules NavigationBar applies and shrinks
/// the shared label font size (never below [kNavigationBarLabelMinFontSize],
/// never above the theme size) until every label fits on one line.
double fitNavigationBarLabelFontSize({
  required List<String> labels,
  required double availableWidth,
  required TextScaler textScaler,
}) {
  if (labels.isEmpty || !availableWidth.isFinite || availableWidth <= 0) {
    return kNavigationBarLabelFontSize;
  }
  // Small safety margin guards against sub-pixel measurement differences.
  final double usableWidth = availableWidth / labels.length - 1;
  if (usableWidth <= 0) return kNavigationBarLabelMinFontSize;

  for (
    double fontSize = kNavigationBarLabelFontSize;
    fontSize > kNavigationBarLabelMinFontSize;
    fontSize -= 0.25
  ) {
    final fits = labels.every(
      (label) =>
          navigationBarLabelWidth(label, fontSize, textScaler) <= usableWidth,
    );
    if (fits) return fontSize;
  }
  return kNavigationBarLabelMinFontSize;
}

/// The app's bottom navigation bar.
///
/// Behaves exactly like a themed `NavigationBar` (same icons, indicator,
/// selected-state styling, semantics and SafeArea behavior), except that the
/// localized labels are measured against the available per-destination width
/// so they scale down within their own slot instead of wrapping mid-word.
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [l10n.home, l10n.documents, l10n.profile, l10n.settings];

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        final double fontSize = constraints.hasBoundedWidth &&
                maxWidth.isFinite
            ? fitNavigationBarLabelFontSize(
                labels: labels,
                availableWidth: maxWidth,
                textScaler: MediaQuery.textScalerOf(context),
              )
            : kNavigationBarLabelFontSize;

        return NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: labels[0],
            ),
            NavigationDestination(
              icon: const Icon(Icons.folder_copy_outlined),
              selectedIcon: const Icon(Icons.folder_copy_rounded),
              label: labels[1],
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person_rounded),
              label: labels[2],
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: labels[3],
            ),
          ],
        );
      },
    );
  }
}