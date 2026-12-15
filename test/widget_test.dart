import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_fuxion_mka/data/campaign_cache.dart';
import 'package:app_fuxion_mka/main.dart';
import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:app_fuxion_mka/repositories/campaign_repository.dart';

void main() {
  testWidgets('campaign dashboard displays mock campaign health', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(repository: CampaignRepository(cache: _MemoryCampaignCache())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Campaign health'), findsOneWidget);
    expect(find.text('Active campaigns'), findsOneWidget);
    expect(find.text('Year-End Launch'), findsOneWidget);
    expect(find.text('Weekly Newsletter'), findsOneWidget);
    expect(find.text('Sent'), findsAtLeastNWidgets(1));
    expect(find.text('Failed'), findsAtLeastNWidgets(1));
    expect(find.text('Pending'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Customer Payment Reminder'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Customer Payment Reminder'), findsOneWidget);
    expect(find.text('HIGH FAILURE'), findsAtLeastNWidgets(1));
    await tester.scrollUntilVisible(
      find.text('Early Access Invitation'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Early Access Invitation'), findsOneWidget);
  });

  testWidgets('push preview is reachable from the campaign dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(repository: CampaignRepository(cache: _MemoryCampaignCache())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Preview push notification'));
    await tester.pumpAndSettle();

    expect(find.text('Push notification preview'), findsOneWidget);
    expect(find.text('A new season starts here'), findsOneWidget);
    expect(find.text('EARLY ACCESS'), findsOneWidget);
  });
}

class _MemoryCampaignCache implements CampaignCache {
  @override
  Future<List<Campaign>?> readCampaigns() async => null;

  @override
  Future<void> writeCampaigns(List<Campaign> campaigns) async {}
}
