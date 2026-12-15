import 'package:app_fuxion_mka/data/mock_notification_data_source.dart';
import 'package:app_fuxion_mka/models/notification_template.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mock notification template decodes and serializes rich media', () {
    final template = MockNotificationDataSource().loadTemplate();
    final decoded = NotificationTemplate.fromJson(template.toJson());

    expect(decoded.title, template.title);
    expect(decoded.body, template.body);
    expect(decoded.richMedia?.badge, 'EARLY ACCESS');
    expect(decoded.richMedia?.headline, template.richMedia?.headline);
  });

  test('rich media is optional in notification template JSON', () {
    const template = NotificationTemplate(
      title: 'Simple update',
      body: 'Your report is ready.',
    );

    final json = template.toJson();
    final decoded = NotificationTemplate.fromJson(json);

    expect(json.containsKey('richMedia'), isFalse);
    expect(decoded.richMedia, isNull);
  });
}
