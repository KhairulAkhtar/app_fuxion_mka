import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app_fuxion_mka/models/notification_template.dart';
import 'package:app_fuxion_mka/viewmodels/notification_preview_view_model.dart';

class NotificationPreviewPage extends StatelessWidget {
  const NotificationPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotificationPreviewViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Push notification preview')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth = (constraints.maxWidth - 40)
              .clamp(0.0, 560.0)
              .toDouble();
          final previewWidth = contentWidth * viewModel.width.factor;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Preview your message',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'See how the notification adapts to device settings.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _PreviewControls(viewModel: viewModel),
                      const SizedBox(height: 20),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        runSpacing: 4,
                        children: [
                          Text(
                            '${_widthLabel(viewModel.width)} preview',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${previewWidth.round()} dp',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: SizedBox(
                          width: previewWidth,
                          child: _SystemNotificationCard(
                            template: viewModel.template,
                            displayMode: viewModel.displayMode,
                            showRichMedia: viewModel.showRichMedia,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Simulated system notification',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PreviewControls extends StatelessWidget {
  const _PreviewControls({required this.viewModel});

  final NotificationPreviewViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final richMediaAvailable = viewModel.template.richMedia != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Device width', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final width in NotificationPreviewWidth.values)
              _PreviewOption(
                label: _widthLabel(width),
                selected: viewModel.width == width,
                onTap: () => viewModel.selectWidth(width),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Notification state',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final displayMode in NotificationDisplayMode.values)
              _PreviewOption(
                label: _displayModeLabel(displayMode),
                selected: viewModel.displayMode == displayMode,
                onTap: () => viewModel.selectDisplayMode(displayMode),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rich media',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        richMediaAvailable
                            ? 'Include an image-style preview in expanded mode'
                            : 'This message has no rich media',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: viewModel.showRichMedia,
                  onChanged: richMediaAvailable
                      ? viewModel.setShowRichMedia
                      : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PreviewOption extends StatelessWidget {
  const _PreviewOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor = selected
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainerLow;
    final foregroundColor = selected
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurface;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _SystemNotificationCard extends StatelessWidget {
  const _SystemNotificationCard({
    required this.template,
    required this.displayMode,
    required this.showRichMedia,
  });

  final NotificationTemplate template;
  final NotificationDisplayMode displayMode;
  final bool showRichMedia;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCollapsed = displayMode == NotificationDisplayMode.collapsed;
    final richMedia = template.richMedia;

    return Card(
      key: const Key('notification-card'),
      margin: EdgeInsets.zero,
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.campaign_outlined,
                    color: theme.colorScheme.onPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Fuxion Campaigns',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'now',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              template.title,
              maxLines: isCollapsed ? 1 : null,
              overflow: isCollapsed ? TextOverflow.ellipsis : TextOverflow.clip,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              template.body,
              maxLines: isCollapsed ? 2 : null,
              overflow: isCollapsed ? TextOverflow.ellipsis : TextOverflow.clip,
              style: theme.textTheme.bodyMedium,
            ),
            if (!isCollapsed && showRichMedia && richMedia != null) ...[
              const SizedBox(height: 14),
              _RichMediaCard(media: richMedia),
            ],
            if (isCollapsed) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  Text(
                    'Expand to view the full message',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RichMediaCard extends StatelessWidget {
  const _RichMediaCard({required this.media});

  final NotificationRichMedia media;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 132,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF293C74), Color(0xFF6D5B9A), Color(0xFFDB8A72)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -4,
            top: -12,
            child: Icon(
              Icons.auto_awesome,
              size: 88,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  media.badge,
                  style: textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                media.headline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                media.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _widthLabel(NotificationPreviewWidth width) {
  return switch (width) {
    NotificationPreviewWidth.compact => 'Compact',
    NotificationPreviewWidth.standard => 'Standard',
    NotificationPreviewWidth.wide => 'Wide',
  };
}

String _displayModeLabel(NotificationDisplayMode displayMode) {
  return switch (displayMode) {
    NotificationDisplayMode.collapsed => 'Collapsed',
    NotificationDisplayMode.expanded => 'Expanded',
  };
}
