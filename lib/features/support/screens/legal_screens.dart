part of '../../../app/app.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => SupportPage(
    title: 'About YO Deliver',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Center(child: YoLogo(size: 104)),
        const SizedBox(height: 18),
        const Text(
          'YO Deliver',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.primaryTextColor,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Discover local restaurants and enjoy convenient food ordering for delivery, pickup, and dine-in.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.secondaryTextColor,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 24),
        const SupportSectionTitle('Our mission'),
        const SupportCard(
          child: Text(
            'Make it easier for people to discover local food and connect with restaurants.',
            style: TextStyle(
              color: AppColors.secondaryTextColor,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SupportSectionTitle('Our vision'),
        const SupportCard(
          child: Text(
            'Build a welcoming way to explore food and support local dining experiences.',
            style: TextStyle(
              color: AppColors.secondaryTextColor,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SupportSectionTitle('App information'),
        const SupportCard(
          child: _AboutMetadata(label: 'Version', value: SupportConfiguration.appVersion),
        ),
        if (SupportConfiguration.companyName.isNotEmpty) ...[
          const SizedBox(height: 10),
          SupportCard(
            child: _AboutMetadata(
              label: 'Company',
              value: SupportConfiguration.companyName,
            ),
          ),
        ],
        if (SupportConfiguration.developerName.isNotEmpty) ...[
          const SizedBox(height: 10),
          SupportCard(
            child: _AboutMetadata(
              label: 'Developer',
              value: SupportConfiguration.developerName,
            ),
          ),
        ],
        if (SupportConfiguration.emailAddress.isNotEmpty ||
            SupportConfiguration.phoneNumber.isNotEmpty) ...[
          const SizedBox(height: 10),
          SupportCard(
            child: Column(
              children: [
                if (SupportConfiguration.emailAddress.isNotEmpty)
                  _AboutMetadata(
                    label: 'Email',
                    value: SupportConfiguration.emailAddress,
                  ),
                if (SupportConfiguration.phoneNumber.isNotEmpty)
                  _AboutMetadata(
                    label: 'Phone',
                    value: SupportConfiguration.phoneNumber,
                  ),
              ],
            ),
          ),
        ],
        if (SupportConfiguration.website.isNotEmpty) ...[
          const SizedBox(height: 10),
          SupportCard(
            onTap: () => _openWebsite(context),
            child: const _AboutMetadata(
              label: 'Website',
              value: SupportConfiguration.website,
            ),
          ),
        ],
        const SizedBox(height: 22),
        _AboutLink(
          title: 'Terms & Conditions',
          page: const TermsScreen(),
        ),
        _AboutLink(
          title: 'Privacy Policy',
          page: const PrivacyPolicyScreen(),
        ),
        const SizedBox(height: 20),
        Text(
          '© ${DateTime.now().year} YO Deliver',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.mutedText, fontSize: 12),
        ),
      ],
    ),
  );

  Future<void> _openWebsite(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse(SupportConfiguration.website),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the website.')),
      );
    }
  }
}

class _AboutMetadata extends StatelessWidget {
  const _AboutMetadata({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.secondaryTextColor),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.primaryTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _AboutLink extends StatelessWidget {
  const _AboutLink({required this.title, required this.page});

  final String title;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    title: Text(
      title,
      style: const TextStyle(color: AppColors.primaryTextColor),
    ),
    trailing: const Icon(
      Icons.chevron_right_rounded,
      color: AppColors.mutedText,
    ),
    onTap: () => Navigator.push(context, AppRoutes.feature(page)),
  );
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) => _LegalDocumentPage(
    title: 'Terms & Conditions',
    introduction:
        'These terms have not been configured for publication. Please review the approved YO Deliver terms before relying on or publishing this document.',
    sections: SupportConfiguration.termsSections,
  );
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) => _LegalDocumentPage(
    title: 'Privacy Policy',
    introduction:
        'This privacy information has not been configured for publication. Please review the approved YO Deliver privacy notice before relying on or publishing this document.',
    sections: SupportConfiguration.privacySections,
  );
}

class _LegalDocumentPage extends StatelessWidget {
  const _LegalDocumentPage({
    required this.title,
    required this.introduction,
    required this.sections,
  });

  final String title;
  final String introduction;
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) => SupportPage(
    title: title,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
      children: [
        Text(
          'Updated: ${SupportConfiguration.legalUpdatedAt}',
          style: const TextStyle(
            color: AppColors.secondaryTextColor,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 14),
        SupportCard(
          child: Text(
            introduction,
            style: const TextStyle(
              color: AppColors.secondaryTextColor,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 18),
        ...sections.map(
          (section) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.$1,
                  style: const TextStyle(
                    color: AppColors.primaryTextColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  section.$2.isEmpty
                      ? 'This section is awaiting YO Deliver content.'
                      : section.$2,
                  style: const TextStyle(
                    color: AppColors.secondaryTextColor,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (SupportConfiguration.emailAddress.isNotEmpty)
          TextButton.icon(
            onPressed: () async {
              final opened = await launchUrl(
                Uri(scheme: 'mailto', path: SupportConfiguration.emailAddress),
              );
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not open the email application.'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.email_outlined),
            label: Text(SupportConfiguration.emailAddress),
          ),
      ],
    ),
  );
}
