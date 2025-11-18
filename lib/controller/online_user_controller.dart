import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/presence_service.dart';

class OnlineUserController extends GetxController {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final PresenceService _presence;

  OnlineUserController({PresenceService? presence})
      : _presence = presence ?? PresenceService();

  // Public state
  final RxList<UserModel> onlineUsers = <UserModel>[].obs;
  final RxInt usersLength = 0.obs;
  final RxBool isInitialLoading = false.obs;
  final RxBool isMoreLoading = false.obs;
  final RxBool hasMore = true.obs;

  // Pagination
  static const int pageSize = 20;
  DocumentSnapshot<Map<String, dynamic>>? _lastDoc;

  Query<Map<String, dynamic>> _baseQuery() {
    return _db.collection('users').orderBy('name', descending: false);
  }

  @override
  void onInit() {
    super.onInit();
    fetchInitialOnline();
  }

  Future<void> refreshOnline() async {
    _lastDoc = null;
    hasMore.value = true;
    onlineUsers.clear();
    usersLength.value = 0;
    await fetchInitialOnline();
  }

  Future<void> fetchInitialOnline() async {
    if (isInitialLoading.value) return;
    isInitialLoading.value = true;
    try {
      final snap = await _baseQuery().limit(pageSize).get();
      final rawDocs = snap.docs;
      final currentUid = _auth.currentUser?.uid;

      final visibleDocs = rawDocs.where((d) => d.id != currentUid).toList();
      final models = visibleDocs
          .map((d) => UserModel.fromMap(d.data(), id: d.id))
          .toList();

      // Presence check for the current page
      final statuses =
          await _presence.getStatusesForUids(models.map((m) => m.id).toList());
      final filtered = models
          .where((m) => (statuses[m.id] ?? 'offline') == 'online')
          .toList();

      onlineUsers.assignAll(filtered);
      usersLength.value = onlineUsers.length;

      _lastDoc = rawDocs.isNotEmpty ? rawDocs.last : null;
      hasMore.value = rawDocs.length == pageSize;
    } finally {
      isInitialLoading.value = false;
    }
  }

  Future<void> fetchMoreOnline() async {
    if (!hasMore.value || isMoreLoading.value) return;
    if (_lastDoc == null) {
      hasMore.value = false;
      return;
    }
    isMoreLoading.value = true;
    try {
      final snap = await _baseQuery()
          .startAfterDocument(_lastDoc!)
          .limit(pageSize)
          .get();

      final rawDocs = snap.docs;
      final currentUid = _auth.currentUser?.uid;

      final visibleDocs = rawDocs.where((d) => d.id != currentUid).toList();
      final models = visibleDocs
          .map((d) => UserModel.fromMap(d.data(), id: d.id))
          .toList();

      final statuses =
          await _presence.getStatusesForUids(models.map((m) => m.id).toList());
      final filtered = models
          .where((m) => (statuses[m.id] ?? 'offline') == 'online')
          .toList();

      onlineUsers.addAll(filtered);
      usersLength.value = onlineUsers.length;

      _lastDoc = rawDocs.isNotEmpty ? rawDocs.last : _lastDoc;
      hasMore.value = rawDocs.length == pageSize;
    } finally {
      isMoreLoading.value = false;
    }
  }
}
