class RealtimeUserModel {
  final String userId;
  final String status; // "online" | "offline"
  const RealtimeUserModel({required this.userId, required this.status});

  Map<String, dynamic> toJson() => {'userId': userId, 'status': status};
  factory RealtimeUserModel.fromJson(String userId, Map<Object?, Object?> json) {
    return RealtimeUserModel(
      userId: userId,
      status: (json['status'] as String?) ?? 'offline',
    );
  }
}
