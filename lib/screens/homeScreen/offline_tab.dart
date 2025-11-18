import 'package:calling_app/controller/offline_user_controller.dart';
import 'package:calling_app/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OfflineTab extends StatelessWidget {
  const OfflineTab({super.key});

  @override
  Widget build(BuildContext context) {
    final offline = Get.find<OfflineUserController>();

    return Obx(() {
      if (offline.isInitialLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      Widget buildList() {
        if (offline.offlineUsers.isEmpty) {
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
                offline.hasMore.value &&
                !offline.isMoreLoading.value &&
                !offline.isInitialLoading.value) {
              offline.fetchMoreOffline();
            }
            return false;
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: offline.offlineUsers.length +
                (offline.isMoreLoading.value ? 1 : 0),
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= offline.offlineUsers.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final UserModel u = offline.offlineUsers[index];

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
              );
            },
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: offline.refreshOffline,
        child: buildList(),
      );
    });
  }
}
