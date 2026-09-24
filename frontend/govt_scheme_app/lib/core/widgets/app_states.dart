import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../localization/app_strings.dart';
import '../widgets/app_buttons.dart';

/// Stable keys for the pre-localized messages shown by the shared state
/// views below.
///
/// These views are reused from several screens (including widget tests that
/// pump screens without registering the localization delegates), so callers
/// pass a key instead of embedding a locale-specific string. The widget
/// resolves the key through [AppLocalizations] and falls back to the exact
/// English text the UI showed before localization, which keeps existing
/// tests green. Raw backend/dynamic strings keep travelling through
/// [AppErrorView.message] and are beautified by [AppStrings.friendlyError].
enum AppMessageKey {
  /// "Loading schemes..." on the Browse Schemes list.
  schemesLoading,

  /// "Loading scheme details..." on the Scheme Details screen.
  schemeDetailsLoading,

  /// Generic English-neutral loading state (e.g. inline eligibility checks).
  /// Callers that need a screen-specific sentence should use one of the
  /// dedicated keys so Tamil can pick the natural phrasing.
  genericLoading,

  /// "No schemes found" empty state on the Browse Schemes list.
  noSchemesFound,
}

/// Resolves [key] to the active locale's text, falling back to the
/// pre-localization English copy when localizations are unavailable
/// (e.g. bare widget tests).
String resolveAppMessage(AppMessageKey key, AppLocalizations? l10n) {
  switch (key) {
    case AppMessageKey.schemesLoading:
      return l10n?.loadingSchemes ?? 'Loading schemes...';
    case AppMessageKey.schemeDetailsLoading:
      return l10n?.loadingSchemeDetails ?? 'Loading scheme details...';
    case AppMessageKey.genericLoading:
      return l10n?.checkingEligibility ?? 'Checking eligibility...';
    case AppMessageKey.noSchemesFound:
      return l10n?.noSchemesFound ?? 'No schemes found';
  }
}

class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.message, this.messageKey});

  /// Explicit message. Defaults to [AppStrings.loadingInformation] so every
  /// existing call site keeps compiling and behaving exactly as before.
  final String? message;

  /// Pre-localized alternative to [message]. Takes precedence when set.
  final AppMessageKey? messageKey;

  @override
  Widget build(BuildContext context) {
    // Null-safe: widget tests (and any embedder) may build this view without
    // registering the AppLocalizations delegate. The running application
    // always registers it, so the localized label is what users see.
    final l10n = AppLocalizations.of(context);
    final text = messageKey != null
        ? resolveAppMessage(messageKey!, l10n)
        : (message ?? AppStrings.loadingInformation);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 42,
            width: 42,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            softWrap: true,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    this.message = '',
    this.messageKey,
    this.onRetry,
    this.subtitle,
    this.icon,
  });

  /// Raw message (usually a backend error), beautified by
  /// [AppStrings.friendlyError]. Ignored when [messageKey] is set.
  final String message;

  /// Pre-localized alternative to [message]. Takes precedence when set.
  final AppMessageKey? messageKey;
  final VoidCallback? onRetry;

  /// Optional second line rendered under the main message (e.g. a hint that
  /// belongs to the caller screen's context). The caller owns its text;
  /// pass a localized string via [AppLocalizations].
  final String? subtitle;

  /// Optional icon override for the error visual.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // Null-safe: widget tests (and any embedder) may build this view without
    // registering the AppLocalizations delegate. The running application
    // always registers it, so the localized label is what users see.
    final l10n = AppLocalizations.of(context);
    final text = messageKey != null
        ? resolveAppMessage(messageKey!, l10n)
        : AppStrings.friendlyError(message);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon ?? Icons.cloud_off_rounded,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              softWrap: true,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                softWrap: true,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              PrimaryButton(
                label: l10n?.tryAgain ?? AppStrings.retry,
                onPressed: onRetry,
                icon: Icons.refresh_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.message,
    this.subtitle,
    this.icon = Icons.inbox_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 96,
              width: 96,
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.secondary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 52,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              PrimaryButton(
                label: actionLabel!,
                onPressed: onAction,
                icon: Icons.arrow_forward_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
