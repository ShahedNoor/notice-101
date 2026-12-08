import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/notice_filter.dart';
import '../notices_controller.dart';

class FilterChipsBar extends ConsumerWidget {
  const FilterChipsBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedFilterProvider);
    final spacing = context.spacing;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: spacing.lg),
      child: Row(
        children: [
          for (final filter in NoticeFilter.values) ...[
            ChoiceChip(
              label: Text('filters.${filter.name}'.tr()),
              selected: filter == selected,
              onSelected: (_) =>
                  ref.read(selectedFilterProvider.notifier).select(filter),
            ),
            SizedBox(width: spacing.sm),
          ],
        ],
      ),
    );
  }
}
