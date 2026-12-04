part of '../../../app/app.dart';

enum SupportCategory {
  orders('Orders'),
  delivery('Delivery'),
  payments('Payments'),
  restaurants('Restaurants'),
  account('Account'),
  refunds('Refunds'),
  general('General');

  const SupportCategory(this.label);
  final String label;
}

enum ComplaintCategory {
  orderProblems('Order problems'),
  lateDelivery('Late delivery'),
  missingItems('Missing food items'),
  incorrectOrder('Incorrect order'),
  foodQuality('Food quality'),
  riderBehavior('Rider behavior'),
  restaurantService('Restaurant service'),
  paymentProblems('Payment problems'),
  other('Other issues');

  const ComplaintCategory(this.label);
  final String label;
}

enum ComplaintStatus {
  submitted('Submitted'),
  underReview('Under Review'),
  inProgress('In Progress'),
  resolved('Resolved'),
  closed('Closed');

  const ComplaintStatus(this.label);
  final String label;
}

class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.text,
    required this.sentAt,
    required this.fromCustomer,
    this.attachmentPath,
  });

  final String id;
  final String text;
  final DateTime sentAt;
  final bool fromCustomer;
  final String? attachmentPath;

  Map<String, Object?> toJson() => {
    'id': id,
    'text': text,
    'sentAt': sentAt.toIso8601String(),
    'fromCustomer': fromCustomer,
    'attachmentPath': attachmentPath,
  };

  factory SupportMessage.fromJson(Map<String, dynamic> json) => SupportMessage(
    id: json['id'] as String,
    text: json['text'] as String? ?? '',
    sentAt: DateTime.parse(json['sentAt'] as String),
    fromCustomer: json['fromCustomer'] as bool? ?? false,
    attachmentPath: json['attachmentPath'] as String?,
  );
}

class SupportComplaint {
  const SupportComplaint({
    required this.id,
    required this.reference,
    required this.category,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.attachmentPaths,
    required this.messages,
    this.relatedOrderId,
    this.relatedOrderNumber,
    this.supportResponse,
  });

  final String id;
  final String reference;
  final ComplaintCategory category;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ComplaintStatus status;
  final List<String> attachmentPaths;
  final List<SupportMessage> messages;
  final String? relatedOrderId;
  final String? relatedOrderNumber;
  final String? supportResponse;

  SupportComplaint copyWith({
    DateTime? updatedAt,
    ComplaintStatus? status,
    List<SupportMessage>? messages,
  }) => SupportComplaint(
    id: id,
    reference: reference,
    category: category,
    title: title,
    description: description,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    status: status ?? this.status,
    attachmentPaths: attachmentPaths,
    messages: messages ?? this.messages,
    relatedOrderId: relatedOrderId,
    relatedOrderNumber: relatedOrderNumber,
    supportResponse: supportResponse,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'reference': reference,
    'category': category.name,
    'title': title,
    'description': description,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'status': status.name,
    'attachmentPaths': attachmentPaths,
    'messages': messages.map((message) => message.toJson()).toList(),
    'relatedOrderId': relatedOrderId,
    'relatedOrderNumber': relatedOrderNumber,
    'supportResponse': supportResponse,
  };

