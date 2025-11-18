import 'package:calling_app/controller/offline_user_controller.dart';
import 'package:calling_app/controller/online_user_controller.dart';
import 'package:calling_app/controller/presence_controller.dart';
import 'package:calling_app/controller/zego_controller.dart';
import 'package:calling_app/screens/authScreen/auth_screen.dart';
import 'package:calling_app/screens/homeScreen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthGateway extends StatelessWidget {
  const AuthGateway({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          if (!Get.isRegistered<ZegoController>()) {
            Get.put(ZegoController(), permanent: true);
          }
          if (!Get.isRegistered<OnlineUserController>()) {
            Get.put(OnlineUserController(), permanent: true);
          }
          if (!Get.isRegistered<OfflineUserController>()) {
            Get.put(OfflineUserController(), permanent: true);
          }
          if (!Get.isRegistered<PresenceController>()) {
            Get.put(PresenceController(), permanent: true);
          }
          final uid = snapshot.data!.uid;
          Get.find<PresenceController>().start(uid);
          return HomeScreen();
        }
        return AuthScreen();
      },
    );
  }
}
