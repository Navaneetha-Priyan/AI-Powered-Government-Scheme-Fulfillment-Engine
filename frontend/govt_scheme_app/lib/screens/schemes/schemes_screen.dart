import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/presentation_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/widgets/app_states.dart';
import '../../providers/scheme_provider.dart';
import '../../routes/app_routes.dart';
import 'scheme_detail_screen.dart';

class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key});

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _filtersExpanded = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _load() async {
    final provider = context.read<SchemeProvider>();
    if (_searchController.text != provider.query) {
      _searchController.value = TextEditingValue(
        text: provider.query,
        selection: TextSelection.collapsed(offset: provider.query.length),
      );
    }
    if (!provider.hasLoaded) {
      try {
        await provider.loadSchemes();
      } catch (_) {}
    }
  }

  Future<void> _refresh() async {
    await context.read<SchemeProvider>().loadSchemes(refresh: true);
  }

  Future<void> _loadMore() async {
    await context.read<SchemeProvider>().loadSchemes(append: true);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SchemeProvider>(
      builder: (context, provider, _) {
        final l10n = AppLocalizations.of(context)!;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.schemeDiscovery),
            actions: [
              IconButton(
                tooltip: 'My applications',
                onPressed: () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.applicationHistory),
                icon: const Icon(Icons.history),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: provider.search,
                      decoration: InputDecoration(
                        hintText: l10n.searchSchemes,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isEmpty
                            ? IconButton(
                                icon: const Icon(Icons.tune_rounded),
                                tooltip: l10n.filters,
                                onPressed: () => setState(
                                  () => _filtersExpanded = !_filtersExpanded,
                                ),
                              )
                            : IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                tooltip: l10n.clear,
                                onPressed: () {
                                  _searchController.clear();
                                  provider.search('');
                                },
                              ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  if (_filtersExpanded)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _FilterChip(
                            label: l10n.category,
                            value: provider.filters.category,
                            onTap: () => _showFilterSheet(provider),
                          ),
                          _FilterChip(
                            label: l10n.state,
                            value: provider.filters.state,
                            onTap: () => _showFilterSheet(provider),
                          ),
                          _FilterChip(
                            label: l10n.departmentLabel,
                            value: provider.filters.department,
                            onTap: () => _showFilterSheet(provider),
                          ),
                          _FilterChip(
                            label: l10n.status,
                            value: provider.filters.eligibilityStatus,
                            onTap: () => _showFilterSheet(provider),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: provider.isLoading && provider.schemes.isEmpty
                        ? const AppLoadingView(
                            messageKey: AppMessageKey.schemesLoading,
                          )
                        : provider.errorMessage != null &&
                              provider.schemes.isEmpty
                        ? AppErrorView(
                            message: provider.errorMessage!,
                            onRetry: () => provider.loadSchemes(refresh: true),
                          )
                        : provider.schemes.isEmpty
                        ? EmptyStateView(
                            message: l10n.noSchemesFound,
                            subtitle: l10n.tryDifferentKeywordOrFilter,
                            icon: Icons.description_outlined,
                          )
                        : RefreshIndicator(
                            onRefresh: _refresh,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount:
                                  provider.schemes.length +
                                  (provider.hasMore ? 1 : 0),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                if (index == provider.schemes.length) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Center(
                                      child: provider.isLoadingMore
                                          ? const CircularProgressIndicator()
                                          : TextButton(
                                              onPressed: _loadMore,
                                              child: Text(
                                                  l10n.loadMore,
                                                  softWrap: true,
                                                  textAlign: TextAlign.center,
                                                ),
                                            ),
                                    ),
                                  );
                                }

                                final scheme = provider.schemes[index];
                                return Card(
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(16),
                                    title: Text(
                                      scheme.displayTitle,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 8),
                                        // Curated short description only. The
                                        // raw `description` column (PDF
                                        // extraction) is never displayed.
                                        // When no clean text exists the
                                        // localized fallback below is shown;
                                        // the data contract and the
                                        // presentation-hardening rule
                                        // ("hide, never leak raw text")
                                        // stay exactly as before.
                                        Text(
                                          scheme.cleanShortDescription ??
                                              l10n.schemeAboutFallback,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          softWrap: true,
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: [
                                            Chip(
                                              label: Text(localizedAdministrativeValue(
                                                scheme.category,
                                                Localizations.localeOf(context)
                                                    .languageCode,
                                              )),
                                            ),
                                            Chip(
                                              label: Text(localizedAdministrativeValue(
                                                scheme.department,
                                                Localizations.localeOf(context)
                                                    .languageCode,
                                              )),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                    onTap: () {
                                      provider.selectScheme(scheme.id);
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => SchemeDetailScreen(
                                            schemeId: scheme.id,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showFilterSheet(SchemeProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    final categoryController = TextEditingController(
      text: provider.filters.category ?? '',
    );
    final stateController = TextEditingController(
      text: provider.filters.state ?? '',
    );
    final departmentController = TextEditingController(
      text: provider.filters.department ?? '',
    );
    final statusController = TextEditingController(
      text: provider.filters.eligibilityStatus ?? '',
    );

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.filters, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                TextField(
                  controller: categoryController,
                  decoration: InputDecoration(labelText: l10n.category),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: stateController,
                  decoration: InputDecoration(labelText: l10n.state),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: departmentController,
                  decoration: InputDecoration(labelText: l10n.departmentLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: statusController,
                  decoration: InputDecoration(
                    labelText: l10n.eligibilityStatus,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(sheetContext);
                          await provider.clearFilters();
                        },
                        child: Text(
                          l10n.clear,
                          softWrap: true,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          Navigator.pop(sheetContext);
                          await provider.setFilters(
                            category: categoryController.text.trim(),
                            state: stateController.text.trim(),
                            department: departmentController.text.trim(),
                            eligibilityStatus: statusController.text.trim(),
                          );
                        },
                        child: Text(
                          l10n.apply,
                          softWrap: true,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    } finally {
      categoryController.dispose();
      stateController.dispose();
      departmentController.dispose();
      statusController.dispose();
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(value == null || value!.isEmpty ? label : '$label: $value'),
      onPressed: onTap,
      avatar: const Icon(Icons.filter_list_rounded, size: 18),
    );
  }
}