  factory SupportComplaint.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String?;
    final statusName = json['status'] as String?;
    return SupportComplaint(
      id: json['id'] as String,
      reference: json['reference'] as String,
      category: ComplaintCategory.values.firstWhere(
        (value) => value.name == categoryName,
        orElse: () => ComplaintCategory.other,
      ),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(
        json['updatedAt'] as String? ?? json['createdAt'] as String,
      ),
      status: ComplaintStatus.values.firstWhere(
        (value) => value.name == statusName,
        orElse: () => ComplaintStatus.submitted,
      ),
      attachmentPaths: (json['attachmentPaths'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(),
      messages: (json['messages'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(SupportMessage.fromJson)
          .toList(),
      relatedOrderId: json['relatedOrderId'] as String?,
      relatedOrderNumber: json['relatedOrderNumber'] as String?,
      supportResponse: json['supportResponse'] as String?,
    );
  }
}

class SupportRequest {
  const SupportRequest({
    required this.name,
    required this.phone,
    required this.subject,
    required this.message,
    required this.createdAt,
  });

  final String name;
  final String phone;
  final String subject;
  final String message;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'name': name,
    'phone': phone,
    'subject': subject,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
  };
}

class SupportFaq {
  const SupportFaq({
    required this.question,
    required this.answer,
    required this.category,
  });

  final String question;
  final String answer;
  final SupportCategory category;
}

abstract final class SupportConfiguration {
  static const phoneNumber = String.fromEnvironment('YO_SUPPORT_PHONE');
  static const emailAddress = String.fromEnvironment('YO_SUPPORT_EMAIL');
  static const whatsappNumber = String.fromEnvironment('YO_SUPPORT_WHATSAPP');
  static const companyName = String.fromEnvironment('YO_COMPANY_NAME');
  static const developerName = String.fromEnvironment('YO_DEVELOPER_NAME');
  static const website = String.fromEnvironment('YO_COMPANY_WEBSITE');
  static const appVersion = String.fromEnvironment(
    'YO_APP_VERSION',
    defaultValue: '1.0.0',
  );
  static const _termsJson = String.fromEnvironment('YO_TERMS_JSON');
  static const _privacyJson = String.fromEnvironment('YO_PRIVACY_JSON');
  static const legalUpdatedAt = String.fromEnvironment(
    'YO_LEGAL_UPDATED_AT',
    defaultValue: 'Not configured',
  );

  static const _defaultPrivacySections = <(String, String)>[
    ('Data collection', ''),
    ('Account information', ''),
    ('Location information', ''),
    ('Order information', ''),
    ('How information is used', ''),
    ('Data protection', ''),
    ('Your privacy choices', ''),
    ('Contact information', ''),
  ];

  static const _defaultTermsSections = <(String, String)>[
    ('Using YO Deliver', ''),
    ('Orders and availability', ''),
    ('Payments and refunds', ''),
    ('Delivery and pickup', ''),
    ('Your account', ''),
    ('Changes to these terms', ''),
    ('Contact information', ''),
  ];

  static final privacySections = _configuredSections(
    _privacyJson,
    _defaultPrivacySections,
  );

  static final termsSections = _configuredSections(
    _termsJson,
    _defaultTermsSections,
  );

  static List<(String, String)> _configuredSections(
    String encoded,
    List<(String, String)> defaults,
  ) {
    if (encoded.isEmpty) return defaults;
    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Legal content must be a JSON list.');
    }
    return decoded
        .map((section) {
          if (section is! Map ||
              section['heading'] is! String ||
              section['body'] is! String) {
            throw const FormatException(
              'Each legal section must contain string heading and body fields.',
            );
          }
          return (section['heading'] as String, section['body'] as String);
        })
        .toList(growable: false);
  }
}

abstract final class SupportFaqContent {
  static const entries = <SupportFaq>[
    SupportFaq(
      category: SupportCategory.orders,
      question: 'How can I check my order status?',
      answer:
          'Open Orders from the bottom navigation and select an order to view its current status and available tracking details.',
    ),
    SupportFaq(
      category: SupportCategory.orders,
      question: 'Can I cancel an order?',
      answer:
          'Open the order details to see whether cancellation is available. The option depends on the order status.',
    ),
    SupportFaq(
      category: SupportCategory.delivery,
      question: 'Where can I track my delivery?',
      answer:
          'Open Orders, choose your active delivery, then select its tracking details. For help with a delivery, start a support request from Help Center.',
    ),
    SupportFaq(
      category: SupportCategory.delivery,
      question: 'What should I do if my delivery is late?',
      answer:
          'Check the latest order status first. You can contact support or submit a complaint and include the related order.',
    ),
    SupportFaq(
      category: SupportCategory.payments,
      question: 'Where can I see my payment method?',
      answer:
          'Payment information for an order is shown in its order details after checkout.',
    ),
    SupportFaq(
      category: SupportCategory.payments,
      question: 'How do I report a payment issue?',
      answer:
          'Choose Payment problems when submitting a complaint and include the related order when available.',
    ),
    SupportFaq(
      category: SupportCategory.restaurants,
      question: 'How do I report a restaurant issue?',
      answer:
          'Contact support or submit a complaint using the Restaurant service category. Add the related order to help explain the issue.',
    ),
    SupportFaq(
      category: SupportCategory.account,
      question: 'Where can I update my account details?',
      answer:
          'Open Profile and choose Edit Profile or Account Settings to manage your details and preferences.',
    ),
    SupportFaq(
      category: SupportCategory.refunds,
      question: 'How do I ask about a refund?',
      answer:
          'Submit a complaint under Payment problems or contact support with the order number and a description of the issue.',
    ),
    SupportFaq(
      category: SupportCategory.general,
      question: 'How do I contact YO Deliver support?',
      answer:
          'Open Help Center and choose Contact Support. Phone, email, and WhatsApp options appear when contact details are configured.',
    ),
  ];
}
