import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app_error.dart';
import '../core/constants.dart';
import '../models/app_notification.dart';
import '../models/app_settings.dart';
import '../models/chat_message.dart';
import '../models/help_offer.dart';
import '../models/help_request.dart';
import '../models/request_history_entry.dart';
import '../models/user_profile.dart';
import '../services/local_storage_service.dart';
import '../services/seed_data.dart';

class HelpriaController extends ChangeNotifier {
  HelpriaController({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  final LocalStorageService _storage;

  bool _isLoading = true;
  AppError? _lastError;
  List<HelpRequest> _requests = [];
  List<HelpOffer> _offers = [];
  List<ChatMessage> _messages = [];
  List<AppNotification> _notifications = [];
  List<RequestHistoryEntry> _history = [];
  Set<String> _bookmarks = {};
  List<RequestFlag> _flags = [];
  UserProfile _profile = UserProfile.defaultProfile;
  AppSettings _settings = const AppSettings();

  String _searchQuery = '';
  String? _selectedLocation;
  HelpCategory? _selectedCategory;
  HelpUrgency? _selectedUrgency;
  RequestStatus? _selectedStatus;
  bool _openOnly = false;

  bool get isLoading => _isLoading;
  AppError? get lastError => _lastError;
  List<HelpRequest> get requests => List.unmodifiable(_requests);

  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    notifyListeners();
  }

  void _setError(Object error) {
    _lastError = AppErrorHandler.fromException(error);
    notifyListeners();
  }
  List<HelpOffer> get offers => List.unmodifiable(_offers);
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<RequestHistoryEntry> get history => List.unmodifiable(_history);
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;
  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  List<RequestFlag> get flags => List.unmodifiable(_flags);
  UserProfile get profile => _profile;
  AppSettings get settings => _settings;

  String get searchQuery => _searchQuery;
  String? get selectedLocation => _selectedLocation;
  HelpCategory? get selectedCategory => _selectedCategory;
  HelpUrgency? get selectedUrgency => _selectedUrgency;
  RequestStatus? get selectedStatus => _selectedStatus;
  bool get openOnly => _openOnly;

  List<String> get availableLocations {
    final set = _requests
        .where((r) => r.status != RequestStatus.draft)
        .map((r) => r.neighborhood.trim())
        .where((n) => n.isNotEmpty)
        .toSet();
    return set.toList()..sort();
  }

  int get activeFilterCount {
    var count = 0;
    if (_selectedLocation != null) count++;
    if (_selectedCategory != null) count++;
    if (_selectedUrgency != null) count++;
    if (_selectedStatus != null) count++;
    if (_openOnly && _selectedStatus == null) count++;
    return count;
  }

  int get openCount =>
      _requests.where((r) => r.status == RequestStatus.open).length;
  int get inProgressCount =>
      _requests.where((r) => r.status == RequestStatus.inProgress).length;
  int get completedCount =>
      _requests.where((r) => r.status == RequestStatus.completed).length;

  Future<void> initialize() async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      _requests = await _storage.loadRequests();
      _offers = await _storage.loadOffers();
      _messages = await _storage.loadMessages();
      _notifications = await _storage.loadNotifications();
      _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _history = await _storage.loadHistory();
      _bookmarks = await _storage.loadBookmarks();
      _flags = await _storage.loadFlags();
      _profile = await _storage.loadProfile();
      _settings = await _storage.loadSettings();

      _bootstrapMissingHistory();
      _sortRequests();
    } catch (error) {
      _setError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _bootstrapMissingHistory() {
    var added = false;
    for (final req in _requests) {
      if (_history.any((h) => h.requestId == req.id)) continue;
      added = true;
      _history.add(
        RequestHistoryEntry(
          id: 'hist-${req.id}-created',
          requestId: req.id,
          status: RequestStatus.open,
          note: 'Request posted by ${req.requesterName}',
          actorName: req.requesterName,
          timestamp: req.createdAt,
        ),
      );

      final relatedOffers = _offers
          .where((o) => o.requestId == req.id)
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      for (final offer in relatedOffers) {
        if (offer.status == OfferStatus.accepted ||
            offer.status == OfferStatus.completed) {
          _history.add(
            RequestHistoryEntry(
              id: 'hist-${req.id}-${offer.id}',
              requestId: req.id,
              status: RequestStatus.inProgress,
              note: 'Accepted help offer from ${offer.helperName}',
              actorName: req.requesterName,
              timestamp: offer.createdAt,
            ),
          );
        }
      }

      if (req.status == RequestStatus.completed) {
        _history.add(
          RequestHistoryEntry(
            id: 'hist-${req.id}-completed',
            requestId: req.id,
            status: RequestStatus.completed,
            note: 'Marked request as completed',
            actorName: req.requesterName,
            timestamp: req.updatedAt ?? req.createdAt,
          ),
        );
      }
    }
    if (added) {
      _history.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _storage.saveHistory(_history);
    }
  }

  /// Returns status history events for a request, newest first.
  List<RequestHistoryEntry> historyForRequest(String requestId) => _history
      .where((h) => h.requestId == requestId)
      .toList()
    ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

  Future<void> _recordHistory({
    required String requestId,
    required RequestStatus status,
    required String note,
    String? actorName,
  }) async {
    final entry = RequestHistoryEntry(
      id: 'hist-${DateTime.now().microsecondsSinceEpoch}',
      requestId: requestId,
      status: status,
      note: note,
      actorName: actorName ?? _profile.displayName,
      timestamp: DateTime.now(),
    );
    _history = [entry, ..._history];
    await _storage.saveHistory(_history);
  }

  void _sortRequests() {
    _requests.sort((a, b) {
      // Active requests (Open, In Progress) before Completed.
      final aClosed = a.status == RequestStatus.completed;
      final bClosed = b.status == RequestStatus.completed;
      if (aClosed != bClosed) return aClosed ? 1 : -1;

      // Sort by newest first.
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  List<HelpRequest> get filteredRequests {
    final query = _searchQuery.trim().toLowerCase();
    return _requests.where((req) {
      // Keep unpublished drafts private to the author's Activity tab.
      if (req.status == RequestStatus.draft) {
        return false;
      }
      if (_settings.neighborhoodOnly &&
          req.neighborhood.toLowerCase() != _profile.neighborhood.toLowerCase()) {
        return false;
      }
      if (_selectedLocation != null &&
          req.neighborhood.toLowerCase() != _selectedLocation!.toLowerCase()) {
        return false;
      }
      if (_selectedCategory != null && req.category != _selectedCategory) {
        return false;
      }
      if (_selectedUrgency != null && req.urgency != _selectedUrgency) {
        return false;
      }
      if (_selectedStatus != null && req.status != _selectedStatus) {
        return false;
      }
      if (_openOnly && req.status != RequestStatus.open) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${req.title} ${req.description} ${req.neighborhood} ${req.category.label} ${req.requesterName}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  List<HelpRequest> get myRequests =>
      _requests.where((r) => r.requesterId == _profile.id).toList();

  List<HelpRequest> get helpingRequests {
    final offeredIds = _offers
        .where((o) =>
            o.helperId == _profile.id && o.status != OfferStatus.withdrawn)
        .map((o) => o.requestId)
        .toSet();
    return _requests.where((r) => offeredIds.contains(r.id)).toList();
  }

  List<HelpRequest> get savedRequests =>
      _requests.where((r) => _bookmarks.contains(r.id)).toList();

  int get pendingOffersOnMyRequests => _offers.where((o) {
        if (o.status != OfferStatus.offered) return false;
        final req = findRequestById(o.requestId);
        return req != null && isOwnedByMe(req);
      }).length;

  int pendingOfferCountForRequest(String requestId) => _offers
      .where((o) => o.requestId == requestId && o.status == OfferStatus.offered)
      .length;

  List<HelpOffer> get myOffers => _offers
      .where((o) => o.helperId == _profile.id)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int get myActiveOffersCount => myOffers
      .where(
        (o) => o.status == OfferStatus.offered || o.status == OfferStatus.accepted,
      )
      .length;

  List<HelpOffer> offersForRequest(String requestId) =>
      _offers.where((o) => o.requestId == requestId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  bool isBookmarked(String requestId) => _bookmarks.contains(requestId);

  bool isFlagged(String requestId) =>
      _flags.any((f) => f.requestId == requestId);

  bool isOwnedByMe(HelpRequest request) => request.requesterId == _profile.id;

  bool hasActiveOfferFromMe(String requestId) => _offers.any(
        (o) =>
            o.requestId == requestId &&
            o.helperId == _profile.id &&
            o.status != OfferStatus.withdrawn,
      );

  HelpRequest? findRequestById(String id) {
    for (final req in _requests) {
      if (req.id == id) return req;
    }
    return null;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setLocationFilter(String? location) {
    _selectedLocation = location;
    notifyListeners();
  }

  void setCategoryFilter(HelpCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setUrgencyFilter(HelpUrgency? urgency) {
    _selectedUrgency = urgency;
    notifyListeners();
  }

  void setStatusFilter(RequestStatus? status) {
    _selectedStatus = status;
    if (status != null) {
      _openOnly = status == RequestStatus.open;
    } else {
      _openOnly = false;
    }
    notifyListeners();
  }

  void setOpenOnly(bool value) {
    _openOnly = value;
    _selectedStatus = value ? RequestStatus.open : null;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedLocation = null;
    _selectedCategory = null;
    _selectedUrgency = null;
    _selectedStatus = null;
    _openOnly = false;
    notifyListeners();
  }

  Future<HelpRequest> createRequest({
    required String title,
    required String description,
    required HelpCategory category,
    required HelpUrgency urgency,
    required String neighborhood,
    required String timeframe,
    String? contactNote,
    bool publish = true,
  }) async {
    final now = DateTime.now();
    final request = HelpRequest(
      id: 'req-${now.microsecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      category: category,
      urgency: urgency,
      status: publish ? RequestStatus.open : RequestStatus.draft,
      neighborhood: neighborhood.trim(),
      timeframe: timeframe.trim(),
      requesterId: _profile.id,
      requesterName: _profile.displayName,
      createdAt: now,
      contactNote: contactNote?.trim().isEmpty == true ? null : contactNote?.trim(),
    );

    _requests = [request, ..._requests];
    _sortRequests();
    await _storage.saveRequests(_requests);
    await _recordHistory(
      requestId: request.id,
      status: request.status,
      note: publish
          ? 'Posted and published as Open'
          : 'Saved as a private draft',
    );
    notifyListeners();
    return request;
  }

  Future<void> publishRequest(String requestId) async {
    final existing = findRequestById(requestId);
    if (existing == null || existing.status != RequestStatus.draft) return;
    await updateRequest(existing.copyWith(status: RequestStatus.open));
    await _recordHistory(
      requestId: requestId,
      status: RequestStatus.open,
      note: 'Draft published to community feed',
    );
    notifyListeners();
  }

  Future<bool> updateRequest(HelpRequest updated) async {
    final index = _requests.indexWhere((r) => r.id == updated.id);
    if (index == -1) return false;

    final next = List<HelpRequest>.from(_requests);
    next[index] = updated.copyWith(updatedAt: DateTime.now());
    _requests = next;
    _sortRequests();
    await _storage.saveRequests(_requests);
    notifyListeners();
    return true;
  }

  /// Edits a help request only if the current user is the owner.
  Future<bool> editOwnRequest(HelpRequest updated) async {
    final existing = findRequestById(updated.id);
    if (existing == null || !isOwnedByMe(existing)) return false;
    final ok = await updateRequest(
      updated.copyWith(requesterId: existing.requesterId),
    );
    if (ok) {
      await _recordHistory(
        requestId: updated.id,
        status: updated.status,
        note: 'Request details updated',
      );
      notifyListeners();
    }
    return ok;
  }

  /// Updates a request's status only if the current user is the requester.
  Future<bool> updateOwnRequestStatus(
    String requestId,
    RequestStatus status,
  ) async {
    final existing = findRequestById(requestId);
    if (existing == null || !isOwnedByMe(existing)) return false;
    if (!RequestStatus.workflowStatuses.contains(status)) return false;
    if (existing.status == status) return true;
    final ok = await updateRequest(existing.copyWith(status: status));
    if (ok) {
      await _recordHistory(
        requestId: requestId,
        status: status,
        note: 'Status changed from ${existing.status.label} to ${status.label}',
      );
      notifyListeners();
    }
    return ok;
  }

  Future<bool> updateRequestStatus(String requestId, RequestStatus status) {
    return updateOwnRequestStatus(requestId, status);
  }

  /// Deletes a help request only if the current user is the owner.
  Future<bool> deleteOwnRequest(String requestId) async {
    final existing = findRequestById(requestId);
    if (existing == null || !isOwnedByMe(existing)) return false;
    await deleteRequest(requestId);
    return true;
  }

  Future<void> deleteRequest(String requestId) async {
    _requests = _requests.where((r) => r.id != requestId).toList();
    _offers = _offers.where((o) => o.requestId != requestId).toList();
    _messages = _messages.where((m) => m.requestId != requestId).toList();
    _notifications =
        _notifications.where((n) => n.requestId != requestId).toList();
    _history = _history.where((h) => h.requestId != requestId).toList();
    _bookmarks.remove(requestId);
    _flags = _flags.where((f) => f.requestId != requestId).toList();

    await _storage.saveRequests(_requests);
    await _storage.saveOffers(_offers);
    await _storage.saveMessages(_messages);
    await _storage.saveNotifications(_notifications);
    await _storage.saveHistory(_history);
    await _storage.saveBookmarks(_bookmarks);
    await _storage.saveFlags(_flags);
    notifyListeners();
  }

  /// Restores a recently deleted request (e.g., from an Undo action).
  Future<void> restoreRequest(HelpRequest request) async {
    if (findRequestById(request.id) != null) return;
    _requests = [request, ..._requests];
    _sortRequests();
    await _storage.saveRequests(_requests);
    notifyListeners();
  }

  Future<HelpOffer> submitOffer({
    required String requestId,
    required String message,
  }) async {
    final now = DateTime.now();
    final offer = HelpOffer(
      id: 'off-${now.microsecondsSinceEpoch}',
      requestId: requestId,
      helperId: _profile.id,
      helperName: _profile.displayName,
      message: message.trim(),
      status: OfferStatus.offered,
      createdAt: now,
    );

    _offers = [offer, ..._offers];
    await _storage.saveOffers(_offers);

    final req = findRequestById(requestId);
    if (req != null && req.status == RequestStatus.open) {
      await _recordHistory(
        requestId: requestId,
        status: RequestStatus.inProgress,
        note: 'Offer submitted by ${offer.helperName}',
        actorName: offer.helperName,
      );
      await updateRequest(req.copyWith(status: RequestStatus.inProgress));
    } else {
      if (req != null) {
        await _recordHistory(
          requestId: requestId,
          status: req.status,
          note: 'Offer submitted by ${offer.helperName}',
          actorName: offer.helperName,
        );
      }
      notifyListeners();
    }
    return offer;
  }

  Future<void> withdrawMyOffer(String requestId) async {
    _offers = _offers.map((o) {
      if (o.requestId == requestId &&
          o.helperId == _profile.id &&
          o.status != OfferStatus.withdrawn) {
        return o.copyWith(status: OfferStatus.withdrawn);
      }
      return o;
    }).toList();
    await _storage.saveOffers(_offers);

    final stillHasActiveOffers = _offers.any(
      (o) =>
          o.requestId == requestId &&
          (o.status == OfferStatus.offered || o.status == OfferStatus.accepted),
    );
    final req = findRequestById(requestId);
    if (!stillHasActiveOffers &&
        req != null &&
        req.status == RequestStatus.inProgress) {
      await _recordHistory(
        requestId: requestId,
        status: RequestStatus.open,
        note: 'Offer withdrawn by ${_profile.displayName}; reopened request',
      );
      await updateRequest(req.copyWith(status: RequestStatus.open));
    } else {
      if (req != null) {
        await _recordHistory(
          requestId: requestId,
          status: req.status,
          note: 'Offer withdrawn by ${_profile.displayName}',
        );
      }
      notifyListeners();
    }
  }

  /// Accepts a community member's offer (requester only) and marks request In Progress.
  Future<bool> acceptOffer({
    required String requestId,
    required String offerId,
  }) async {
    final req = findRequestById(requestId);
    if (req == null || !isOwnedByMe(req)) return false;

    var found = false;
    _offers = _offers.map((o) {
      if (o.requestId == requestId && o.id == offerId) {
        found = true;
        return o.copyWith(status: OfferStatus.accepted);
      }
      return o;
    }).toList();

    if (!found) return false;
    await _storage.saveOffers(_offers);

    final acceptedOffer = findOfferById(offerId);
    await _recordHistory(
      requestId: requestId,
      status: req.status == RequestStatus.open
          ? RequestStatus.inProgress
          : req.status,
      note: acceptedOffer != null
          ? 'Accepted offer from ${acceptedOffer.helperName}'
          : 'Accepted a community help offer',
    );
    await _pushNotification(
      type: NotificationType.offerAccepted,
      title: 'Offer accepted!',
      body: acceptedOffer != null
          ? '${acceptedOffer.helperName}\'s offer for "${req.title}" was accepted. Tap to message privately.'
          : 'An offer for "${req.title}" was accepted.',
      requestId: requestId,
      offerId: offerId,
    );

    if (req.status == RequestStatus.open) {
      await updateRequest(req.copyWith(status: RequestStatus.inProgress));
    } else {
      notifyListeners();
    }
    return true;
  }

  /// Declines a community member's offer (requester only).
  Future<bool> declineOffer({
    required String requestId,
    required String offerId,
  }) async {
    final req = findRequestById(requestId);
    if (req == null || !isOwnedByMe(req)) return false;

    var found = false;
    _offers = _offers.map((o) {
      if (o.requestId == requestId && o.id == offerId) {
        found = true;
        return o.copyWith(status: OfferStatus.declined);
      }
      return o;
    }).toList();

    if (!found) return false;
    await _storage.saveOffers(_offers);

    final declinedOffer = findOfferById(offerId);
    final hasActiveOffer = _offers.any(
      (o) =>
          o.requestId == requestId &&
          (o.status == OfferStatus.offered || o.status == OfferStatus.accepted),
    );
    if (!hasActiveOffer && req.status == RequestStatus.inProgress) {
      await _recordHistory(
        requestId: requestId,
        status: RequestStatus.open,
        note: declinedOffer != null
            ? 'Declined offer from ${declinedOffer.helperName}; reopened request'
            : 'Declined offer; reopened request',
      );
      await updateRequest(req.copyWith(status: RequestStatus.open));
    } else {
      await _recordHistory(
        requestId: requestId,
        status: req.status,
        note: declinedOffer != null
            ? 'Declined offer from ${declinedOffer.helperName}'
            : 'Declined an offer',
      );
      notifyListeners();
    }
    return true;
  }

  /// Marks an accepted offer as completed and resolves the request (requester only).
  Future<bool> completeOffer({
    required String requestId,
    required String offerId,
  }) async {
    final req = findRequestById(requestId);
    if (req == null || !isOwnedByMe(req)) return false;

    var found = false;
    _offers = _offers.map((o) {
      if (o.requestId == requestId && o.id == offerId) {
        found = true;
        return o.copyWith(status: OfferStatus.completed);
      }
      return o;
    }).toList();

    if (!found) return false;
    await _storage.saveOffers(_offers);
    final completedOffer = findOfferById(offerId);
    await _recordHistory(
      requestId: requestId,
      status: RequestStatus.completed,
      note: completedOffer != null
          ? 'Help completed by ${completedOffer.helperName}'
          : 'Request marked as completed',
    );
    await updateRequest(req.copyWith(status: RequestStatus.completed));
    return true;
  }

  Future<void> toggleBookmark(String requestId) async {
    if (_bookmarks.contains(requestId)) {
      _bookmarks.remove(requestId);
    } else {
      _bookmarks.add(requestId);
    }
    await _storage.saveBookmarks(_bookmarks);
    notifyListeners();
  }

  Future<void> flagRequest({
    required String requestId,
    required String reason,
  }) async {
    _flags = [
      RequestFlag(
        requestId: requestId,
        reason: reason,
        createdAt: DateTime.now(),
      ),
      ..._flags.where((f) => f.requestId != requestId),
    ];
    await _storage.saveFlags(_flags);
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile updated) async {
    _profile = updated;
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  HelpOffer? findOfferById(String offerId) {
    for (final offer in _offers) {
      if (offer.id == offerId) return offer;
    }
    return null;
  }

  /// Returns true only for the requester or accepted volunteer on an accepted/completed offer.
  bool canMessageForOffer(HelpOffer offer) {
    final req = findRequestById(offer.requestId);
    if (req == null) return false;
    final allowedStatus = offer.status == OfferStatus.accepted ||
        offer.status == OfferStatus.completed;
    if (!allowedStatus) return false;
    return isOwnedByMe(req) || offer.helperId == _profile.id;
  }

  List<ChatMessage> messagesForOffer(String offerId) => _messages
      .where((m) => m.offerId == offerId)
      .toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  final StreamController<List<ChatMessage>> _messagesStreamController =
      StreamController<List<ChatMessage>>.broadcast();
  final StreamController<Map<String, String>> _typingStreamController =
      StreamController<Map<String, String>>.broadcast();
  final StreamController<AppNotification> _notificationStreamController =
      StreamController<AppNotification>.broadcast();
  final Map<String, String> _typingByOffer = {};

  Stream<AppNotification> get notificationStream =>
      _notificationStreamController.stream;

  @override
  void dispose() {
    _messagesStreamController.close();
    _typingStreamController.close();
    _notificationStreamController.close();
    super.dispose();
  }

  Future<void> _pushNotification({
    required NotificationType type,
    required String title,
    required String body,
    required String requestId,
    required String offerId,
  }) async {
    final notification = AppNotification(
      id: 'ntf-${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      title: title,
      body: body,
      requestId: requestId,
      offerId: offerId,
      createdAt: DateTime.now(),
    );
    _notifications = [notification, ..._notifications];
    await _storage.saveNotifications(_notifications);
    if (!_notificationStreamController.isClosed) {
      _notificationStreamController.add(notification);
    }
  }

  Future<void> markNotificationRead(String notificationId) async {
    var changed = false;
    _notifications = _notifications.map((n) {
      if (n.id == notificationId && !n.isRead) {
        changed = true;
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    if (changed) {
      await _storage.saveNotifications(_notifications);
      notifyListeners();
    }
  }

  Future<void> markAllNotificationsRead() async {
    if (unreadNotificationsCount == 0) return;
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _storage.saveNotifications(_notifications);
    notifyListeners();
  }

  Future<void> clearNotifications() async {
    _notifications = [];
    await _storage.saveNotifications(_notifications);
    notifyListeners();
  }

  void _emitMessages() {
    if (!_messagesStreamController.isClosed) {
      _messagesStreamController.add(List.unmodifiable(_messages));
    }
  }

  /// Real-time stream of messages for a specific offer conversation.
  Stream<List<ChatMessage>> watchMessagesForOffer(String offerId) {
    late StreamSubscription<List<ChatMessage>> subscription;
    late StreamController<List<ChatMessage>> out;
    out = StreamController<List<ChatMessage>>(
      onListen: () {
        out.add(messagesForOffer(offerId));
        subscription = _messagesStreamController.stream.listen(
          (all) {
            final filtered = all.where((m) => m.offerId == offerId).toList()
              ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
            if (!out.isClosed) out.add(filtered);
          },
          onDone: () {
            if (!out.isClosed) out.close();
          },
        );
      },
      onCancel: () => subscription.cancel(),
    );
    return out.stream;
  }

  /// Real-time typing indicator stream for a conversation (sender name or null).
  Stream<String?> watchTypingForOffer(String offerId) {
    late StreamSubscription<Map<String, String>> subscription;
    late StreamController<String?> out;
    out = StreamController<String?>(
      onListen: () {
        out.add(_typingByOffer[offerId]);
        subscription = _typingStreamController.stream.listen(
          (map) {
            if (!out.isClosed) out.add(map[offerId]);
          },
          onDone: () {
            if (!out.isClosed) out.close();
          },
        );
      },
      onCancel: () => subscription.cancel(),
    );
    return out.stream;
  }

  void setPartnerTyping({required String offerId, String? senderName}) {
    if (senderName == null || senderName.trim().isEmpty) {
      _typingByOffer.remove(offerId);
    } else {
      _typingByOffer[offerId] = senderName.trim();
    }
    if (!_typingStreamController.isClosed) {
      _typingStreamController.add(Map.unmodifiable(_typingByOffer));
    }
  }

  /// Pushes an incoming message into the real-time conversation stream.
  Future<ChatMessage?> receiveMessage({
    required String requestId,
    required String offerId,
    required String senderId,
    required String senderName,
    required String body,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty || trimmed.length > AppConstants.maxChatMessageLength) {
      return null;
    }

    final offer = findOfferById(offerId);
    if (offer == null || offer.requestId != requestId) return null;
    final allowedStatus = offer.status == OfferStatus.accepted ||
        offer.status == OfferStatus.completed;
    if (!allowedStatus) return null;

    final message = ChatMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      requestId: requestId,
      offerId: offerId,
      senderId: senderId,
      senderName: senderName.trim().isEmpty ? 'Neighbor' : senderName.trim(),
      body: trimmed,
      createdAt: DateTime.now(),
    );

    _messages = [..._messages, message];
    await _storage.saveMessages(_messages);
    _emitMessages();

    final snippet =
        trimmed.length > 72 ? '${trimmed.substring(0, 72)}...' : trimmed;
    await _pushNotification(
      type: NotificationType.newMessage,
      title: 'New message from ${message.senderName}',
      body: snippet,
      requestId: requestId,
      offerId: offerId,
    );

    notifyListeners();
    return message;
  }

  /// Sends a simulated real-time reply from the other participant for local demo testing.
  Future<void> simulateIncomingReply({
    required String requestId,
    required String offerId,
  }) async {
    final request = findRequestById(requestId);
    final offer = findOfferById(offerId);
    if (request == null || offer == null || !canMessageForOffer(offer)) return;

    final isRequester = isOwnedByMe(request);
    final senderId = isRequester ? offer.helperId : request.requesterId;
    final senderName = isRequester ? offer.helperName : request.requesterName;

    setPartnerTyping(offerId: offerId, senderName: senderName);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    setPartnerTyping(offerId: offerId, senderName: null);

    await receiveMessage(
      requestId: requestId,
      offerId: offerId,
      senderId: senderId,
      senderName: senderName,
      body: isRequester
          ? 'Got it! On my way — I will update you when I arrive.'
          : 'Thank you so much! That timing works great for me.',
    );
  }

  Future<ChatMessage?> sendMessage({
    required String requestId,
    required String offerId,
    required String body,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty || trimmed.length > AppConstants.maxChatMessageLength) {
      return null;
    }

    final offer = findOfferById(offerId);
    if (offer == null || offer.requestId != requestId || !canMessageForOffer(offer)) {
      return null;
    }

    final message = ChatMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      requestId: requestId,
      offerId: offerId,
      senderId: _profile.id,
      senderName: _profile.displayName,
      body: trimmed,
      createdAt: DateTime.now(),
    );

    _messages = [..._messages, message];
    await _storage.saveMessages(_messages);
    _emitMessages();

    final snippet =
        trimmed.length > 72 ? '${trimmed.substring(0, 72)}...' : trimmed;
    await _pushNotification(
      type: NotificationType.newMessage,
      title: 'New message from ${message.senderName}',
      body: snippet,
      requestId: requestId,
      offerId: offerId,
    );

    notifyListeners();
    return message;
  }

  Future<void> resetDemoData() async {
    _requests = SeedData.initialRequests();
    _offers = SeedData.initialOffers();
    _messages = [];
    _notifications = [];
    _history = [];
    _bookmarks = {};
    _flags = [];
    _profile = UserProfile.defaultProfile;
    _settings = const AppSettings();
    clearFilters();

    _bootstrapMissingHistory();
    await _storage.saveRequests(_requests);
    await _storage.saveOffers(_offers);
    await _storage.saveMessages(_messages);
    await _storage.saveNotifications(_notifications);
    await _storage.saveHistory(_history);
    await _storage.saveBookmarks(_bookmarks);
    await _storage.saveFlags(_flags);
    await _storage.saveProfile(_profile);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> clearAllLocalData() async {
    await _storage.clearAll();
    _requests = [];
    _offers = [];
    _messages = [];
    _notifications = [];
    _history = [];
    _bookmarks = {};
    _flags = [];
    clearFilters();
    notifyListeners();
  }
}
