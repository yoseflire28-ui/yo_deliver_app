part of '../../../app/app.dart';

class SupportService extends ChangeNotifier {
  SupportService._();
  static final SupportService instance = SupportService._();

  static const _complaintsKey = 'yo_support_complaints_v1';
  static const _requestsKey = 'yo_support_requests_v1';
  final List<SupportComplaint> _complaints = [];
  final List<SupportRequest> _requests = [];
  bool _isInitialized = false;

  List<SupportComplaint> get complaints => List.unmodifiable(_complaints);
  List<SupportRequest> get requests => List.unmodifiable(_requests);
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    if (_isInitialized) return;
    final preferences = await SharedPreferences.getInstance();
    final savedComplaints = preferences.getString(_complaintsKey);
    final savedRequests = preferences.getString(_requestsKey);
    if (savedComplaints != null) {
      final decoded = jsonDecode(savedComplaints) as List<dynamic>;
      _complaints
        ..clear()
        ..addAll(
          decoded.whereType<Map<String, dynamic>>().map(
            SupportComplaint.fromJson,
          ),
        );
    }
    if (savedRequests != null) {
      final decoded = jsonDecode(savedRequests) as List<dynamic>;
      _requests
        ..clear()
        ..addAll(
          decoded.map(
            (item) => SupportRequest(
              name: (item as Map<String, dynamic>)['name'] as String? ?? '',
              phone: item['phone'] as String? ?? '',
              subject: item['subject'] as String? ?? '',
              message: item['message'] as String? ?? '',
              createdAt: DateTime.parse(item['createdAt'] as String),
            ),
          ),
        );
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<SupportComplaint> submitComplaint({
    required ComplaintCategory category,
    required String title,
    required String description,
    required List<String> attachmentPaths,
    TrackedOrder? order,
  }) async {
    await init();
    final now = DateTime.now();
    final complaint = SupportComplaint(
      id: 'support_${now.microsecondsSinceEpoch}',
      reference:
          'YD-${now.millisecondsSinceEpoch.toRadixString(36).toUpperCase()}',
      category: category,
      title: title.trim(),
      description: description.trim(),
      createdAt: now,
      updatedAt: now,
      status: ComplaintStatus.submitted,
      attachmentPaths: List.unmodifiable(attachmentPaths),
      messages: const [],
      relatedOrderId: order?.id,
      relatedOrderNumber: order?.orderNumber,
    );
    _complaints.insert(0, complaint);
    await _saveComplaints();
    notifyListeners();
    return complaint;
  }

  Future<void> submitRequest(SupportRequest request) async {
    await init();
    _requests.insert(0, request);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _requestsKey,
      jsonEncode(_requests.map((item) => item.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> sendMessage(
    String complaintId, {
    required String text,
    String? attachmentPath,
  }) async {
    await init();
    final index = _complaints.indexWhere(
      (complaint) => complaint.id == complaintId,
    );
    if (index < 0) {
      throw StateError('The selected support request could not be found.');
    }
    final current = _complaints[index];
    if (current.status == ComplaintStatus.closed ||
        current.status == ComplaintStatus.resolved) {
      throw StateError('This conversation is closed to new messages.');
    }
    final message = SupportMessage(
      id: 'message_${DateTime.now().microsecondsSinceEpoch}',
      text: text.trim(),
      sentAt: DateTime.now(),
      fromCustomer: true,
      attachmentPath: attachmentPath,
    );
    _complaints[index] = current.copyWith(
      updatedAt: message.sentAt,
      messages: [...current.messages, message],
    );
    await _saveComplaints();
    notifyListeners();
  }

  SupportComplaint? findComplaint(String id) {
    for (final complaint in _complaints) {
      if (complaint.id == id || complaint.reference == id) return complaint;
    }
    return null;
  }

  Future<void> _saveComplaints() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _complaintsKey,
      jsonEncode(_complaints.map((complaint) => complaint.toJson()).toList()),
    );
  }
}
