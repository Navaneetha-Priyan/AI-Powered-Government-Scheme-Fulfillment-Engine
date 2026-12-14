import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets/app_states.dart';
import '../../models/application.dart';
import '../../models/document_intelligence.dart';
import '../../providers/application_provider.dart';
import '../../routes/app_routes.dart';

class ApplicationScreen extends StatefulWidget {
  const ApplicationScreen({
    super.key,
    required this.schemeId,
    this.applicationId,
  });
  final String schemeId;
  final String? applicationId;

  @override
  State<ApplicationScreen> createState() => _ApplicationScreenState();
}

class _ApplicationScreenState extends State<ApplicationScreen> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, dynamic> _draft = {};
  bool _editingGenerated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ApplicationProvider>().begin(
        widget.schemeId,
        applicationId: widget.applicationId,
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Consumer<ApplicationProvider>(
    builder: (context, provider, _) {
      if (provider.loading && provider.requirementsData == null) {
        return const Scaffold(
          body: AppLoadingView(message: 'Preparing your application...'),
        );
      }
      final requirements = provider.requirementsData;
      final application = provider.application;
      if (requirements == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Application')),
          body: AppErrorView(
            message:
                provider.errorMessage ?? 'Could not prepare the application.',
            onRetry: () => provider.begin(widget.schemeId),
          ),
        );
      }
      if (requirements.applicationType == 'automatic_entitlement') {
        return Scaffold(
          appBar: AppBar(title: _appBarTitle(requirements.schemeName)),
          body: _automaticEntitlementView(requirements),
        );
      }
      if (!requirements.available) {
        return Scaffold(
          appBar: AppBar(
            title: _appBarTitle(requirements.schemeName),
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
          body: _unavailableView(requirements),
        );
      }
      if (application == null) {
        return Scaffold(
          appBar: AppBar(title: Text(requirements.schemeName)),
          body: AppErrorView(
            message:
                provider.errorMessage ??
                'Could not load your application. Please try again.',
            onRetry: () => provider.begin(widget.schemeId),
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(
          title: _appBarTitle(requirements.schemeName),
          actions: [
            IconButton(
              tooltip: 'My applications',
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.applicationHistory),
              icon: const Icon(Icons.history),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(
                  'Review details',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Profile details are prefilled where available. Review or edit them before preparing your PDF.',
                ),
                const SizedBox(height: 16),
                _applicationGuidance(requirements),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: application.completionPercentage / 100,
                  minHeight: 6,
                ),
                const SizedBox(height: 4),
                Text('${application.completionPercentage}% complete'),
                if (application.missingRequired.isNotEmpty ||
                    application.fieldConflicts.isNotEmpty)
                  _reviewSummary(application, requirements.fields),
                if (provider.errorMessage != null)
                  Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(provider.errorMessage!),
                    ),
                  ),
                if (application.status == 'generated') ...[
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.task_alt),
                      title: const Text('PDF ready'),
                      subtitle: Text(
                        'Reference ${application.id} · Prepared for submission through the official scheme channel.',
                      ),
                    ),
                  ),
                  if (application.generatedAt != null)
                    Text('Prepared ${application.generatedAt!.toLocal()}'),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: provider.loading
                            ? null
                            : () => _preview(provider),
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Preview'),
                      ),
                      OutlinedButton.icon(
                        onPressed: provider.loading
                            ? null
                            : () => _showDownload(context, provider),
                        icon: const Icon(Icons.download_outlined),
                        label: const Text('Download'),
                      ),
                      OutlinedButton.icon(
                        onPressed: provider.loading
                            ? null
                            : () => _share(provider),
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('Share'),
                      ),
                      if (!_editingGenerated)
                        OutlinedButton.icon(
                          onPressed: () =>
                              setState(() => _editingGenerated = true),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                ..._fieldSections(requirements.fields).entries.map(
                  (section) => Card(
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(
                        section.key,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      children: section.value
                          .map(
                            (field) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: _field(
                                field,
                                application,
                                documents: provider.documents,
                                editable:
                                    field.editable &&
                                    (application.status != 'generated' ||
                                        _editingGenerated),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
                if (requirements.documents.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: ExpansionTile(
                      title: const Text('Required documents'),
                      children: requirements.documents
                          .map(
                            (document) => ListTile(
                              leading: const Icon(Icons.description_outlined),
                              title: Text(document),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
                if (requirements.instructions.isNotEmpty)
                  Card(
                    child: ExpansionTile(
                      title: const Text('Application instructions'),
                      children: requirements.instructions
                          .map(
                            (instruction) => ListTile(title: Text(instruction)),
                          )
                          .toList(),
                    ),
                  ),
                if (application.validationErrors.isNotEmpty)
                  ...application.validationErrors.entries.map((error) {
                    final fieldLabel = _fieldLabel(
                      error.key,
                      requirements.fields,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '$fieldLabel: ${error.value}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 12),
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
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              provider.loading ||
                                  (application.status == 'generated' &&
                                      !_editingGenerated)
                              ? null
                              : () => _save(provider),
                          icon: const Icon(Icons.save_outlined),
                          label: Text(
                            application.status == 'generated'
                                ? 'Save changes'
                                : 'Save draft',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed:
                              provider.loading ||
                                  (application.status == 'generated' &&
                                      !_editingGenerated)
                              ? null
                              : () => _generate(provider),
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          label: Text(
                            application.status == 'generated'
                                ? 'Prepare again'
                                : 'Prepare PDF',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _appBarTitle(String title) =>
      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis);

  Map<String, List<ApplicationField>> _fieldSections(
    List<ApplicationField> fields,
  ) {
    final sections = <String, List<ApplicationField>>{};
    for (final field in fields) {
      final name = field.section.isEmpty
          ? 'Application details'
          : field.section;
      sections.putIfAbsent(name, () => []).add(field);
    }
    return sections;
  }

  String _fieldLabel(String key, List<ApplicationField> fields) => fields
      .firstWhere(
        (field) => field.key == key,
        orElse: () => ApplicationField(
          key: key,
          label: key,
          required: false,
          source: 'manual',
        ),
      )
      .label;

  Widget _reviewSummary(
    CitizenApplication application,
    List<ApplicationField> fields,
  ) {
    final missing = application.missingRequired
        .map((key) => _fieldLabel(key, fields))
        .join(', ');
    final conflicts = application.fieldConflicts.keys
        .map((key) => _fieldLabel(key, fields))
        .join(', ');
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Before preparing your PDF',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Complete required details: $missing'),
            ],
            if (conflicts.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Review conflicting details: $conflicts'),
            ],
            const SizedBox(height: 4),
            const Text(
              'You can save your draft while completing these details.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _applicationGuidance(ApplicationRequirements requirements) => Card(
    color: Theme.of(context).colorScheme.tertiaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            requirements.disclaimer?.isNotEmpty == true
                ? requirements.disclaimer!
                : 'This is an application-assist worksheet, not an official '
                      'government form. It will not be submitted for you.',
          ),
          if (requirements.applyChannel?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text('Where to apply: ${requirements.applyChannel}'),
          ],
          if (requirements.officialUrl?.isNotEmpty == true)
            TextButton.icon(
              onPressed: () => _openOfficialLink(requirements.officialUrl!),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open official scheme page'),
            ),
        ],
      ),
    ),
  );

  Widget _automaticEntitlementView(ApplicationRequirements requirements) =>
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              const Icon(Icons.verified_outlined, size: 56),
              const SizedBox(height: 16),
              Text(
                requirements.availabilityMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (requirements.disclaimer?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                Text(requirements.disclaimer!, textAlign: TextAlign.center),
              ],
              if (requirements.applyChannel?.isNotEmpty == true) ...[
                const SizedBox(height: 16),
                Text('How to receive it: ${requirements.applyChannel}'),
              ],
              if (requirements.documents.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Documents or details to have available',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...requirements.documents.map(
                  (document) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.description_outlined),
                    title: Text(document),
                  ),
                ),
              ],
              if (requirements.officialUrl?.isNotEmpty == true)
                OutlinedButton.icon(
                  onPressed: () => _openOfficialLink(requirements.officialUrl!),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open official scheme page'),
                ),
            ],
          ),
        ),
      );

  Widget _unavailableView(ApplicationRequirements requirements) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ListView(
        padding: const EdgeInsets.all(24),
        shrinkWrap: true,
        children: [
          Icon(
            requirements.formType == 'external_portal'
                ? Icons.open_in_new
                : Icons.info_outline,
            size: 56,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            requirements.availabilityMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (requirements.description?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(requirements.description!, textAlign: TextAlign.center),
          ],
          if (requirements.formType == 'external_portal') ...[
            const SizedBox(height: 8),
            const Text(
              'Your application will be completed on the official portal; '
              'this app will not submit it for you.',
              textAlign: TextAlign.center,
            ),
          ],
          if (requirements.applyChannel?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text('Where to apply: ${requirements.applyChannel}'),
          ],
          if (requirements.officialUrl?.isNotEmpty == true &&
              requirements.applicationUrl == null)
            OutlinedButton.icon(
              onPressed: () => _openOfficialLink(requirements.officialUrl!),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open official scheme page'),
            ),
          if (requirements.applicationUrl != null) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _openOfficialLink(requirements.applicationUrl!),
              icon: const Icon(Icons.open_in_new),
              label: Text(
                requirements.formType == 'external_portal'
                    ? 'Continue to official application'
                    : 'Open official scheme portal',
              ),
            ),
          ],
          if (requirements.sourceUrl != null)
            OutlinedButton.icon(
              onPressed: () => _openOfficialLink(requirements.sourceUrl!),
              icon: const Icon(Icons.verified_outlined),
              label: const Text('View verified official source'),
            ),
          if (requirements.documents.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Documents listed for this scheme',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...requirements.documents.map(
              (document) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text(document),
              ),
            ),
          ],
          if (requirements.instructions.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Application instructions',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...requirements.instructions.map(
              (instruction) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(instruction),
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.applicationHistory),
            icon: const Icon(Icons.history),
            label: const Text('My applications'),
          ),
        ],
      ),
    ),
  );

  Future<void> _openOfficialLink(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The official link is invalid.')),
      );
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the official link.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open the official link: $error')),
        );
      }
    }
  }

  Widget _field(
    ApplicationField field,
    CitizenApplication application, {
    required List<CitizenDocument> documents,
    required bool editable,
  }) {
    final value = _draft.containsKey(field.key)
        ? _draft[field.key]
        : application.data[field.key];
    final content = switch (field.type) {
      'boolean' || 'checkbox' => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(field.label),
        subtitle: field.helpText.isEmpty ? null : Text(field.helpText),
        value: value == true || value?.toString() == 'true',
        onChanged: editable
            ? (checked) => setState(() => _draft[field.key] = checked)
            : null,
      ),
      'dropdown' || 'select' => DropdownButtonFormField<String>(
        initialValue: field.options.any((option) => option.value == value)
            ? value?.toString()
            : null,
        decoration: InputDecoration(
          labelText: '${field.label}${field.required ? ' *' : ''}',
          helperText: field.helpText.isEmpty ? null : field.helpText,
          border: const OutlineInputBorder(),
        ),
        items: field.options
            .map(
              (option) => DropdownMenuItem(
                value: option.value,
                child: Text(option.label),
              ),
            )
            .toList(),
        onChanged: editable
            ? (selected) {
                if (selected != null) {
                  setState(() => _draft[field.key] = selected);
                }
              }
            : null,
      ),
      'radio' => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${field.label}${field.required ? ' *' : ''}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Wrap(
            spacing: 8,
            children: field.options
                .map(
                  (option) => ChoiceChip(
                    label: Text(option.label),
                    selected: value?.toString() == option.value,
                    onSelected: editable
                        ? (selected) {
                            if (selected) {
                              setState(() => _draft[field.key] = option.value);
                            }
                          }
                        : null,
                  ),
                )
                .toList(),
          ),
          if (field.helpText.isNotEmpty) Text(field.helpText),
        ],
      ),
      'document_upload' => _documentField(field, value, documents, editable),
      'date' => InputDecorator(
        decoration: InputDecoration(
          labelText: '${field.label}${field.required ? ' *' : ''}',
          helperText: field.helpText.isEmpty ? null : field.helpText,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: InkWell(
          onTap: editable ? () => _selectDate(field, value) : null,
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1.2,
            child: Text(value?.toString() ?? 'Select date'),
          ),
        ),
      ),
      _ => _textField(field, value, editable),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [content, _conflictChoices(field, application, editable)],
      ),
    );
  }

  Widget _documentField(
    ApplicationField field,
    dynamic value,
    List<CitizenDocument> documents,
    bool editable,
  ) {
    final matching = field.matchingDocuments(documents);
    final selectedId = matching.any((document) => document.id == value)
        ? value?.toString()
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: selectedId,
          decoration: InputDecoration(
            labelText: '${field.label}${field.required ? ' *' : ''}',
            helperText: field.helpText.isEmpty ? null : field.helpText,
            border: const OutlineInputBorder(),
          ),
          items: matching
              .map(
                (document) => DropdownMenuItem(
                  value: document.id,
                  child: Text(document.fileName),
                ),
              )
              .toList(),
          onChanged: editable
              ? (selected) {
                  if (selected != null) {
                    setState(() => _draft[field.key] = selected);
                  }
                }
              : null,
        ),
        if (matching.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: editable
                  ? () async {
                      await Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.documents);
                      if (mounted) {
                        await context
                            .read<ApplicationProvider>()
                            .reloadDocuments();
                      }
                    }
                  : null,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload this document'),
            ),
          ),
      ],
    );
  }

  Widget _textField(ApplicationField field, dynamic value, bool editable) {
    final controller = _controllers.putIfAbsent(
      field.key,
      () => TextEditingController(text: value?.toString() ?? ''),
    );
    return TextField(
      controller: controller,
      readOnly: !editable,
      keyboardType: {
        'number': const TextInputType.numberWithOptions(decimal: true),
        'integer': TextInputType.number,
        'phone': TextInputType.phone,
        'email': TextInputType.emailAddress,
      }[field.type],
      maxLines: field.type == 'textarea' ? 3 : 1,
      decoration: InputDecoration(
        labelText: '${field.label}${field.required ? ' *' : ''}',
        helperText: field.helpText.isEmpty ? null : field.helpText,
        border: const OutlineInputBorder(),
      ),
      onChanged: (text) => _draft[field.key] = text.trim(),
    );
  }

  String _sourceDescription(String source) {
    if (source.startsWith('document.')) {
      final document = source
          .substring('document.'.length)
          .replaceAll('_', ' ');
      return 'Document: $document';
    }
    if (source.startsWith('land.')) return 'Land record';
    if (source.startsWith('citizen.') || source.startsWith('profile.')) {
      return 'Citizen profile';
    }
    return 'Entered manually';
  }

  Widget _conflictChoices(
    ApplicationField field,
    CitizenApplication application,
    bool editable,
  ) {
    final candidates = application.fieldConflicts[field.key];
    if (candidates is! List || candidates.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose the correct value to resolve this mismatch:',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        Wrap(
          spacing: 8,
          children: candidates.whereType<Map>().map((candidate) {
            final candidateValue = candidate['value']?.toString() ?? '';
            final candidateSource = candidate['source']?.toString() ?? 'source';
            return ChoiceChip(
              label: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Text(
                  '$candidateValue · ${_sourceDescription(candidateSource)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              selected:
                  (_draft[field.key] ?? application.data[field.key])
                      ?.toString() ==
                  candidateValue,
              onSelected: editable
                  ? (selected) {
                      if (!selected) return;
                      setState(() => _draft[field.key] = candidateValue);
                      final controller = _controllers[field.key];
                      if (controller != null) {
                        controller.value = TextEditingValue(
                          text: candidateValue,
                          selection: TextSelection.collapsed(
                            offset: candidateValue.length,
                          ),
                        );
                      }
                    }
                  : null,
            );
          }).toList(),
        ),
      ],
    );
  }

  Future<void> _selectDate(ApplicationField field, dynamic value) async {
    final current = DateTime.tryParse((value ?? '').toString());
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 20),
    );
    if (selected != null && mounted) {
      setState(() {
        _draft[field.key] =
            '${selected.year.toString().padLeft(4, '0')}-'
            '${selected.month.toString().padLeft(2, '0')}-'
            '${selected.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _save(ApplicationProvider provider) async {
    if (_draft.isEmpty) {
      if (mounted && _editingGenerated) {
        setState(() => _editingGenerated = false);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.application?.status == 'generated'
                  ? 'There are no changes to save.'
                  : 'Your draft is already saved.',
            ),
          ),
        );
      }
      return;
    }
    await provider.update(_draft);
    if (!mounted) return;
    if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
      return;
    }
    if (mounted && provider.errorMessage == null) {
      _draft.clear();
      setState(() => _editingGenerated = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application details saved.')),
      );
    }
  }

  Future<void> _showDownload(
    BuildContext context,
    ApplicationProvider provider,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final location = await provider.savePdf();
      if (!mounted || location == null) return;
      messenger.showSnackBar(SnackBar(content: Text('PDF saved to $location')));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not download the PDF. Please try again.'),
        ),
      );
    }
  }

  Future<void> _generate(ApplicationProvider provider) async {
    if (_draft.isNotEmpty) {
      await provider.update(_draft);
      if (!mounted) return;
      if (provider.errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
        return;
      }
      _draft.clear();
    }
    await provider.validate();
    final application = provider.application;
    if (!mounted) return;
    if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
      return;
    }
    if (application == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your application is not ready yet.')),
      );
      return;
    }
    if (application.missingRequired.isNotEmpty ||
        application.fieldConflicts.isNotEmpty) {
      final message = application.fieldConflicts.isNotEmpty
          ? 'Review the highlighted conflicting details before preparing the PDF.'
          : 'Complete the highlighted required details before preparing the PDF.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    final requirements = provider.requirementsData;
    if (requirements == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application form details are missing.')),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Review your details'),
        content: SizedBox(
          width: 520,
          height: MediaQuery.sizeOf(context).height * 0.55,
          child: ListView(
            children: [
              const Text(
                'Check the values below. The PDF is for review and does not submit an application.',
              ),
              const SizedBox(height: 8),
              ...requirements.fields.map((field) {
                final value = application.data[field.key];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(field.label),
                  subtitle: Text(
                    value == null || value.toString().isEmpty
                        ? 'Not provided'
                        : value.toString(),
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Go back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Create PDF'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await provider.generate();
    if (mounted &&
        provider.errorMessage == null &&
        provider.application?.status == 'generated') {
      setState(() => _editingGenerated = false);
    } else if (mounted && provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _preview(ApplicationProvider provider) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.9,
        child: PdfPreview(build: (_) => provider.pdfBytes()),
      ),
    );
  }

  Future<void> _share(ApplicationProvider provider) async {
    try {
      final bytes = await provider.pdfBytes();
      if (!mounted || bytes.isEmpty) return;
      await Printing.sharePdf(
        bytes: bytes,
        filename: provider.application?.fileName ?? 'application.pdf',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not share the PDF. Please try again.'),
        ),
      );
    }
  }
}
