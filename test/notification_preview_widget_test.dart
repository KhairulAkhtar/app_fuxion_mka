import 'package:app_fuxion_mka/viewmodels/notification_preview_view_model.dart';
import 'package:app_fuxion_mka/views/notification_preview_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('preview adapts width, collapsed state, and rich media', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => NotificationPreviewViewModel(),
        child: const MaterialApp(home: NotificationPreviewPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'initial preview layout');

    expect(find.text('A new season starts here'), findsOneWidget);
    expect(find.text('EARLY ACCESS'), findsOneWidget);

    final standardWidth = tester.getSize(
      find.byKey(const Key('notification-card')),
    );
    await tester.tap(find.text('Compact'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'compact preview layout');
    final compactWidth = tester.getSize(
      find.byKey(const Key('notification-card')),
    );
    expect(compactWidth.width, lessThan(standardWidth.width));

    await tester.tap(find.text('Wide'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'wide preview layout');
    final wideWidth = tester.getSize(
      find.byKey(const Key('notification-card')),
    );
    expect(wideWidth.width, greaterThan(compactWidth.width));

    await tester.tap(find.text('Collapsed'));
    await tester.pumpAndSettle();
    expect(find.text('Expand to view the full message'), findsOneWidget);
    expect(find.text('EARLY ACCESS'), findsNothing);

    await tester.tap(find.text('Expanded'));
    await tester.pumpAndSettle();
    expect(find.text('EARLY ACCESS'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('EARLY ACCESS'), findsNothing);
  });
}
