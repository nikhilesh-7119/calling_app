import 'package:calling_app/controller/online_user_controller.dart';
import 'package:calling_app/controller/zego_controller.dart';
import 'package:calling_app/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnlineTab extends StatelessWidget {
  const OnlineTab({super.key});

  @override
  Widget build(BuildContext context) {
    final online = Get.find<OnlineUserController>();
    final zego = Get.find<ZegoController>();
    final auth = FirebaseAuth.instance;

    return Obx(() {
      if (online.isInitialLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      Widget buildList() {
        if (online.onlineUsers.isEmpty) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(
                height: 240,
                child: Center(child: Text('No users available')),
              ),
            ],
          );
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            final m = notification.metrics;
            final nearBottom = m.pixels >= (m.maxScrollExtent - 100);
            if (nearBottom &&
                online.hasMore.value &&
                !online.isMoreLoading.value &&
                !online.isInitialLoading.value) {
              online.fetchMoreOnline();
            }
            return false;
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: online.onlineUsers.length +
                (online.isMoreLoading.value ? 1 : 0),
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= online.onlineUsers.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final UserModel u = online.onlineUsers[index];
              final String? currentUid = auth.currentUser?.uid;
              final String calleeID = u.id;
              final String calleeName = u.name.isNotEmpty
                  ? u.name
                  : (u.email.isNotEmpty ? u.email : 'User');
              final String callID = '${currentUid ?? 'unknown'}_${calleeID}';

              Future<void> voice() => zego.sendVoiceInvitation(
                    calleeID: calleeID,
                    calleeName: calleeName,
                    callID: callID,
                  );

              Future<void> video() => zego.sendVideoInvitation(
                    calleeID: calleeID,
                    calleeName: calleeName,
                    callID: callID,
                  );

              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  child: Text(
                    (u.name.isNotEmpty
                            ? u.name[0]
                            : u.email.isNotEmpty
                                ? u.email[0]
                                : '?')
                        .toUpperCase(),
                  ),
                ),
                title: Text(
                  u.name.isNotEmpty ? u.name : 'Unknown',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(u.email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Voice call',
                      icon: const Icon(Icons.call),
                      onPressed: voice,
                    ),
                    IconButton(
                      tooltip: 'Video call',
                      icon: const Icon(Icons.videocam),
                      onPressed: video,
                    ),
                  ],
                ),
                onTap: voice,
              );
            },
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: online.refreshOnline,
        child: buildList(),
      );
    });
  }
}
