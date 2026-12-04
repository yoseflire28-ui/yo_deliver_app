part of '../../../app/app.dart';

class CreateComplaintScreen extends StatefulWidget {
  const CreateComplaintScreen({
    super.key,
    this.initialCategory,
    this.relatedOrderId,
  });

  final ComplaintCategory? initialCategory;
  final String? relatedOrderId;

  @override
  State<CreateComplaintScreen> createState() => _CreateComplaintScreenState();
}

class _CreateComplaintScreenState extends State<CreateComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<String> _attachments = [];
  late ComplaintCategory _category;
  String? _orderId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? ComplaintCategory.orderProblems;
    _orderId = OrdersService.instance
        .findOrderById(widget.relatedOrderId ?? '')
        ?.id;
    unawaited(SupportService.instance.init());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = OrdersService.instance.allOrders;
    return SupportPage(
      title: 'Create Complaint',
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const Text(
              'Tell us what happened',
              style: TextStyle(
                color: AppColors.primaryTextColor,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Share the details and our team can review your request.',
              style: TextStyle(
                color: AppColors.secondaryTextColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            DropdownButtonFormField<ComplaintCategory>(
              initialValue: _category,
              dropdownColor: AppColors.cardSurface,
              decoration: _supportInputDecoration('Complaint category'),
              items: ComplaintCategory.values
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String?>(
              initialValue: _orderId,
              dropdownColor: AppColors.cardSurface,
              decoration: _supportInputDecoration('Related order (optional)'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('No order selected'),
                ),
                ...orders.map(
                  (order) => DropdownMenuItem<String?>(
                    value: order.id,
                    child: Text(
                      '${order.orderNumber} · ${order.restaurant.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _orderId = value),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => (value == null || value.trim().length < 4)
                  ? 'Enter a short title'
                  : null,
              style: const TextStyle(color: AppColors.primaryTextColor),
              decoration: _supportInputDecoration('Complaint title'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              minLines: 5,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => (value == null || value.trim().length < 15)
                  ? 'Please describe the issue in more detail'
                  : null,
              style: const TextStyle(color: AppColors.primaryTextColor),
              decoration: _supportInputDecoration('Detailed description'),
            ),
            const SizedBox(height: 20),
            SupportSectionTitle(
              'Photos',
              trailing: Text(
                '${_attachments.length} attached',
                style: const TextStyle(
                  color: AppColors.secondaryTextColor,
                  fontSize: 12,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _isSubmitting ? null : _pickAttachments,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Add photos'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            if (_attachments.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _attachments
                    .map(
                      (path) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: supportImage(
                              path,
                              width: 76,
                              height: 76,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(
                                width: 76,
                                height: 76,
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 2,
                            top: 2,
                            child: IconButton(
                              tooltip: 'Remove photo',
                              onPressed: () =>
                                  setState(() => _attachments.remove(path)),
                              icon: const Icon(
                                Icons.cancel_rounded,
                                color: AppColors.primaryTextColor,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              label: _isSubmitting ? 'Submitting…' : 'Submit Complaint',
              loading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
            ),
            const SizedBox(height: 12),
            const Text(
              'Your complaint is stored on this device. A support service must be configured to send it to the team.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAttachments() async {
    try {
      final files = await ImagePicker().pickMultiImage(imageQuality: 85);
      if (!mounted || files.isEmpty) return;
      setState(() {
        _attachments.addAll(
          files
              .map((file) => file.path)
              .where((path) => !_attachments.contains(path)),
        );
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      final permissionDenied =
          error.code.toLowerCase().contains('permission') ||
          error.code.toLowerCase().contains('access_denied');
      if (permissionDenied) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppColors.cardSurface,
            title: const Text('Photo access needed'),
            content: PermissionRecoveryNotice(
              permission: 'Photos',
              message:
                  'Allow photo access to attach pictures to your complaint.',
              onRetry: () {
                Navigator.pop(dialogContext);
                unawaited(_pickAttachments());
              },
              showSettings: true,
              openSettings: Geolocator.openAppSettings,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Not now'),
              ),
            ],
          ),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not select photos. Please try again.'),
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final order = _orderId == null
          ? null
          : OrdersService.instance.findOrderById(_orderId!);
      final complaint = await SupportService.instance.submitComplaint(
        category: _category,
        title: _titleController.text,
        description: _descriptionController.text,
        attachmentPaths: _attachments,
        order: order,
      );
      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();
      Navigator.pushReplacement(
        context,
        AppRoutes.feature(ComplaintDetailsScreen(complaint: complaint)),
      );
    } catch (error, stackTrace) {
      debugPrint('Complaint could not be submitted: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not submit your complaint. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}

class MyComplaintsScreen extends StatefulWidget {
  const MyComplaintsScreen({super.key});

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
  final _searchController = TextEditingController();
  ComplaintStatus? _status;
  String _query = '';

  @override
  void initState() {
    super.initState();
    unawaited(SupportService.instance.init());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SupportPage(
    title: 'My Complaints',
    child: ListenableBuilder(
      listenable: SupportService.instance,
      builder: (context, _) {
        final all = SupportService.instance.complaints;
        final query = _query.trim().toLowerCase();
        final complaints = all.where((complaint) {
          final matchesStatus = _status == null || complaint.status == _status;
          final matchesQuery =
              query.isEmpty ||
              complaint.reference.toLowerCase().contains(query) ||
              complaint.title.toLowerCase().contains(query) ||
              complaint.category.label.toLowerCase().contains(query) ||
              (complaint.relatedOrderNumber?.toLowerCase().contains(query) ??
                  false);
          return matchesStatus && matchesQuery;
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: supportSearchField(
                controller: _searchController,
                hint: 'Search complaints',
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  SupportCategoryChip(
                    label: 'All',
                    selected: _status == null,
                    onTap: () => setState(() => _status = null),
                  ),
                  const SizedBox(width: 8),
                  ...ComplaintStatus.values.map(
                    (status) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SupportCategoryChip(
                        label: status.label,
                        selected: _status == status,
                        onTap: () => setState(
                          () => _status = _status == status ? null : status,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: all.isEmpty
                  ? SupportEmptyState(
                      icon: Icons.inbox_outlined,
                      title: 'No complaints yet',
                      description:
                          'Your support requests will appear here after you submit one.',
                      action: FilledButton.icon(
                        onPressed: _createComplaint,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create Complaint'),
                      ),
                    )
                  : complaints.isEmpty
                  ? const SupportEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matching complaints',
                      description: 'Try another search or status filter.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      itemCount: complaints.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final complaint = complaints[index];
                        return SupportCard(
                          onTap: () => Navigator.push(
                            context,
                            AppRoutes.feature(
                              ComplaintDetailsScreen(complaint: complaint),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      complaint.reference,
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  ComplaintStatusBadge(complaint.status),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                complaint.title,
                                style: const TextStyle(
                                  color: AppColors.primaryTextColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                [
                                  complaint.category.label,
                                  if (complaint.relatedOrderNumber != null)
                                    'Order ${complaint.relatedOrderNumber}',
                                  supportDate(complaint.createdAt),
                                ].join(' · '),
                                style: const TextStyle(
                                  color: AppColors.secondaryTextColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );

  void _createComplaint() =>
      Navigator.push(context, AppRoutes.feature(const CreateComplaintScreen()));
}

class ComplaintDetailsScreen extends StatelessWidget {
  const ComplaintDetailsScreen({required this.complaint, super.key});
  final SupportComplaint complaint;

  @override
  Widget build(BuildContext context) => SupportPage(
    title: 'Complaint Details',
    child: ListenableBuilder(
      listenable: SupportService.instance,
      builder: (context, _) {
        final current =
            SupportService.instance.findComplaint(complaint.id) ?? complaint;
        final relatedOrder = current.relatedOrderId == null
            ? null
            : OrdersService.instance.findOrderById(current.relatedOrderId!);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            SupportCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          current.reference,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      ComplaintStatusBadge(current.status),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    current.title,
                    style: const TextStyle(
                      color: AppColors.primaryTextColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    current.category.label,
                    style: const TextStyle(color: AppColors.secondaryTextColor),
                  ),
                  const Divider(height: 24, color: AppColors.border),
                  _ComplaintMetadata(
                    label: 'Submitted',
                    value: supportDate(current.createdAt),
                  ),
                  const SizedBox(height: 10),
                  _ComplaintMetadata(
                    label: 'Last updated',
                    value: supportDate(current.updatedAt),
                  ),
                  if (current.relatedOrderNumber != null) ...[
                    const SizedBox(height: 10),
                    _ComplaintMetadata(
                      label: 'Related order',
                      value: current.relatedOrderNumber!,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SupportSectionTitle('Your description'),
            SupportCard(
              child: Text(
                current.description,
                style: const TextStyle(
                  color: AppColors.secondaryTextColor,
                  height: 1.55,
                ),
              ),
            ),
            if (current.attachmentPaths.isNotEmpty) ...[
              const SizedBox(height: 20),
              const SupportSectionTitle('Attached photos'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: current.attachmentPaths
                    .map(
                      (path) => ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: supportImage(
                          path,
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox(
                            width: 88,
                            height: 88,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 20),
            const SupportSectionTitle('Support response'),
            SupportCard(
              child: Text(
                current.supportResponse ??
                    (current.messages.isEmpty
                        ? 'No support response yet. You can send a message to add more information.'
                        : 'Continue the conversation to view the latest updates.'),
                style: const TextStyle(
                  color: AppColors.secondaryTextColor,
                  height: 1.5,
                ),
              ),
            ),
            if (relatedOrder != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  final Widget destination = switch (relatedOrder.orderType) {
                    OrderTypeOption.delivery => OrderTrackingScreen(
                      order: relatedOrder,
                    ),
                    OrderTypeOption.pickup => PickupTrackingScreen(
                      order: relatedOrder,
                    ),
                    OrderTypeOption.dineIn => DineInTrackingScreen(
                      order: relatedOrder,
                    ),
                  };
                  Navigator.push(context, AppRoutes.feature(destination));
                },
                icon: const Icon(Icons.location_on_outlined),
                label: const Text('View related order'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.border),
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Open Messages',
              onPressed: () => Navigator.push(
                context,
                AppRoutes.feature(ComplaintMessagesScreen(complaint: current)),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _ComplaintMetadata extends StatelessWidget {
  const _ComplaintMetadata({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
        ),
      ),
      Text(
        value,
        style: const TextStyle(
          color: AppColors.primaryTextColor,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    ],
  );
}

class ComplaintMessagesScreen extends StatefulWidget {
  const ComplaintMessagesScreen({required this.complaint, super.key});
  final SupportComplaint complaint;

  @override
  State<ComplaintMessagesScreen> createState() =>
      _ComplaintMessagesScreenState();
}

class _ComplaintMessagesScreenState extends State<ComplaintMessagesScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  String? _attachmentPath;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    unawaited(SupportService.instance.init());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SupportPage(
    title: 'Messages',
    child: ListenableBuilder(
      listenable: SupportService.instance,
      builder: (context, _) {
        final complaint =
            SupportService.instance.findComplaint(widget.complaint.id) ??
            widget.complaint;
        final isClosed =
            complaint.status == ComplaintStatus.closed ||
            complaint.status == ComplaintStatus.resolved;
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.cardSurface,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          complaint.reference,
                          style: const TextStyle(
                            color: AppColors.primaryTextColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          complaint.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.secondaryTextColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ComplaintStatusBadge(complaint.status),
                ],
              ),
            ),
            Expanded(
              child: complaint.messages.isEmpty
                  ? const SupportEmptyState(
                      icon: Icons.forum_outlined,
                      title: 'Conversation started',
                      description:
                          'Your messages about this request will appear here.',
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: complaint.messages.length,
                      itemBuilder: (context, index) =>
                          _MessageBubble(message: complaint.messages[index]),
                    ),
            ),
            if (_attachmentPath != null)
              ListTile(
                leading: const Icon(
                  Icons.image_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  _attachmentPath!.split(RegExp(r'[/\\]')).last,
                  style: const TextStyle(color: AppColors.primaryTextColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: 'Remove attachment',
                  onPressed: () => setState(() => _attachmentPath = null),
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.secondaryTextColor,
                  ),
                ),
              ),
            if (isClosed)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'This conversation is closed to new messages.',
                  style: TextStyle(color: AppColors.mutedText),
                ),
              )
            else
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Add photo',
                        onPressed: _isSending ? null : _pickAttachment,
                        icon: const Icon(
                          Icons.attach_file_rounded,
                          color: AppColors.secondaryTextColor,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          style: const TextStyle(
                            color: AppColors.primaryTextColor,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Write a message',
                            filled: true,
                            fillColor: AppColors.inputBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Send message',
                        onPressed: _isSending ? null : _send,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.primaryTextColor,
                        ),
                        icon: _isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primaryTextColor,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );

  Future<void> _pickAttachment() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() => _attachmentPath = file.path);
      }
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select a photo: ${error.message}')),
      );
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    final attachment = _attachmentPath;
    if (text.isEmpty && attachment == null) return;
    setState(() => _isSending = true);
    try {
      await SupportService.instance.sendMessage(
        widget.complaint.id,
        text: text,
        attachmentPath: attachment,
      );
      if (!mounted) return;
      _controller.clear();
      setState(() => _attachmentPath = null);
      await WidgetsBinding.instance.endOfFrame;
      if (_scrollController.hasClients) {
        await _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not send message: $error')));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final alignment = message.fromCustomer
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    final color = message.fromCustomer
        ? AppColors.primary.withValues(alpha: 0.18)
        : AppColors.cardSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!message.fromCustomer)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Text(
                      'Support',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                if (message.text.isNotEmpty)
                  Text(
                    message.text,
                    style: const TextStyle(
                      color: AppColors.primaryTextColor,
                      height: 1.4,
                    ),
                  ),
                if (message.attachmentPath != null) ...[
                  if (message.text.isNotEmpty) const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: supportImage(
                      message.attachmentPath!,
                      width: 190,
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            supportTime(message.sentAt),
            style: const TextStyle(color: AppColors.mutedText, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

InputDecoration _supportInputDecoration(String label) => InputDecoration(
  labelText: label,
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
);
