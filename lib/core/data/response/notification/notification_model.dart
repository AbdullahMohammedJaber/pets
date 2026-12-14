import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

/// An item of `notifications`. The backend's field names aren't documented
/// yet, so the common spellings (and `...Ar` / `...En` pairs) are read.
class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final isEnglish = Intl.defaultLocale?.startsWith('en') ?? false;
    String text(List<String> keys) {
      for (final key in keys) {
        final localized = json['$key${isEnglish ? 'En' : 'Ar'}'];
        final value = localized ?? json[key];
        if (value != null && '$value'.isNotEmpty) return '$value';
      }
      return '';
    }

    return NotificationModel(
      id: '${json['id']}',
      title: text(['title']),
      body: text(['body', 'message', 'content']),
      createdAt:
          DateTime.tryParse(
            '${json['createdAt'] ?? json['createdDate'] ?? json['sentAt']}',
          )?.toLocal() ??
          DateTime.now(),
      isRead: json['isRead'] == true || json['read'] == true,
    );
  }

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
    id: id,
    title: title,
    body: body,
    createdAt: createdAt,
    isRead: isRead ?? this.isRead,
  );

  @override
  List<Object?> get props => [id, title, body, createdAt, isRead];
}
