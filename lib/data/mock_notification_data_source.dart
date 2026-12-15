import 'dart:convert';

import 'package:app_fuxion_mka/models/notification_template.dart';

const mockNotificationTemplateJson = '''
{
  "title": "A new season starts here",
  "body": "Explore fresh arrivals picked for you. Your early access is ready now, with special pieces curated for your style.",
  "richMedia": {
    "badge": "EARLY ACCESS",
    "headline": "Summer essentials",
    "caption": "Explore the new collection"
  }
}
''';

class MockNotificationDataSource {
  NotificationTemplate loadTemplate() {
    final decoded = jsonDecode(mockNotificationTemplateJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Notification template JSON must contain an object',
      );
    }
    return NotificationTemplate.fromJson(decoded);
  }
}
