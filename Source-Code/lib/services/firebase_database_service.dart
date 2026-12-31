import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_notification.dart';
import '../models/chat_message.dart';
import '../models/help_offer.dart';
import '../models/help_request.dart';
import '../models/request_history_entry.dart';
import '../models/user_profile.dart';
import 'firebase_config.dart';

/// Cloud Firestore + Firebase Auth repository for Helpria.
///
/// Stores and streams:
/// - `users` (profiles; credentials handled strictly by Firebase Auth)
/// - `requests` (help requests & status updates)
/// - `offers` (volunteer offers & acceptance state)
/// - `messages` (private real-time chat scoped to accepted offers)
/// - `history` (status timeline audit entries)
/// - `notifications` (message & accepted offer alerts)
class FirebaseDatabaseService {
  FirebaseDatabaseService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  // ---- Collection references ----
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreCollections.users);
  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection(FirestoreCollections.requests);
  CollectionReference<Map<String, dynamic>> get _offers =>
      _firestore.collection(FirestoreCollections.offers);
  CollectionReference<Map<String, dynamic>> get _messages =>
      _firestore.collection(FirestoreCollections.messages);
  CollectionReference<Map<String, dynamic>> get _history =>
      _firestore.collection(FirestoreCollections.history);
  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection(FirestoreCollections.notifications);

  // ---- User Accounts (Firebase Auth + Firestore users/{uid}) ----
  Future<UserProfile> registerAccount({
    required String fullName,
    required String email,
    required String phone,
    required String neighborhood,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final uid = credential.user!.uid;
    final profile = UserProfile(
      id: uid,
      displayName: fullName.trim(),
      neighborhood: neighborhood.trim(),
      bio: '',
      skills: const [],
    );

    await _users.doc(uid).set({
      ...profile.toJson(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return profile;
  }

  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    return credential.user;
  }

  Future<void> signOut() => _auth.signOut();

  Future<UserProfile?> fetchUserProfile(String uid) async {
    final snap = await _users.doc(uid).get();
    final data = snap.data();
    if (data == null) return null;
    return UserProfile.fromJson(data);
  }

  Future<void> saveUserProfile(UserProfile profile) {
    return _users.doc(profile.id).set(
          profile.toJson(),
          SetOptions(merge: true),
        );
  }

  // ---- Help Requests (`requests/{requestId}`) ----
  Stream<List<HelpRequest>> watchPublishedRequests() {
    return _requests
        .where('status', isNotEqualTo: RequestStatus.draft.name)
        .orderBy('status')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => HelpRequest.fromJson({...doc.data(), 'id': doc.id}))
              .toList(),
        );
  }

  Future<void> saveRequest(HelpRequest request) {
    return _requests.doc(request.id).set(
          request.toJson(),
          SetOptions(merge: true),
        );
  }

  Future<void> updateRequestStatus({
    required String requestId,
    required RequestStatus status,
  }) {
    return _requests.doc(requestId).update({
      'status': status.name,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteRequest(String requestId) async {
    await _requests.doc(requestId).delete();
  }

  // ---- Help Offers (`offers/{offerId}`) ----
  Stream<List<HelpOffer>> watchOffersForRequest(String requestId) {
    return _offers
        .where('requestId', isEqualTo: requestId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => HelpOffer.fromJson({...doc.data(), 'id': doc.id}))
              .toList(),
        );
  }

  Future<void> saveOffer({
    required HelpOffer offer,
    required String requesterId,
  }) {
    return _offers.doc(offer.id).set({
      ...offer.toJson(),
      'requesterId': requesterId,
    });
  }

  Future<void> updateOfferStatus({
    required String offerId,
    required OfferStatus status,
  }) {
    return _offers.doc(offerId).update({'status': status.name});
  }

  // ---- Private Messages (`messages/{messageId}`) ----
  Stream<List<ChatMessage>> watchMessagesForOffer(String offerId) {
    return _messages
        .where('offerId', isEqualTo: offerId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ChatMessage.fromJson({...doc.data(), 'id': doc.id}))
              .toList(),
        );
  }

  Future<void> sendMessage({
    required ChatMessage message,
    required String requesterId,
    required String helperId,
  }) {
    return _messages.doc(message.id).set({
      ...message.toJson(),
      'requesterId': requesterId,
      'helperId': helperId,
    });
  }

  // ---- Request Status History (`history/{entryId}`) ----
  Stream<List<RequestHistoryEntry>> watchHistoryForRequest(String requestId) {
    return _history
        .where('requestId', isEqualTo: requestId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (doc) => RequestHistoryEntry.fromJson(
                  {...doc.data(), 'id': doc.id},
                ),
              )
              .toList(),
        );
  }

  Future<void> recordHistory(RequestHistoryEntry entry) {
    return _history.doc(entry.id).set(entry.toJson());
  }

  // ---- Notifications (`notifications/{notificationId}`) ----
  Stream<List<AppNotification>> watchNotificationsForUser(String recipientId) {
    return _notifications
        .where('recipientId', isEqualTo: recipientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (doc) => AppNotification.fromJson(
                  {...doc.data(), 'id': doc.id},
                ),
              )
              .toList(),
        );
  }

  Future<void> saveNotification({
    required AppNotification notification,
    required String recipientId,
  }) {
    return _notifications.doc(notification.id).set({
      ...notification.toJson(),
      'recipientId': recipientId,
    });
  }
}
