import 'package:flutter/foundation.dart';

import 'package:app_fuxion_mka/data/mock_notification_data_source.dart';
import 'package:app_fuxion_mka/models/notification_template.dart';

enum NotificationPreviewWidth {
  compact(0.72),
  standard(0.88),
  wide(1);

  const NotificationPreviewWidth(this.factor);

  final double factor;
}

enum NotificationDisplayMode { collapsed, expanded }

class NotificationPreviewViewModel extends ChangeNotifier {
  NotificationPreviewViewModel({MockNotificationDataSource? dataSource})
    : template = (dataSource ?? MockNotificationDataSource()).loadTemplate() {
    _showRichMedia = template.richMedia != null;
  }

  final NotificationTemplate template;

  NotificationPreviewWidth _width = NotificationPreviewWidth.standard;
  NotificationDisplayMode _displayMode = NotificationDisplayMode.expanded;
  bool _showRichMedia = false;

  NotificationPreviewWidth get width => _width;
  NotificationDisplayMode get displayMode => _displayMode;
  bool get showRichMedia => _showRichMedia;

  void selectWidth(NotificationPreviewWidth width) {
    if (_width == width) return;
    _width = width;
    notifyListeners();
  }

  void selectDisplayMode(NotificationDisplayMode displayMode) {
    if (_displayMode == displayMode) return;
    _displayMode = displayMode;
    notifyListeners();
  }

  void setShowRichMedia(bool showRichMedia) {
    if (template.richMedia == null || _showRichMedia == showRichMedia) return;
    _showRichMedia = showRichMedia;
    notifyListeners();
  }
}
