import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../relative_time.dart';

/// One notice. Unread cards are bold, show a "New" label and a dot, so unread
/// is clear without relying on colour. Read cards fade back. Tapping expands
/// the card in place to show the full text.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.now,
    required this.expanded,
    required this.onTap,
  });

  final Notice notice;
  final DateTime now;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final scheme = context.theme.colorScheme;
    final text = context.theme.textTheme;
    final lang = context.locale.languageCode;
    final unread = !notice.isRead;

    final meta =
        '${relativeTime(notice.publishedAt, now, context.locale)} · '
        '${'category.${notice.category.name}'.tr()}';

    return Semantics(
      button: true,
      expanded: expanded,
      label: unread
          ? 'notices.unread_semantics'.tr()
          : 'notices.read_semantics'.tr(),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: unread || expanded ? 1 : context.noticeStyle.readOpacity,
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spacing.radius),
            side: BorderSide(
              color: unread ? scheme.primary : scheme.outlineVariant,
              width: unread ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CategoryIcon(category: notice.category),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice.title.forLanguage(lang),
                              style: text.titleSmall?.copyWith(
                                fontWeight: unread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: spacing.xs),
                            Text(
                              meta,
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (unread) ...[SizedBox(width: spacing.sm), _NewLabel()],
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    alignment: Alignment.topCenter,
                    child: expanded
                        ? Padding(
                            padding: EdgeInsets.only(top: spacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notice.body.forLanguage(lang),
                                  style: text.bodyMedium,
                                ),
                                if (notice.hasAttachment) ...[
                                  SizedBox(height: spacing.sm),
                                  Chip(
                                    avatar: const Icon(
                                      Icons.attach_file,
                                      size: 18,
                                    ),
                                    label: Text('notices.attachment'.tr()),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NewLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = context.theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: context.spacing.xs),
        Text(
          'notices.new'.tr(),
          style: context.theme.textTheme.labelMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = context.theme.colorScheme;
    return Container(
      padding: EdgeInsets.all(context.spacing.sm),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(context.spacing.sm),
      ),
      child: Icon(
        switch (category) {
          NoticeCategory.exams => Icons.assignment_outlined,
          NoticeCategory.classes => Icons.videocam_outlined,
          NoticeCategory.general => Icons.campaign_outlined,
        },
        size: 20,
        color: scheme.onPrimaryContainer,
      ),
    );
  }
}
