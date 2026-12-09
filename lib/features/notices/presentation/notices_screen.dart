import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/localized_digits.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../domain/notice.dart';
import '../domain/notice_filter.dart';
import 'notices_controller.dart';
import 'widgets/debug_switches_sheet.dart';
import 'widgets/filter_chips_bar.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_skeleton.dart';
import 'widgets/state_message.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesControllerProvider);
    final ready = notices.hasValue && !notices.isLoading && !notices.hasError;
    final unread = ready ? ref.watch(unreadCountProvider) : 0;
    final spacing = context.spacing;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(child: Text('notices.title'.tr())),
            if (unread > 0) ...[
              SizedBox(width: spacing.sm),
              _UnreadBadge(count: unread),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: unread > 0 ? () => _markAllRead(context, ref) : null,
            child: Text('notices.mark_all_read'.tr()),
          ),
          const _MoreMenu(),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: spacing.xs),
          const FilterChipsBar(),
          SizedBox(height: spacing.sm),
          Expanded(
            // Riverpod 3 keeps the previous list while reloading and after an
            // error, so check loading and error first. Pull to refresh never
            // enters the loading state, so the list stays visible then.
            child: switch (notices) {
              AsyncValue(isLoading: true) => const NoticeSkeletonList(),
              AsyncValue(hasError: true) => StateMessage(
                icon: Icons.wifi_off_rounded,
                title: 'states.error_title'.tr(),
                body: 'states.error_body'.tr(),
                action: FilledButton.icon(
                  onPressed: () =>
                      ref.read(noticesControllerProvider.notifier).retry(),
                  icon: const Icon(Icons.refresh),
                  label: Text('states.retry'.tr()),
                ),
              ),
              AsyncValue(:final value?) => _NoticeList(feed: value),
              _ => const NoticeSkeletonList(),
            },
          ),
        ],
      ),
    );
  }
}

class _NoticeList extends ConsumerWidget {
  const _NoticeList({required this.feed});

  final NoticeFeed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(selectedFilterProvider);
    final expanded = ref.watch(expandedNoticesProvider);
    final visible = feed.notices.where(filter.matches).toList();
    final spacing = context.spacing;

    Future<void> onRefresh() async {
      final ok = await ref.read(noticesControllerProvider.notifier).refresh();
      if (!ok && context.mounted) {
        _showSnack(context, 'feedback.refresh_failed'.tr());
      }
    }

    if (visible.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: _EmptyView(
                filter: filter,
                feedIsEmpty: feed.notices.isEmpty,
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          spacing.lg,
          spacing.sm,
          spacing.lg,
          spacing.xl,
        ),
        itemCount: visible.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing.md),
        itemBuilder: (context, index) {
          final notice = visible[index];
          return _SwipeToToggle(
            notice: notice,
            child: NoticeCard(
              notice: notice,
              now: feed.serverTime,
              expanded: expanded.contains(notice.id),
              onTap: () => _openNotice(context, ref, notice),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.filter, required this.feedIsEmpty});

  final NoticeFilter filter;
  final bool feedIsEmpty;

  @override
  Widget build(BuildContext context) {
    if (feedIsEmpty) {
      return StateMessage(
        icon: Icons.inbox_outlined,
        title: 'states.empty_title'.tr(),
        body: 'states.empty_body'.tr(),
      );
    }
    if (filter == NoticeFilter.unread) {
      return StateMessage(
        icon: Icons.done_all_rounded,
        title: 'states.caught_up_title'.tr(),
        body: 'states.caught_up_body'.tr(),
      );
    }
    return StateMessage(
      icon: Icons.filter_list_off_rounded,
      title: 'states.category_empty_title'.tr(),
      body: 'states.category_empty_body'.tr(),
    );
  }
}

/// Bonus: swipe a card to mark it read or unread, with Undo.
class _SwipeToToggle extends ConsumerWidget {
  const _SwipeToToggle({required this.notice, required this.child});

