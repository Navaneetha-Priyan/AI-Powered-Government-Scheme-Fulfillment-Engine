import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../core/presentation/eligibility_presenter.dart';
import '../../core/utils/evidence_mapping.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/presentation_text.dart';
import '../../core/widgets/app_states.dart';
import '../../models/eligibility.dart';
import '../../models/government_scheme.dart';
import '../../providers/eligibility_provider.dart';
import '../../providers/scheme_provider.dart';
import '../../routes/app_routes.dart';
import '../recommendations/widgets/citizen_rule_list.dart';

/// Human-readable document labels from the centralized evidence mapping —
/// raw snake_case requirement keys are never shown to citizens.
List<String> checkHumanizedDocuments(
  EligibilityCheck check, {
  String languageCode = 'en',
}) {
  final labels = <String>[];
  for (final doc in check.requiredDocuments) {
    final label = humanizeEvidenceRequirement(
      doc.trim().toLowerCase(),
      languageCode: languageCode,
    );
    if (label.isNotEmpty && !labels.contains(label)) labels.add(label);
  }
  return labels;
}

/// Resolves the localized "About this scheme" fallback shown when no curated
/// content exists. Raw PDF extraction is still never used as a fallback.
String _aboutFallback(AppLocalizations l10n) => l10n.schemeAboutFallback;

class SchemeDetailScreen extends StatefulWidget {
  const SchemeDetailScreen({super.key, required this.schemeId});

  final String schemeId;

  @override
  State<SchemeDetailScreen> createState() => _SchemeDetailScreenState();
}

