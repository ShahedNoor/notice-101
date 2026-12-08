import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Pulsing placeholder cards shown while notices load.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key, this.count = 6});

  final int count;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(spacing.lg),
          itemCount: widget.count,
          separatorBuilder: (_, _) => SizedBox(height: spacing.md),
          itemBuilder: (_, _) => const _SkeletonCard(),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Row(
          children: [
            const _Bone(width: 36, height: 36),
            SizedBox(width: spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FractionallySizedBox(
                    widthFactor: 0.7,
                    child: _Bone(height: 14),
                  ),
                  SizedBox(height: spacing.sm),
                  const FractionallySizedBox(
                    widthFactor: 0.4,
                    child: _Bone(height: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.noticeStyle.skeletonColor,
        borderRadius: BorderRadius.circular(context.spacing.xs),
      ),
    );
  }
}