  final Notice notice;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.theme.colorScheme;
    final label = notice.isRead
        ? 'notices.swipe_mark_unread'.tr()
        : 'notices.swipe_mark_read'.tr();
    return Dismissible(
      key: ValueKey('swipe-${notice.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        _toggleRead(context, ref, notice, showUndo: true);
        return false; // the card stays; only its read state changes
      },
      background: _SwipeBackground(
        label: label,
        icon: notice.isRead ? Icons.mark_email_unread_outlined : Icons.done,
        alignment: Alignment.centerLeft,
        color: scheme.primaryContainer,
      ),
      secondaryBackground: _SwipeBackground(
        label: label,
        icon: notice.isRead ? Icons.mark_email_unread_outlined : Icons.done,
        alignment: Alignment.centerRight,
        color: scheme.primaryContainer,
      ),
      child: child,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.label,
    required this.icon,
    required this.alignment,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Alignment alignment;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: spacing.xl),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(spacing.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: context.theme.colorScheme.onPrimaryContainer),
          SizedBox(width: spacing.sm),
          Text(label),
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = context.theme.colorScheme;
    final spacing = context.spacing;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(spacing.md),
      ),
      child: Text(
        'notices.unread_badge'.tr(
          args: [localizeDigits(count, context.locale)],
        ),
        style: context.theme.textTheme.labelMedium?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MoreMenu extends ConsumerWidget {
  const _MoreMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    return PopupMenuButton<VoidCallback>(
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: () => context.setLocale(
            Locale(context.locale.languageCode == 'bn' ? 'en' : 'bn'),
          ),
          child: ListTile(
            leading: const Icon(Icons.translate),
            title: Text('settings.switch_language'.tr()),
          ),
        ),
        const PopupMenuDivider(),
        for (final mode in ThemeMode.values)
          CheckedPopupMenuItem(
            value: () =>
                ref.read(themeModeControllerProvider.notifier).set(mode),
            checked: themeMode == mode,
            child: Text('settings.theme_${mode.name}'.tr()),
          ),
        if (!kReleaseMode) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: () => DebugSwitchesSheet.show(context),
            child: ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: Text('debug.open'.tr()),
            ),
          ),
        ],
      ],
    );
  }
}

// ---- Actions -------------------------------------------------------------

/// Opens the card in place and marks it read at once. If the save fails, the
/// card closes, goes back to unread and a snackbar offers Retry.
void _openNotice(BuildContext context, WidgetRef ref, Notice notice) {
  ref.read(expandedNoticesProvider.notifier).toggle(notice.id);
  if (!notice.isRead) _markRead(context, ref, notice.id);
}

Future<void> _markRead(BuildContext context, WidgetRef ref, String id) async {
  final ok = await ref.read(noticesControllerProvider.notifier).markAsRead(id);
  if (ok || !context.mounted) return;
  ref.read(expandedNoticesProvider.notifier).collapse(id);
  _showSnack(
    context,
    'feedback.mark_read_failed'.tr(),
    actionLabel: 'feedback.retry'.tr(),
    onAction: () => _markRead(context, ref, id),
  );
}

Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
  final ok = await ref.read(noticesControllerProvider.notifier).markAllAsRead();
  if (!context.mounted) return;
  if (ok) {
    _showSnack(context, 'feedback.all_marked_read'.tr());
  } else {
    _showSnack(
      context,
      'feedback.mark_all_failed'.tr(),
      actionLabel: 'feedback.retry'.tr(),
      onAction: () => _markAllRead(context, ref),
    );
  }
}

Future<void> _toggleRead(
  BuildContext context,
  WidgetRef ref,
  Notice notice, {
  required bool showUndo,
}) async {
  final controller = ref.read(noticesControllerProvider.notifier);
  final makeRead = !notice.isRead;
  final ok = makeRead
      ? await controller.markAsRead(notice.id)
      : await controller.markAsUnread(notice.id);
  if (!context.mounted) return;
  if (!ok) {
    _showSnack(
      context,
      'feedback.toggle_failed'.tr(),
      actionLabel: 'feedback.retry'.tr(),
      onAction: () => _toggleRead(context, ref, notice, showUndo: showUndo),
    );
  } else if (showUndo) {
    _showSnack(
      context,
      makeRead ? 'feedback.marked_read'.tr() : 'feedback.marked_unread'.tr(),
      actionLabel: 'feedback.undo'.tr(),
      onAction: () => _toggleRead(
        context,
        ref,
        notice.copyWith(isRead: makeRead),
        showUndo: false,
      ),
    );
  }
}

void _showSnack(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction!),
      ),
    );
}