class _SchemeDetailScreenState extends State<SchemeDetailScreen> {
  int? _loadedEligibilityVersion;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await Future.wait<void>([
      context.read<SchemeProvider>().loadSchemeDetail(widget.schemeId),
      _loadEligibility(),
    ]);
  }

  Future<void> _loadEligibility({bool refresh = false}) async {
    final provider = context.read<EligibilityProvider>();
    _loadedEligibilityVersion = provider.cacheVersion;
    await provider.loadEligibility(widget.schemeId, refresh: refresh);
  }

  /// "About this scheme": curated presentation text only. The legacy raw
  /// `description` column (PDF extraction) is NEVER used as a fallback.
  String _aboutText(GovernmentScheme scheme, AppLocalizations l10n) =>
      scheme.cleanAbout ?? _aboutFallback(l10n);

  /// "What you get": validated curated benefit bullets. When none exist the
  /// section is omitted entirely — raw extraction is never displayed.
  List<String> _benefitsBullets(GovernmentScheme scheme) =>
      scheme.cleanBenefits;

  @override
  Widget build(BuildContext context) {
    return Consumer2<SchemeProvider, EligibilityProvider>(
      builder: (context, schemeProvider, eligibilityProvider, _) {
        final l10n = AppLocalizations.of(context)!;
        if (_loadedEligibilityVersion != eligibilityProvider.cacheVersion &&
            !eligibilityProvider.isLoadingScheme(widget.schemeId)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _loadEligibility(refresh: true);
            }
          });
        }

        final selected = schemeProvider.schemeById(widget.schemeId);
        if (selected == null && schemeProvider.isLoading) {
          return const Scaffold(
            body: AppLoadingView(
              messageKey: AppMessageKey.schemeDetailsLoading,
            ),
          );
        }

        if (selected == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.schemeDetails)),
            body: AppErrorView(
              message: schemeProvider.errorMessage ?? '',
              onRetry: _load,
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              selected.displayTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  // "About this scheme": curated presentation text only. Raw PDF
                  // extraction (the legacy `description` column) is never used as a
                  // fallback; the safe fallback text is shown instead.
                  _InfoSection(
                    title: l10n.aboutThisScheme,
                    body: _aboutText(selected, l10n),
                  ),
                  _EligibilitySection(
                    eligibility: eligibilityProvider.eligibilityFor(
                      widget.schemeId,
                    ),
                    isLoading: eligibilityProvider.isLoadingScheme(
                      widget.schemeId,
                    ),
                    errorMessage: eligibilityProvider.errorFor(widget.schemeId),
                    onRefresh: () => _loadEligibility(refresh: true),
                  ),
                  if (selected.cleanWhoItIsFor != null)
                    _InfoSection(
                      title: l10n.whoThisIsFor,
                      body: selected.cleanWhoItIsFor!,
                    ),
                  if (selected.cleanEligibilitySummary != null)
                    _InfoSection(
                      title: l10n.eligibilityCriteria,
                      body: selected.cleanEligibilitySummary!,
                    ),
                  if (selected.cleanDocuments.isNotEmpty)
                    _InfoSection(
                      title: l10n.documentsYouMayNeed,
                      body: selected.cleanDocuments.join('\n'),
                    ),
                  // "What you get": only rendered when curated, validated benefit
                  // bullets exist. Raw PDF benefits are never displayed, and an
                  // empty list omits the section entirely.
                  if (_benefitsBullets(selected).isNotEmpty)
                    _InfoSection(
                      title: l10n.whatYouGet,
                      body: _benefitsBullets(
                        selected,
                      ).map((benefit) => '• $benefit').join('\n'),
                    ),
                  if (selected.cleanApplication.isNotEmpty)
                    _InfoSection(
                      title: l10n.howToApply,
                      body: selected.cleanApplication.join('\n'),
                    ),
                  _InfoSection(
                    title: l10n.department,
                    body: localizedAdministrativeValue(
                      selected.department,
                      Localizations.localeOf(context).languageCode,
                    ),
                  ),
                  _InfoSection(
                    title: l10n.state,
                    body:
                        localizedAdministrativeValue(
                          selected.state,
                          Localizations.localeOf(context).languageCode,
                        ).isEmpty
                        ? l10n.allIndia
                        : localizedAdministrativeValue(
                            selected.state,
                            Localizations.localeOf(context).languageCode,
                          ),
                  ),
                  _InfoSection(
                    title: l10n.lastUpdated,
                    body: AppFormatters.displayDateTime(
                      selected.updatedAt ?? selected.createdAt,
                    ),
                  ),
                  if (selected.officialLink != null)
                    _InfoSection(
                      title: l10n.officialLink,
                      body: selected.officialLink!,
                    ),
                  if (selected.sourceDocument != null)
                    _InfoSection(
                      title: l10n.sourceDocument,
                      body: selected.sourceDocument!,
                    ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).pushNamed(
                        AppRoutes.application,
                        arguments: widget.schemeId,
                      ),
                      icon: const Icon(Icons.edit_document),
                      label: Text(l10n.apply),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EligibilitySection extends StatelessWidget {
  const _EligibilitySection({
    required this.eligibility,
    required this.isLoading,
    required this.errorMessage,
    required this.onRefresh,
  });

  final EligibilityCheck? eligibility;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (isLoading && eligibility == null) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppLoadingView(messageKey: AppMessageKey.genericLoading),
        ),
      );
    }

    if (eligibility == null && errorMessage != null) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppErrorView(message: errorMessage!, onRetry: onRefresh),
        ),
      );
    }

    if (eligibility == null) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: EmptyStateView(
            message: l10n.eligibilityNotCheckedYet,
            subtitle: l10n.refreshToEvaluate,
            icon: Icons.fact_check_outlined,
            actionLabel: l10n.checkEligibility,
            onAction: onRefresh,
          ),
        ),
      );
    }

    final result = eligibility!;
    if (result.totalRules == 0) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: EmptyStateView(
            message: l10n.noEligibilityRulesFound,
            subtitle: l10n.refreshAfterUpdatingProfile,
            icon: Icons.rule_folder_outlined,
            actionLabel: l10n.refreshEligibility,
            onAction: onRefresh,
          ),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    // Citizen-facing presentation: raw percentages, rule internals
    // ("Expected: true / Current: true") and log-style reasoning are
    // replaced with structured, human-readable content.
    final languageCode = Localizations.localeOf(context).languageCode;
    final presentation = EligibilityPresentationPresenter(
      languageCode: languageCode,
    ).present(result);
    final statusColor = switch (presentation.status) {
      EligibilityStatus.eligible => const Color(0xFF16803C),
      EligibilityStatus.notEligible => colorScheme.error,
      EligibilityStatus.insufficientInformation => colorScheme.tertiary,
      EligibilityStatus.manualReviewRequired => colorScheme.secondary,
      EligibilityStatus.unknown => colorScheme.outline,
    };
    final counts = result.mandatoryConditionCounts;
    final progress = counts == null || counts.total == 0
        ? null
        : counts.passed / counts.total;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.yourEligibility,
                    style: Theme.of(context).textTheme.titleLarge,
                    softWrap: true,
                  ),
                ),
                IconButton(
                  tooltip: l10n.refreshEligibility,
                  onPressed: isLoading ? null : onRefresh,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  avatar: Icon(
                    presentation.status == EligibilityStatus.eligible
                        ? Icons.check_circle_rounded
                        : presentation.status ==
                              EligibilityStatus.insufficientInformation
                        ? Icons.help_outline_rounded
                        : presentation.status == EligibilityStatus.notEligible
                        ? Icons.cancel_rounded
                        : Icons.fact_check_outlined,
                    color: statusColor,
                  ),
                  side: BorderSide(color: statusColor),
                  backgroundColor: statusColor.withValues(alpha: 0.12),
                  label: Text(presentation.statusLabel, softWrap: true),
                ),
                Chip(
                  avatar: Icon(
                    result.applicationReady
                        ? Icons.task_alt_rounded
                        : Icons.pending_actions_rounded,
                    color: result.applicationReady
                        ? colorScheme.primary
                        : colorScheme.tertiary,
                  ),
                  label: Text(
                    result.applicationReady
                        ? l10n.applicationReady
                        : l10n.actionNeeded,
                    softWrap: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (presentation.conditionSummary != null) ...[
              Text(
                presentation.conditionSummary!,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress, minHeight: 10),
              const SizedBox(height: 16),
            ],
            // The backend `reasoning` field is an internal log string
            // ("SMAM: Not Eligible | Matched: land_record, ... | 7%") and is
            // intentionally never rendered to citizens.
            CitizenRuleList(
              title: l10n.whyThisMayBeUseful,
              passed: presentation.whyYouMatch,
              missingDocuments: const [],
              missingInformation: const [],
              emptyText: l10n.checkBackAfterUpdating,
            ),
            CitizenRuleList(
              title: l10n.whatInformationIsMissing,
              passed: const [],
              missingDocuments: presentation.missingDocuments,
              missingInformation: presentation.missingInformation,
              emptyText: l10n.nothingMissingProfileCovers,
            ),
            _TextList(
              title: l10n.documentsYouMayNeed,
              items: checkHumanizedDocuments(
                result,
                languageCode: Localizations.localeOf(context).languageCode,
              ),
              emptyText: l10n.noDocumentsListedForScheme,
            ),
          ],
        ),
      ),
    );
  }
}

class _TextList extends StatelessWidget {
  const _TextList({
    required this.title,
    required this.items,
    required this.emptyText,
  });

  final String title;
  final List<String> items;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return _ListBlock(
      title: title,
      emptyText: emptyText,
      children: items.map((item) {
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.description_outlined),
          title: Text(item),
        );
      }).toList(),
    );
  }
}

class _ListBlock extends StatelessWidget {
  const _ListBlock({
    required this.title,
    required this.children,
    required this.emptyText,
  });

  final String title;
  final List<Widget> children;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          if (children.isEmpty)
            Text(emptyText, style: Theme.of(context).textTheme.bodyMedium)
          else
            ...children,
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(body, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
