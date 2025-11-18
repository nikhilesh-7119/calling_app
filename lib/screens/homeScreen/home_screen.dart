import 'dart:math';
import 'package:calling_app/controller/auth_controller.dart';
import 'package:calling_app/controller/online_user_controller.dart';
import 'package:calling_app/controller/zego_controller.dart';
import 'package:calling_app/screens/homeScreen/offline_tab.dart';
import 'package:calling_app/screens/homeScreen/online_tab.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final authController=Get.find<AuthController>();

  Future<void> _shuffleAndCall(BuildContext context) async {
    final online = Get.find<OnlineUserController>();
    final zego = Get.find<ZegoController>();
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    if (online.onlineUsers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No users to call')),
      );
      return;
    }

    // Choose a random index in [0, users.length)
    final idx = Random().nextInt(online.onlineUsers.length);
    final user = online.onlineUsers[idx];

    final callID = '${currentUid ?? 'unknown'}_${user.id}';

    Get.snackbar('Calling to ${user.email}', 'Hello ${user.name}');

    // Send a voice call by default for shuffle
    await zego.sendVoiceInvitation(
      calleeID: user.id,
      calleeName: user.name.isNotEmpty ? user.name : (user.email.isNotEmpty ? user.email : 'User'),
      callID: callID,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Home'),
          actions: [
            IconButton(
              tooltip: 'Shuffle call',
              icon: const Icon(Icons.shuffle),
              onPressed: () => _shuffleAndCall(context),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Online'),
              Tab(text: 'Offline'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            OnlineTab(),
            OfflineTab(), // implement later as needed
          ],
        ),
        floatingActionButton: FloatingActionButton(onPressed: (){
          authController.signOut();
        },
        child: Icon(Icons.logout),
        ),
      ),
    );
  }
}
