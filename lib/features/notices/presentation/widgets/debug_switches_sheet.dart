import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/debug/debug_switches.dart';
import '../../../../core/theme/app_theme.dart';
import '../notices_controller.dart';

/// Debug/profile-only sheet to make the next load or save fail once, or return an
/// empty list, to show the error, rollback and empty states.
class DebugSwitchesSheet extends ConsumerWidget {
  const DebugSwitchesSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const DebugSwitchesSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switches = ref.watch(debugSwitchesControllerProvider);
    final controller = ref.read(debugSwitchesControllerProvider.notifier);
    final spacing = context.spacing;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('debug.title'.tr()),
              subtitle: Text('debug.subtitle'.tr()),
            ),
            SwitchListTile(
              title: Text('debug.fail_next_load'.tr()),
              value: switches.failNextLoad,
              onChanged: controller.setFailNextLoad,
            ),
            SwitchListTile(
              title: Text('debug.fail_next_save'.tr()),
              value: switches.failNextSave,
              onChanged: controller.setFailNextSave,
            ),
            SwitchListTile(
              title: Text('debug.empty_next_load'.tr()),
              value: switches.emptyNextLoad,
              onChanged: controller.setEmptyNextLoad,
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: Text('debug.reload_now'.tr()),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(noticesControllerProvider.notifier).retry();
              },
            ),
          ],
        ),
      ),
    );
  }
}
