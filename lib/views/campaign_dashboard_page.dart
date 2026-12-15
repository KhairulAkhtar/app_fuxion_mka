import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app_fuxion_mka/models/campaign.dart';
import 'package:app_fuxion_mka/viewmodels/notification_preview_view_model.dart';
import 'package:app_fuxion_mka/viewmodels/campaign_view_model.dart';
import 'package:app_fuxion_mka/views/notification_preview_page.dart';

class CampaignDashboardPage extends StatelessWidget {
  const CampaignDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CampaignViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Campaign health',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Preview push notification',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => NotificationPreviewViewModel(),
                    child: const NotificationPreviewPage(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.refreshCampaigns,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            if (viewModel.isLoading && viewModel.campaigns.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 64),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (viewModel.error != null && viewModel.campaigns.isEmpty)
              _LoadError(
                error: viewModel.error!,
                onRetry: viewModel.refreshCampaigns,
              )
            else ...[
              _CampaignSummary(campaigns: viewModel.campaigns),
              if (viewModel.error != null) ...[
                const SizedBox(height: 12),
                _RefreshError(error: viewModel.error!),
              ],
              if (viewModel.alertError != null) ...[
                const SizedBox(height: 8),
                _AlertError(error: viewModel.alertError!),
              ],
              const SizedBox(height: 24),
              Text(
                'Active campaigns',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (viewModel.campaigns.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: Text('No active campaigns')),
                )
              else
                ...viewModel.campaigns.map(
                  (campaign) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CampaignCard(campaign: campaign),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CampaignSummary extends StatelessWidget {
  const _CampaignSummary({required this.campaigns});

  final List<Campaign> campaigns;

  @override
  Widget build(BuildContext context) {
    final healthyCount = campaigns
        .where((campaign) => campaign.status == CampaignStatus.healthy)
        .length;
    final highFailureCount = campaigns
        .where((campaign) => campaign.status == CampaignStatus.highFailure)
        .length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              label: 'ACTIVE',
              value: '${campaigns.length}',
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Expanded(
            child: _SummaryMetric(
              label: 'HEALTHY',
              value: '$healthyCount',
              color: _statusColor(CampaignStatus.healthy),
            ),
          ),
          Expanded(
            child: _SummaryMetric(
              label: 'HIGH FAILURE',
              value: '$highFailureCount',
              color: _statusColor(CampaignStatus.highFailure),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(campaign.status);
    final statusLabel = campaign.status == CampaignStatus.healthy
        ? 'HEALTHY'
        : 'HIGH FAILURE';
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: campaign.status == CampaignStatus.highFailure
            ? () => context.read<CampaignViewModel>().resendCampaignAlert(
                campaign,
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          campaign.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (campaign.tenant case final tenant?) ...[
                          const SizedBox(height: 3),
                          Text(
                            tenant,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(label: statusLabel, color: statusColor),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _DeliveryStat(label: 'Sent', value: campaign.sent),
                  _DeliveryStat(label: 'Failed', value: campaign.failed),
                  _DeliveryStat(label: 'Pending', value: campaign.pending),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DeliveryStat extends StatelessWidget {
  const _DeliveryStat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatCount(value),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final Object error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 40),
          const SizedBox(height: 12),
          const Text('Could not load campaigns'),
          const SizedBox(height: 4),
          Text(
            '$error',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => onRetry(),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class _RefreshError extends StatelessWidget {
  const _RefreshError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Refresh failed: $error',
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    );
  }
}

class _AlertError extends StatelessWidget {
  const _AlertError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Campaign alert unavailable: $error',
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    );
  }
}

Color _statusColor(CampaignStatus status) {
  return switch (status) {
    CampaignStatus.healthy => const Color(0xFF16834A),
    CampaignStatus.highFailure => const Color(0xFFC62828),
  };
}

String _formatCount(int value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}M';
  }
  if (value >= 10000) {
    return '${(value / 1000).toStringAsFixed(1)}k';
  }
  return value.toString();
}
