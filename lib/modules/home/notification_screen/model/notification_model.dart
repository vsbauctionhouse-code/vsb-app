class NotificationResponse {
  final int? code;
  final String? message;
  final List<AppNotification>? data;

  NotificationResponse({
    this.code,
    this.message,
    this.data,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      code: json['code'],
      message: json['message'],
      data: json['data'] != null
          ? List<AppNotification>.from(
        json['data'].map((x) => AppNotification.fromJson(x)),
      )
          : [],
    );
  }
}

class AppNotification {
  final String? id;
  final String? title;
  final String? message;
  final String? addedDate;

  AppNotification({
    this.id,
    this.title,
    this.message,
    this.addedDate,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['_id'],
      title: json['title'],
      message: json['message'],
      addedDate: json['addedDate'],
    );
  }
}