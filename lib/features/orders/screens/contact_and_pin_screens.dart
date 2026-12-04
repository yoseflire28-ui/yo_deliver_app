part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 89 — CONTACT RIDER
// ═══════════════════════════════════════════════════════════════════════════════

Future<void> _launchPhoneCall(BuildContext context, String phone) async {
  final messenger = ScaffoldMessenger.of(context);
  final uri = Uri(
    scheme: 'tel',
    path: phone.replaceAll(RegExp(r'\s+'), ''),
  );
  if (!await launchUrl(uri) && context.mounted) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Unable to open the phone app.')),
    );
  }
}

class ContactRiderScreen extends StatefulWidget {
  const ContactRiderScreen({super.key, required this.order, this.autoDial = false});
  final TrackedOrder order;
  final bool autoDial;

  @override
  State<ContactRiderScreen> createState() => _ContactRiderScreenState();
}

class _ContactRiderScreenState extends State<ContactRiderScreen> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.autoDial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _launchPhoneCall(context, widget.order.rider.phone);
      });
    }
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage([String? quickText]) {
    final text = quickText ?? _msgController.text.trim();
    if (text.isEmpty) return;
    OrdersService.instance.sendChatMessage(widget.order.id, text);
    _msgController.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rider = widget.order.rider;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.ember.withValues(alpha: 0.15),
              backgroundImage: rider.photoUrl.isNotEmpty
                  ? NetworkImage(rider.photoUrl)
                  : null,
              child: rider.photoUrl.isEmpty
                  ? const Icon(Icons.person_rounded, size: 22, color: AppColors.ember)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rider.name,
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.primaryText),
                  ),
                  const Text(
                    'Online • Delivery Partner',
                    style: TextStyle(fontSize: 10, color: Color(0xFF2E7D32), fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone_rounded, color: AppColors.ember),
            onPressed: () => _launchPhoneCall(context, rider.phone),
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick prompt chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _quickChip("I'm at the blue gate"),
                _quickChip('Please call upon arrival'),
                _quickChip("Don't ring the bell"),
                _quickChip('Leave at reception'),
              ],
            ),
          ),

          // Messages list
          Expanded(
            child: ListenableBuilder(
              listenable: OrdersService.instance,
              builder: (ctx, _) {
                final liveOrder = OrdersService.instance.findOrderById(widget.order.id) ?? widget.order;
                final messages = liveOrder.messages;

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded, size: 48, color: AppColors.secondaryText.withValues(alpha: 0.4)),
                        const SizedBox(height: 12),
                        Text(
                          'No messages yet.\nTap a quick message or type below.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: messages.length,
                  itemBuilder: (ctx, i) {
                    final msg = messages[i];
                    return _ChatMessageBubble(msg: msg);
                  },
                );
              },
            ),
          ),

          // Input field
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              boxShadow: [
                BoxShadow(color: Color(0x10000000), blurRadius: 10, offset: Offset(0, -2)),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: yoInput('Type a message to rider...', hint: 'e.g. Call when outside').copyWith(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.ember,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.send_rounded, color: AppColors.primaryTextColor, size: 20),
                    onPressed: () => _sendMessage(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickChip(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(text),
        backgroundColor: AppColors.cardSurface,
        labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryText),
        side: BorderSide(color: AppColors.border, width: 1.2),
        onPressed: () => _sendMessage(text),
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  const _ChatMessageBubble({required this.msg});
  final OrderChatMessage msg;

  @override
  Widget build(BuildContext context) {
    final isMe = msg.isCustomer;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 12,
              backgroundColor: AppColors.ember.withValues(alpha: 0.15),
              child: const Icon(Icons.person, size: 14, color: AppColors.ember),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? AppColors.ember : AppColors.cardSurface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(
                    msg.text,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isMe ? AppColors.primaryTextColor : AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 9,
                      color: isMe ? AppColors.primaryTextColor.withValues(alpha: 0.75) : AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 90 — CONTACT RESTAURANT
// ═══════════════════════════════════════════════════════════════════════════════

class ContactRestaurantScreen extends StatelessWidget {
  const ContactRestaurantScreen({super.key, required this.order});
  final TrackedOrder order;

  void _callRestaurant(BuildContext context) =>
      _launchPhoneCall(context, '+251 922 456 789');

  @override
  Widget build(BuildContext context) {
    final rest = order.restaurant;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Contact Restaurant',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [

          // Restaurant Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.ember.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.storefront_rounded, size: 36, color: AppColors.ember),
                ),
                const SizedBox(height: 12),
                Text(
                  rest.name,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  rest.cuisine,
                  style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Call Restaurant (+251 922 456 789)',
                  onPressed: () => _callRestaurant(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Inquiry Options
          _CheckoutSectionCard(
            title: 'Common Inquiries',
            icon: Icons.help_outline_rounded,
            child: Column(
              children: [
                _inquiryTile(
                  context,
                  title: 'Food Preparation Delay',
                  desc: 'Inquire why food is taking longer than usual.',
                ),
                _inquiryTile(
                  context,
                  title: 'Special Dietary Instructions',
                  desc: 'Ensure no onions, allergens, or spicy ingredients.',
                ),
                _inquiryTile(
                  context,
                  title: 'Packaging & Utensils',
                  desc: 'Request extra napkins, cutleries, or separate sauces.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inquiryTile(BuildContext context, {required String title, required String desc}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        subtitle: Text(desc, style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
        trailing: const Icon(Icons.call_rounded, color: AppColors.ember, size: 20),
        onTap: () => _callRestaurant(context),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 91 — DELIVERY PIN (SECURE ORDER HANDOVER)
// ═══════════════════════════════════════════════════════════════════════════════

class DeliveryPinScreen extends StatelessWidget {
  const DeliveryPinScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  Widget build(BuildContext context) {
    final pin = order.deliveryPin;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Delivery PIN',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [

          // Large PIN Card
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 12, offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.ember.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_rounded, size: 36, color: AppColors.ember),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your Secure Delivery PIN',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                ),
                const SizedBox(height: 6),
                Text(
                  'Give this 4-digit code to your delivery rider only upon receiving your package.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.secondaryText, height: 1.4),
                ),
                const SizedBox(height: 24),

                // 4 PIN Boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(pin.length, (i) {
                    return Container(
                      width: 58,
                      height: 68,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.ember, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          pin[i],
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ember,
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 20),

                // Copy PIN button
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('PIN $pin copied to clipboard!')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16, color: AppColors.ember),
                  label: const Text(
                    'Copy PIN',
                    style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ember),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Security Guidelines Card
          _CheckoutSectionCard(
            title: 'Why do we use Delivery PIN?',
            icon: Icons.shield_rounded,
            child: const Column(
              children: [
                _SecurityTipRow('Prevents order mix-ups with neighbors or other customers.'),
                _SecurityTipRow('Confirms that you physically received your food.'),
                _SecurityTipRow('Protects Telebirr and prepaid cash transactions.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SecurityTipRow extends StatelessWidget {
  const _SecurityTipRow(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF2E7D32)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: AppColors.secondaryText, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
