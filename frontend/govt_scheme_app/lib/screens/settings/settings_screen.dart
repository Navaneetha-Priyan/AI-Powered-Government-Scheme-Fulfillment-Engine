import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/cards.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.showBackButton = true});

  final bool showBackButton;

  void _showLanguagePicker(BuildContext context, AppProvider appProvider) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext)!;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(l10n.language),
                leading: const Icon(Icons.language_rounded),
              ),
              const Divider(height: 1),
              RadioGroup<String>(
                groupValue: appProvider.locale.languageCode,
                onChanged: (value) {
                  Navigator.of(sheetContext).pop();
                  if (value != null) {
                    appProvider.setLocale(Locale(value));
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<String>(
                      value: 'en',
                      title: Text(l10n.languageEnglish),
                    ),
                    RadioListTile<String>(
                      value: 'ta',
                      title: Text(l10n.languageTamil),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AppProvider, AuthProvider>(
      builder: (context, appProvider, authProvider, _) {
        final l10n = AppLocalizations.of(context)!;
        final currentLanguage =
            appProvider.locale.languageCode == 'ta'
                ? l10n.languageTamil
                : l10n.languageEnglish;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.settings),
            automaticallyImplyLeading: showBackButton,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.appSettings,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 12),
                            InfoCard(
                              label: l10n.appVersion,
                              value: '1.0.0+1',
                              icon: Icons.apps_rounded,
                            ),
                            const SizedBox(height: 12),
                            InfoCard(
                              label: l10n.serviceVersion,
                              value: appProvider.version ?? l10n.unknown,
                              icon: Icons.tag_rounded,
                            ),
                            const SizedBox(height: 12),
                            InfoCard(
                              label: l10n.serviceStatus,
                              value:
                                  appProvider.backendHealth?.status ??
                                  l10n.statusUnavailable,
                              icon: Icons.favorite_rounded,
                            ),
                            const SizedBox(height: 12),
                            InfoCard(
                              label: l10n.environment,
                              value:
                                  appProvider.backendHealth?.environment ??
                                  l10n.unknown,
                              icon: Icons.cloud_rounded,
                            ),
                            const SizedBox(height: 12),
                            InfoCard(
                              label: l10n.signedInAs,
                              value:
                                  authProvider.currentUser?.email ??
                                  l10n.unknown,
                              icon: Icons.email_outlined,
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              value: appProvider.themeMode == ThemeMode.dark,
                              onChanged: (value) {
                                appProvider.setThemeMode(
                                  value ? ThemeMode.dark : ThemeMode.light,
                                );
                              },
                              title: Text(l10n.darkTheme),
                              secondary: const Icon(Icons.dark_mode_outlined),
                            ),
                            const SizedBox(height: 8),
                            ListTile(
                              leading: const Icon(Icons.language_rounded),
                              title: Text(l10n.language),
                              subtitle: Text(currentLanguage),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => _showLanguagePicker(
                                context,
                                appProvider,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: l10n.signOut,
                      onPressed: () async {
                        await authProvider.logout();
                        if (context.mounted) {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            AppRoutes.login,
                            (route) => false,
                          );
                        }
                      },
                      icon: Icons.logout_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
