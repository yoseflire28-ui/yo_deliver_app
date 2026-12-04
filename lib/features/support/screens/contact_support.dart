part of '../../../app/app.dart';

class ContactSupportScreen extends StatefulWidget {
  const ContactSupportScreen({super.key});

  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final profile = ProfileService.instance.profile;
    _nameController = TextEditingController(text: profile.name);
    _phoneController = TextEditingController(text: profile.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SupportPage(
    title: 'Contact Support',
    child: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const Text(
            'We’re here to help',
            style: TextStyle(
              color: AppColors.primaryTextColor,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose a contact method or send us a message.',
            style: TextStyle(color: AppColors.secondaryTextColor),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ContactMethod(
                icon: Icons.call_outlined,
                label: 'Phone support',
                value: SupportConfiguration.phoneNumber,
                uriPrefix: 'tel:',
                unavailableLabel: 'Phone not configured',
              ),
              _ContactMethod(
                icon: Icons.email_outlined,
                label: 'Email support',
                value: SupportConfiguration.emailAddress,
                uriPrefix: 'mailto:',
                unavailableLabel: 'Email not configured',
              ),
              if (SupportConfiguration.whatsappNumber.isNotEmpty)
                _ContactMethod(
                  icon: Icons.chat_rounded,
                  label: 'WhatsApp',
                  value: SupportConfiguration.whatsappNumber,
                  uriPrefix: 'https://wa.me/',
                  unavailableLabel: 'WhatsApp not configured',
                ),
            ],
          ),
          const SizedBox(height: 24),
          const SupportSectionTitle('Send a message'),
          _SupportTextField(
            controller: _nameController,
            label: 'Name',
            validator: (value) => (value == null || value.trim().length < 2)
                ? 'Enter your name'
                : null,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          _SupportTextField(
            controller: _phoneController,
            label: 'Phone number',
            keyboardType: TextInputType.phone,
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              return digits.length < 7 || digits.length > 15
                  ? 'Enter a valid phone number'
                  : null;
            },
          ),
          const SizedBox(height: 12),
          _SupportTextField(
            controller: _subjectController,
            label: 'Subject',
            validator: (value) => (value == null || value.trim().length < 3)
                ? 'Enter a subject'
                : null,
          ),
          const SizedBox(height: 12),
          _SupportTextField(
            controller: _messageController,
            label: 'Message',
            maxLines: 5,
            validator: (value) => (value == null || value.trim().length < 10)
                ? 'Please add a little more detail'
                : null,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: _isSubmitting ? 'Sending…' : 'Submit',
            loading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submit,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _isSubmitting ? null : _startConversation,
            icon: const Icon(Icons.forum_outlined),
            label: const Text('Message Support'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.border),
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Contact requests are saved on this device until a support service is configured.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
        ],
      ),
    ),
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      await SupportService.instance.submitRequest(
        SupportRequest(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          subject: _subjectController.text.trim(),
          message: _messageController.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
      if (!mounted) return;
      _formKey.currentState!.reset();
      _subjectController.clear();
      _messageController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your message was saved on this device.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your message: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _startConversation() async {
    setState(() => _isSubmitting = true);
    try {
      final complaint = await SupportService.instance.submitComplaint(
        category: ComplaintCategory.other,
        title: 'Support conversation',
        description: 'Conversation started from Contact Support.',
        attachmentPaths: const [],
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        AppRoutes.feature(ComplaintMessagesScreen(complaint: complaint)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start a conversation: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}

class _ContactMethod extends StatelessWidget {
  const _ContactMethod({
    required this.icon,
    required this.label,
    required this.value,
    required this.uriPrefix,
    required this.unavailableLabel,
  });

  final IconData icon;
  final String label;
  final String value;
  final String uriPrefix;
  final String unavailableLabel;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 50) / 2,
    child: SupportCard(
      onTap: value.isEmpty ? null : () => _open(context),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.primaryTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value.isEmpty ? unavailableLabel : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryTextColor,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _open(BuildContext context) async {
    final uri = Uri.parse('$uriPrefix${value.trim()}');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $label.')),
      );
    }
  }
}

class _SupportTextField extends StatelessWidget {
  const _SupportTextField({
    required this.controller,
    required this.label,
    this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.sentences,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int maxLines;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: keyboardType,
    textCapitalization: textCapitalization,
    maxLines: maxLines,
    style: const TextStyle(color: AppColors.primaryTextColor),
    decoration: InputDecoration(
      labelText: label,
      alignLabelWithHint: maxLines > 1,
      filled: true,
      fillColor: AppColors.inputBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),
  );
}
