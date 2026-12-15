class NotificationRichMedia {
  const NotificationRichMedia({
    required this.badge,
    required this.headline,
    required this.caption,
  });

  final String badge;
  final String headline;
  final String caption;

  factory NotificationRichMedia.fromJson(Map<String, dynamic> json) {
    return NotificationRichMedia(
      badge: json['badge'] as String,
      headline: json['headline'] as String,
      caption: json['caption'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'badge': badge, 'headline': headline, 'caption': caption};
  }
}

class NotificationTemplate {
  const NotificationTemplate({
    required this.title,
    required this.body,
    this.richMedia,
  });

  final String title;
  final String body;
  final NotificationRichMedia? richMedia;

  factory NotificationTemplate.fromJson(Map<String, dynamic> json) {
    final richMediaJson = json['richMedia'];
    if (richMediaJson != null && richMediaJson is! Map<String, dynamic>) {
      throw const FormatException(
        'Notification richMedia JSON must be an object or null',
      );
    }

    return NotificationTemplate(
      title: json['title'] as String,
      body: json['body'] as String,
      richMedia: richMediaJson == null
          ? null
          : NotificationRichMedia.fromJson(richMediaJson),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      if (richMedia != null) 'richMedia': richMedia!.toJson(),
    };
  }
}
