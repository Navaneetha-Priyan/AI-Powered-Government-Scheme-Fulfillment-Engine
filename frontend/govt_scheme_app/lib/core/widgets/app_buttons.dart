import 'package:flutter/material.dart';

/// Icon size used inside the app's buttons.
const double _kButtonIconSize = 24;

/// Horizontal gap between the icon and the label inside the app's buttons.
const double _kButtonIconGap = 10;

/// Vertical gap between the icon and the label when a narrow button stacks
/// them instead of placing them side by side.
const double _kButtonStackedGap = 6;

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(
              height: 26,
              width: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: Colors.white,
              ),
            )
          : _AdaptiveButtonContent(icon: icon, label: label),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: _AdaptiveButtonContent(icon: icon, label: label),
    );
  }
}

/// Responsive icon + label layout shared by [PrimaryButton] and
/// [SecondaryButton].
///
/// * Inline (the default): the icon sits left of the label and the label
///   wraps on word boundaries — the existing English design, kept whenever
///   it fits.
/// * Stacked: chosen only when the label's longest word cannot fit beside
///   the icon (e.g. a long Tamil word inside a half-width side-by-side
///   button on a small phone). The label then gets the button's full inner
///   width, so it wraps at spaces instead of being broken mid-word across
///   three or four lines.
///
/// Heights stay content-driven: the theme's button minimum height applies
/// and taller wrapped content simply grows the button. No font size is
/// changed and no dimensions are device-specific.
class _AdaptiveButtonContent extends StatelessWidget {
  const _AdaptiveButtonContent({required this.icon, required this.label});

  final IconData? icon;
  final String label;

  static double _textWidth(
    String text,
    TextStyle style,
    TextScaler textScaler,
    TextDirection textDirection,
  ) {
    if (text.isEmpty) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  double _longestWordWidth(
    TextStyle style,
    TextScaler textScaler,
    TextDirection textDirection,
  ) {
    var longest = 0.0;
    for (final word in label.split(RegExp(r'\s+'))) {
      final width = _textWidth(word, style, textScaler, textDirection);
      if (width > longest) longest = width;
    }
    return longest;
  }

  @override
  Widget build(BuildContext context) {
    // Inside the button, DefaultTextStyle carries the themed button text
    // style (size/weight), so measurements match what is actually painted.
    final style = DefaultTextStyle.of(context).style;
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final labelText = Text(label, textAlign: TextAlign.center);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final iconReserve =
            icon == null ? 0.0 : _kButtonIconSize + _kButtonIconGap;
        final fitsInline = maxWidth.isFinite &&
            _longestWordWidth(style, textScaler, textDirection) +
                    iconReserve <=
                maxWidth;

        if (fitsInline || !maxWidth.isFinite) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              if (icon != null) ...[
                Icon(icon, size: _kButtonIconSize),
                const SizedBox(width: _kButtonIconGap),
              ],
              Flexible(child: labelText),
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: _kButtonIconSize),
              const SizedBox(height: _kButtonStackedGap),
            ],
            labelText,
          ],
        );
      },
    );
  }
}
