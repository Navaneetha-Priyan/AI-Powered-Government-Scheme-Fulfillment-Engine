import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_states.dart';
import '../../models/application.dart';
import '../../providers/application_provider.dart';
import '../../routes/app_routes.dart';

class ApplicationHistoryScreen extends StatefulWidget {
  const ApplicationHistoryScreen({super.key});

  @override
  State<ApplicationHistoryScreen> createState() =>
      _ApplicationHistoryScreenState();
}

class _ApplicationHistoryScreenState extends State<ApplicationHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ApplicationProvider>().loadHistory(),
    );
  }

  @override
  Widget build(BuildContext context) => Consumer<ApplicationProvider>(
    builder: (context, provider, _) {
      return Scaffold(
        appBar: AppBar(title: const Text('My applications')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: provider.historyLoading && provider.history.isEmpty
                ? const AppLoadingView(message: 'Loading your applications...')
                : provider.errorMessage != null && provider.history.isEmpty
                ? AppErrorView(
                    message: provider.errorMessage!,
                    onRetry: provider.loadHistory,
                  )
                : provider.history.isEmpty
                ? const EmptyStateView(
                    message: 'No applications yet',
                    subtitle:
                        'Applications you prepare for schemes will appear here.',
                    icon: Icons.folder_open_outlined,
                  )
                : RefreshIndicator(
                    onRefresh: provider.loadHistory,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: provider.history.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final application = provider.history[index];
                        return _applicationCard(context, provider, application);
                      },
                    ),
                  ),
          ),
        ),
      );
    },
  );

  Widget _applicationCard(
    BuildContext context,
    ApplicationProvider provider,
    ApplicationRecord application,
  ) {
    final generated = application.status == 'generated';
    final resumable = !generated;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.application,
          arguments: {
            'schemeId': application.schemeId,
            'applicationId': application.id,
          },
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  generated
                      ? Icons.picture_as_pdf_outlined
                      : Icons.edit_document,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.schemeName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _statusLabel(application.status),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Created ${_date(application.createdAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (generated)
                IconButton(
                  tooltip: 'Download PDF',
                  onPressed: application.fileName == null
                      ? null
                      : () => _savePdf(context, provider, application),
                  icon: const Icon(Icons.download_outlined),
                )
              else if (resumable)
                const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }

  String _statusLabel(String status) => switch (status) {
    'draft' => 'Draft',
    'missing_information' => 'Needs information',
    'ready' => 'Ready for review',
    'generated' => 'PDF generated (not submitted)',
    'failed' => 'PDF generation failed',
    _ => status,
  };

  String _date(DateTime? value) {
    if (value == null) return 'Unknown';
    final local = value.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  Future<void> _savePdf(
    BuildContext context,
    ApplicationProvider provider,
    ApplicationRecord application,
  ) async {
    try {
      final path = await provider.savePdfFor(
        application.id,
        application.fileName!,
      );
      if (path != null && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('PDF saved to $path')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not download the PDF: $error')),
        );
      }
    }
  }
}
