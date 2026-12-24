import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_links.dart';
import '../../core/l10n/l10n_extensions.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_link_launcher.dart';
import '../../providers/analytics_provider.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/settings_tile.dart';
import '../legal/legal_document_screen.dart';
import '../legal/legal_document_type.dart';

/// App version, legal docs, contact/feedback, rate, and share.
class AppInfoScreen extends ConsumerWidget {
  const AppInfoScreen({super.key});

  Future<void> _sendEmail(
    BuildContext context,
    String subject, {
    required String type,
    required WidgetRef ref,
  }) async {
    ref.read(analyticsServiceProvider).trackFeedbackInitiated(type: type);
    final launched = await launchSupportEmail(subject, context.l10n);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.aboutCouldNotOpenEmail)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final analytics = ref.read(analyticsServiceProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final version = snapshot.data?.version ?? '…';
          final build = snapshot.data?.buildNumber ?? '…';

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const SizedBox(height: 16),
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: AppShadows.logo(context),
                    border: Theme.of(context).brightness == Brightness.dark
                        ? Border.all(color: AppColors.border)
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      width: 120,
                      height: 108,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.logoBackground
                            : Colors.white,
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Image.asset(
                        AppAssets.logoFor(context),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppLinks.appName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.aboutVersion(version, build),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.aboutTagline,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      title: l10n.aboutPrivacyPolicy,
                      onTap: () {
                        analytics.trackPrivacyPolicyOpened();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LegalDocumentScreen(
                              type: LegalDocumentType.privacy,
                            ),
                          ),
                        );
                      },
                    ),
                    SettingsTile(
                      icon: Icons.description_outlined,
                      title: l10n.aboutTermsOfService,
                      onTap: () {
                        analytics.trackTermsOfServiceOpened();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LegalDocumentScreen(
                              type: LegalDocumentType.terms,
                            ),
                          ),
                        );
                      },
                    ),
                    SettingsTile(
                      icon: Icons.mail_outline_rounded,
                      title: l10n.aboutContactUs,
                      onTap: () => _sendEmail(
                        context,
                        l10n.aboutEmailSupportSubject,
                        type: 'support',
                        ref: ref,
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.feedback_outlined,
                      title: l10n.aboutSendFeedback,
                      onTap: () => _sendEmail(
                        context,
                        l10n.aboutEmailFeedbackSubject,
                        type: 'feedback',
                        ref: ref,
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.lightbulb_outline_rounded,
                      title: l10n.aboutSuggestFeature,
                      onTap: () => _sendEmail(
                        context,
                        l10n.aboutEmailFeatureSubject,
                        type: 'feature_request',
                        ref: ref,
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.star_outline_rounded,
                      title: l10n.aboutRateApp(AppLinks.appName),
                      onTap: () => rateApp(analytics: analytics),
                    ),
                    SettingsTile(
                      icon: Icons.ios_share_rounded,
                      title: l10n.aboutShareApp,
                      onTap: () async {
                        final shared = await shareApp(
                          context,
                          analytics: analytics,
                        );
                        if (!shared && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.l10n.aboutCouldNotShare),
                            ),
                          );
                        }
                      },
                    ),
                    SettingsTile(
                      icon: Icons.apps_rounded,
                      title: l10n.aboutMoreApps,
                      showDivider: false,
                      onTap: () => openDeveloperPage(analytics: analytics),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                l10n.aboutCopyright(DateTime.now().year, AppLinks.appName),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
