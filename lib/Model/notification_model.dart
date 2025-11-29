class NotificationModel {
  final String? id;
  final String userId;
  final String titre;
  final String message;
  final bool isRead;
  final DateTime? dateCreation;

  NotificationModel({
    this.id,
    required this.userId,
    required this.titre,
    required this.message,
    this.isRead = false,
    this.dateCreation,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      userId: json['userId'] ?? '',
      titre: json['titre'] ?? '',
      message: json['message'] ?? '',
      isRead: json['isRead'] ?? false,
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : null,
    );
  }
}