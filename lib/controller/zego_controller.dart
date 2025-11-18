import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

class ZegoController extends GetxController {
  final _service = ZegoUIKitPrebuiltCallInvitationService();

  final RxBool isZegoInitialized = false.obs;
  final RxBool loading = false.obs;

  int? _appID;
  String? _appSign;

  int? get appID => _appID;
  String? get appSign => _appSign;

  @override
  void onInit() {
    super.onInit();
    _autoInit();
  }

  Future<void> _autoInit() async {
    if (isZegoInitialized.value || loading.value) return;

    loading.value = true;
    try {
      // Get the signed-in Firebase user
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        loading.value = false;
        return;
      }

      final uid = user.uid;
      final displayName = (user.displayName ?? '').trim();
      final emailName = (user.email ?? '').trim();
      final fallbackName = emailName.isNotEmpty ? emailName : uid;
      final userName = displayName.isNotEmpty ? displayName : fallbackName;

      // Fetch Zego credentials from Firestore: usefulId/zegoIds
      final doc = await FirebaseFirestore.instance
          .collection('usefulId')
          .doc('zegoIds')
          .get();

      final data = doc.data();
      if (data == null) {
        throw Exception('Zego IDs document not found: usefulId/zegoIds');
      }

      final fetchedAppID = (data['appId'] as num?)?.toInt();
      final fetchedAppSign = data['appSignId'] as String?;
      if (fetchedAppID == null || fetchedAppSign == null || fetchedAppSign.isEmpty) {
        throw Exception('Invalid Zego IDs in Firestore');
      }

      _appID = fetchedAppID;
      _appSign = fetchedAppSign;

      // Initialize Zego invitation service
      await _service.init(
        appID: fetchedAppID,
        appSign: fetchedAppSign,
        userID: uid,
        userName: userName,
        plugins: [ZegoUIKitSignalingPlugin()],
      );

      isZegoInitialized.value = true;

      // Optionally handle accepted offline calls after heavy work:
      // ZegoUIKitPrebuiltCallInvitationService().enterAcceptedOfflineCall();
    } finally {
      loading.value = false;
    }
  }

  Future<void> deinit() async {
    if (!isZegoInitialized.value) return;
    await _service.uninit();
    isZegoInitialized.value = false;
  }

  Future<bool> sendVoiceInvitation({
    required String calleeID,
    required String calleeName,
    String? callID,
  }) async {
    if (!isZegoInitialized.value) await _autoInit();
    return _service.send(
      invitees: [ZegoCallUser(calleeID, calleeName)],
      isVideoCall: false,
      callID: callID,
      // resourceID: 'zegouikit_call', // set if you configure offline push
    );
  }

  Future<bool> sendVideoInvitation({
    required String calleeID,
    required String calleeName,
    String? callID,
  }) async {
    if (!isZegoInitialized.value) await _autoInit();
    return _service.send(
      invitees: [ZegoCallUser(calleeID, calleeName)],
      isVideoCall: true,
      callID: callID,
    );
  }
}
