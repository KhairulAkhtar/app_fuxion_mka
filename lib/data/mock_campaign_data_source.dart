const mockCampaignsJson = '''
[
  {
    "id": "cmp-year-end-launch",
    "name": "Year-End Launch",
    "tenant": "Company A",
    "sent": 8400,
    "failed": 420,
    "pending": 1180,
    "status": "healthy",
    "updatedAt": "2026-12-15T09:30:00.000Z"
  },
  {
    "id": "cmp-weekly-newsletter",
    "name": "Weekly Newsletter",
    "tenant": "Company A",
    "sent": 12500,
    "failed": 180,
    "pending": 320,
    "status": "healthy",
    "updatedAt": "2026-12-15T09:25:00.000Z"
  },
  {
    "id": "cmp-payment-reminder",
    "name": "Customer Payment Reminder",
    "tenant": "Company B",
    "sent": 6200,
    "failed": 2100,
    "pending": 1350,
    "status": "highFailure",
    "updatedAt": "2026-12-15T09:20:00.000Z"
  },
  {
    "id": "cmp-early-access",
    "name": "Early Access Invitation",
    "tenant": "Company B",
    "sent": 3100,
    "failed": 95,
    "pending": 805,
    "status": "healthy",
    "updatedAt": "2026-12-15T09:10:00.000Z"
  }
]
''';

class MockCampaignDataSource {
  String get campaignsJson => mockCampaignsJson;
}
