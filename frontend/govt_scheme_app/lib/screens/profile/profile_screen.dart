import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/profile_value_localization.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_states.dart';
import '../../core/widgets/cards.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/citizen_provider.dart';
import '../../providers/profile_provider.dart';
import '../../routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.showBackButton = true});
  final bool showBackButton;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  Future<void> _loadAll() async {
    final profileProvider = context.read<ProfileProvider>();
    final citizenProvider = context.read<CitizenProvider>();

    // Parallel fetch — only load what is missing
    await Future.wait([
      if (profileProvider.profile == null)
        profileProvider.loadProfile().catchError((_) {}),
      if (citizenProvider.profileDetails == null)
        citizenProvider.loadProfileDetails().catchError((_) {}),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<AuthProvider, ProfileProvider, CitizenProvider>(
      builder: (context, authProvider, profileProvider, citizenProvider, _) {
        final l10n = AppLocalizations.of(context)!;
        final baseProfile = profileProvider.profile ?? authProvider.currentUser;
        final profile = baseProfile != null &&
                citizenProvider.profileDetails != null
            ? UserProfile.fromCitizenProfileDetails(
                baseProfile: baseProfile,
                citizenProfileDetails: Map<String, dynamic>.from(
                  citizenProvider.profileDetails!,
                ),
              )
            : baseProfile;

        final extendedProfile = citizenProvider.extendedProfile;
        final isLoading = (profileProvider.isLoading && baseProfile == null) ||
            (citizenProvider.isLoading &&
                citizenProvider.profileDetails == null);

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.myProfile),
            automaticallyImplyLeading: widget.showBackButton,
          ),
          body: isLoading
              ? AppLoadingView(message: l10n.loadingYourProfile)
              : profile == null
                  ? AppErrorView(
                      message: profileProvider.errorMessage ??
                          l10n.couldNotLoadProfile,
                      onRetry: _loadAll,
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _IdentityCard(profile: profile),
                              const SizedBox(height: 16),
                              _DocumentDrivenCard(context: context),
                              const SizedBox(height: 16),
                              _PersonalInfoCard(profile: profile),
                              if (extendedProfile != null) ...[
                                const SizedBox(height: 16),
                                _ExtendedProfileCard(
                                    extendedProfile: extendedProfile),
                              ],
                              const SizedBox(height: 16),
                              _AccountStatusCard(profile: profile),
                              const SizedBox(height: 24),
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

// ─── Identity card ─────────────────────────────────────────────────────────────

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person_rounded, color: cs.primary, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.fullName,
                          style: Theme.of(context).textTheme.headlineSmall),
                      Text(profile.email,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l10n.lastSignIn(
                AppFormatters.displayDateTime(
                  profile.lastLogin,
                  fallback: l10n.notAvailable,
                ),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: l10n.editProfile,
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.editProfile),
                    icon: Icons.edit_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SecondaryButton(
                    label: l10n.changePassword,
                    onPressed: () => Navigator.of(context)
                        .pushNamed(AppRoutes.changePassword),
                    icon: Icons.lock_outline,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Document-driven card ──────────────────────────────────────────────────────

class _DocumentDrivenCard extends StatelessWidget {
  const _DocumentDrivenCard({required this.context});
  final BuildContext context;

  @override
  Widget build(BuildContext ctx) {
    final cs = Theme.of(ctx).colorScheme;
    final l10n = AppLocalizations.of(ctx)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: cs.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.documentDrivenProfile,
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.documentDrivenProfileDescription),
            const SizedBox(height: 14),
            SecondaryButton(
              label: l10n.manageDocuments,
              icon: Icons.folder_copy_outlined,
              onPressed: () =>
                  Navigator.of(ctx).pushNamed(AppRoutes.documents),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Personal info card ────────────────────────────────────────────────────────

class _PersonalInfoCard extends StatelessWidget {
  const _PersonalInfoCard({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.personalInformation,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            InfoCard(
              label: l10n.phone,
              value: profile.phone,
              icon: Icons.phone_outlined,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.gender,
              value: l10n.localizedGender(profile.gender) ??
                  AppFormatters.displayValue(
                    profile.gender,
                    fallback: l10n.notAvailable,
                  ),
              icon: Icons.wc_outlined,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.dateOfBirth,
              value: AppFormatters.displayDate(
                profile.dateOfBirth,
                fallback: l10n.notAvailable,
              ),
              icon: Icons.cake_outlined,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.district,
              value: l10n.localizedDistrict(profile.district) ??
                  profile.district,
              icon: Icons.location_city_outlined,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.state,
              value: l10n.localizedState(profile.state) ?? profile.state,
              icon: Icons.flag_outlined,
            ),
            if (profile.village != null) ...[
              const SizedBox(height: 10),
              InfoCard(
                label: l10n.village,
                value: AppFormatters.displayValue(
                  profile.village,
                  fallback: l10n.notAvailable,
                ),
                icon: Icons.map_outlined,
              ),
            ],
            if (profile.pincode != null) ...[
              const SizedBox(height: 10),
              InfoCard(
                label: l10n.pincode,
                value: AppFormatters.displayValue(
                  profile.pincode,
                  fallback: l10n.notAvailable,
                ),
                icon: Icons.local_post_office_outlined,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Extended profile card ─────────────────────────────────────────────────────

class _ExtendedProfileCard extends StatelessWidget {
  const _ExtendedProfileCard({required this.extendedProfile});
  final dynamic extendedProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.extractedFromDocuments,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            InfoCard(
              label: l10n.fatherName,
              value: AppFormatters.displayValue(
                extendedProfile.fatherName,
                fallback: l10n.notAvailable,
              ),
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.motherName,
              value: AppFormatters.displayValue(
                extendedProfile.motherName,
                fallback: l10n.notAvailable,
              ),
              icon: Icons.person_2_outlined,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.occupation,
              value: l10n.localizedOccupation(extendedProfile.occupation) ??
                  AppFormatters.titleCase(
                    extendedProfile.occupation,
                    fallback: l10n.notAvailable,
                  ),
              icon: Icons.work_outline,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.educationLabel,
              value: AppFormatters.titleCase(
                extendedProfile.educationLevel,
                fallback: l10n.notAvailable,
              ),
              icon: Icons.school_outlined,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.annualIncome,
              value: extendedProfile.annualIncome != null
                  ? AppFormatters.money(extendedProfile.annualIncome)
                  : l10n.notAvailable,
              icon: Icons.currency_rupee_rounded,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.community,
              value: AppFormatters.displayValue(
                extendedProfile.community,
                fallback: l10n.notAvailable,
              ),
              icon: Icons.groups_outlined,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.farmer,
              value: extendedProfile.isFarmer ? l10n.yes : l10n.no,
              icon: Icons.agriculture_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Account status card ───────────────────────────────────────────────────────

class _AccountStatusCard extends StatelessWidget {
  const _AccountStatusCard({required this.profile});
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.accountStatus,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            InfoCard(
              label: l10n.account,
              value: profile.accountActive
                  ? l10n.accountActive
                  : l10n.accountInactive,
              icon: Icons.verified_user_outlined,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.preferredLanguage,
              value: l10n.localizedLanguageName(profile.preferredLanguage),
              icon: Icons.language_rounded,
            ),
            const SizedBox(height: 10),
            InfoCard(
              label: l10n.memberSince,
              value: AppFormatters.displayDate(
                profile.createdAt,
                fallback: l10n.notAvailable,
              ),
              icon: Icons.event_available_outlined,
            ),
          ],
        ),
      ),
    );
  }
}
